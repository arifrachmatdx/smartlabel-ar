import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../catalog/locked_scan_filter.dart';
import '../catalog/product_catalog.dart';
import '../detectors/halal_detector.dart';
import '../engine/evaluation_engine.dart';
import '../l10n/scan_notice.dart';
import '../models/parameter_result.dart';
import '../models/scan_result.dart';
import '../utils/camera_image_converter.dart';
import 'camera_service.dart';
import 'ocr_service.dart';
import 'scan_evidence_collector.dart';

/// Status alur scan otomatis berbasis image stream.
enum ScanCaptureState {
  initializingCamera,
  cameraReady,
  scanning,
  processingFrame,
  parameterFound,
  paused,
  error,
}

/// Mengorkestrasi image stream → OCR → EvaluationEngine → evidence.
class ScanCaptureController extends ChangeNotifier {
  ScanCaptureController({
    CameraService? cameraService,
    OcrService? ocrService,
    EvaluationEngine? evaluationEngine,
    ScanEvidenceCollector? evidenceCollector,
    this.ocrThrottle = const Duration(milliseconds: 600),
  })  : _cameraService = cameraService ?? CameraService(),
        _ocrService = ocrService ?? OcrService(),
        _evaluationEngine = evaluationEngine ?? EvaluationEngine(),
        _evidence = evidenceCollector ?? ScanEvidenceCollector();

  /// Jeda antar proses OCR (500–800 ms).
  final Duration ocrThrottle;

  final CameraService _cameraService;
  final OcrService _ocrService;
  final EvaluationEngine _evaluationEngine;
  final ScanEvidenceCollector _evidence;

  ScanCaptureState _state = ScanCaptureState.cameraReady;
  String? _statusMessage = 'Buka menu Scan untuk mengaktifkan kamera.';
  ScanNotice _notice = const ScanNotice(ScanNoticeKind.openScan);
  String? _errorMessage;
  String? _errorCode;
  String? _latestRawText;
  ScanResult? _lastScanResult;
  bool _disposed = false;
  bool _isProcessingFrame = false;
  bool _sessionActive = false;
  DateTime? _lastOcrAt;
  String? _lastFoundParameterName;

  ScanCaptureState get state => _state;
  String? get statusMessage => _statusMessage;
  ScanNotice get notice => _notice;
  String? get errorMessage => _errorMessage;
  String? get errorCode => _errorCode;
  String? get latestRawText => _latestRawText;
  ScanResult? get lastScanResult => _lastScanResult;
  ScanEvidenceCollector get evidence => _evidence;
  CameraController? get cameraController => _cameraService.controller;
  bool get isProcessingFrame => _isProcessingFrame;

  /// True jika error terakhir karena izin kamera ditolak / dibatasi.
  bool get isCameraPermissionDenied =>
      CameraService.isPermissionDeniedCode(_errorCode) ||
      (_errorMessage?.contains('Izin kamera ditolak') ?? false);

  bool get isCameraPreviewReady =>
      _cameraService.isInitialized &&
      _state != ScanCaptureState.initializingCamera;

  bool get canStartScan =>
      _cameraService.isInitialized &&
      (_state == ScanCaptureState.cameraReady ||
          _state == ScanCaptureState.paused ||
          _state == ScanCaptureState.parameterFound ||
          _state == ScanCaptureState.error);

  bool get isScanActive =>
      _state == ScanCaptureState.scanning ||
      _state == ScanCaptureState.processingFrame ||
      _state == ScanCaptureState.parameterFound;

  bool get isPaused => _state == ScanCaptureState.paused;

  int get foundCount => _evidence.foundCount;
  int get totalParameters => _evidence.totalParameters;
  List<ParameterResult> get foundParameters => _evidence.foundParameters;
  String? get lastFoundParameterName => _lastFoundParameterName;
  bool get isProductLocked => _evidence.isLocked;
  CatalogProduct? get lockedProduct => _evidence.lockedProduct;

  /// Menginisialisasi kamera belakang, lalu otomatis memulai scan.
  Future<void> initialize({bool autoStart = true}) async {
    if (_disposed) return;
    if (_cameraService.isInitialized) {
      if (autoStart && !isScanActive) {
        await startScan(resetEvidence: _state != ScanCaptureState.paused);
      }
      return;
    }

    _setState(
      ScanCaptureState.initializingCamera,
      status: 'Menyiapkan kamera...',
      notice: const ScanNotice(ScanNoticeKind.preparingCamera),
    );

    try {
      await _cameraService.open();
      if (_disposed) return;
      _setState(
        ScanCaptureState.cameraReady,
        status: 'Kamera siap.',
        notice: const ScanNotice(ScanNoticeKind.cameraReady),
      );
      if (autoStart) {
        await startScan(resetEvidence: true);
      }
    } on CameraServiceException catch (error) {
      if (_disposed) return;
      _setState(
        ScanCaptureState.error,
        status: error.message,
        error: error.message,
        errorCode: error.code,
        notice: _noticeForCamera(error),
      );
    } catch (error) {
      if (_disposed) return;
      _setState(
        ScanCaptureState.error,
        status: 'Gagal membuka kamera.',
        error: '$error',
        notice: const ScanNotice(ScanNoticeKind.openFailed),
      );
    }
  }

  /// Memulai / melanjutkan image stream OCR otomatis.
  Future<void> startScan({bool resetEvidence = false}) async {
    if (_disposed) return;
    if (isScanActive && _sessionActive) return;

    if (!_cameraService.isInitialized) {
      await initialize(autoStart: false);
      if (!_cameraService.isInitialized) return;
    }

    final resuming = _state == ScanCaptureState.paused && !resetEvidence;
    if (!resuming) {
      _evidence.reset();
      _lastScanResult = null;
      _latestRawText = null;
      _lastFoundParameterName = null;
      _lastOcrAt = null;
    }

    _sessionActive = true;

    try {
      await _cameraService.startImageStream(_onCameraImage);
      if (_disposed) return;
      _setState(
        ScanCaptureState.scanning,
        status: 'Memindai otomatis...',
        notice: const ScanNotice(ScanNoticeKind.scanning),
      );
    } on CameraServiceException catch (error) {
      if (_disposed) return;
      _sessionActive = false;
      _setState(
        ScanCaptureState.error,
        status: error.message,
        error: error.message,
        errorCode: error.code,
        notice: _noticeForCamera(error),
      );
    } catch (error) {
      if (_disposed) return;
      _sessionActive = false;
      _setState(
        ScanCaptureState.error,
        status: 'Gagal memulai pemindaian.',
        error: '$error',
        notice: const ScanNotice(ScanNoticeKind.startFailed),
      );
    }
  }

  /// Menjeda stream OCR (preview tetap aktif).
  Future<void> pauseScan() async {
    if (_disposed) return;
    _sessionActive = false;
    await _cameraService.stopImageStream();
    if (_disposed) return;
    _isProcessingFrame = false;
    _setState(
      ScanCaptureState.paused,
      status: 'Scan dijeda.',
      notice: const ScanNotice(ScanNoticeKind.paused),
    );
  }

  /// Melanjutkan setelah jeda (evidence tetap).
  Future<void> resumeScan() => startScan(resetEvidence: false);

  /// Menghentikan stream, menyusun [ScanResult], lalu mereset & mulai sesi baru.
  Future<ScanResult?> finishScan({bool restartAfter = true}) async {
    if (_disposed) return null;

    _sessionActive = false;
    await _cameraService.stopImageStream();
    _isProcessingFrame = false;

    final result = _evidence.toScanResult();
    _lastScanResult = result;

    _evidence.reset();
    _latestRawText = null;
    _lastFoundParameterName = null;
    _lastOcrAt = null;

    if (_disposed) return null;

    if (restartAfter && _cameraService.isInitialized) {
      await startScan(resetEvidence: true);
    } else {
      _setState(
        ScanCaptureState.cameraReady,
        status: 'Scan selesai.',
        notice: const ScanNotice(ScanNoticeKind.finished),
      );
    }
    return result;
  }

  /// Dipanggil saat app ke background / tab Scan tidak aktif.
  Future<void> handleAppPaused() async {
    if (isScanActive) {
      await pauseScan();
    }
  }

  /// Dipanggil saat app kembali aktif di halaman Scan.
  Future<void> handleAppResumed() async {
    if (_disposed) return;
    // Setelah user mengizinkan kamera di Settings, coba buka lagi.
    if (!_cameraService.isInitialized) {
      if (_state == ScanCaptureState.error) {
        await initialize(autoStart: true);
      }
      return;
    }
    if (_state == ScanCaptureState.paused ||
        _state == ScanCaptureState.cameraReady) {
      await resumeScan();
    }
  }

  Future<void> _onCameraImage(CameraImage image) async {
    if (_disposed || _isProcessingFrame) return;
    if (_state != ScanCaptureState.scanning &&
        _state != ScanCaptureState.parameterFound &&
        _state != ScanCaptureState.processingFrame) {
      return;
    }

    final now = DateTime.now();
    if (_lastOcrAt != null &&
        now.difference(_lastOcrAt!) < ocrThrottle) {
      return;
    }

    final description = _cameraService.description;
    if (description == null) return;

    final inputImage = CameraImageConverter.fromCameraImage(
      image: image,
      camera: description,
      deviceOrientation: _cameraService.deviceOrientation,
    );
    if (inputImage == null) return;

    _isProcessingFrame = true;
    _lastOcrAt = now;
    _setState(
      ScanCaptureState.processingFrame,
      status: 'Teks sedang diproses...',
      notice: const ScanNotice(ScanNoticeKind.processingText),
    );

    try {
      final blocks = await _ocrService.extractBlocksFromInputImage(inputImage);
      if (_disposed || !_sessionActive) return;

      var trimmed = blocks.map((block) => block.text).join('\n').trim();
      if (trimmed.isEmpty) {
        if (!_disposed && isScanActive) {
          _setState(
            ScanCaptureState.scanning,
            status: 'Memindai otomatis...',
            notice: const ScanNotice(ScanNoticeKind.scanning),
          );
        }
        return;
      }

      final fullFrameText = trimmed;

      final identityMatch = ProductCatalog.match(trimmed);
      if (_evidence.switchIfDifferentProduct(identityMatch)) {
        _lastScanResult = null;
        _lastFoundParameterName = null;
        if (!_disposed && isScanActive) {
          _setState(
            ScanCaptureState.scanning,
            status:
                'Kemasan baru: ${identityMatch!.name}. Memindai ulang...',
            notice: ScanNotice(
              ScanNoticeKind.newPackage,
              detail: identityMatch.name,
            ),
          );
        }
      }

      final locked = _evidence.lockedProduct;
      if (locked != null) {
        final filtered = LockedScanFilter.textForLockedSession(
          blocks: blocks,
          locked: locked,
          fullText: trimmed,
        );
        if (filtered == null || filtered.trim().isEmpty) {
          if (!_disposed && isScanActive) {
            _setState(
              ScanCaptureState.scanning,
              status:
                  'Fokus: ${locked.name}. Arahkan kamera ke kemasan itu.',
              notice: ScanNotice(
                ScanNoticeKind.focusPackage,
                detail: locked.name,
              ),
            );
          }
          return;
        }
        trimmed = filtered.trim();
      }

      _latestRawText = trimmed;
      final frameMatch = ProductCatalog.match(trimmed);
      if (_evidence.isConflictingFrame(trimmed, frameMatch: frameMatch)) {
        if (!_disposed && isScanActive) {
          final name = _evidence.lockedProduct?.name ?? 'kemasan ini';
          _setState(
            ScanCaptureState.scanning,
            status: 'Fokus: $name. Arahkan kamera ke kemasan itu.',
            notice: ScanNotice(
              ScanNoticeKind.focusPackage,
              detail: name,
            ),
          );
        }
        return;
      }

      final combinedText = _evidence.combinedRawText(extra: trimmed);
      final frameResult = _evaluationEngine.evaluate(combinedText);
      final detectorResults = _preferFullFrameHalal(
        frameResult.detectorResults,
        fullFrameText,
      );

      final previousFound = _evidence.foundCount;
      final accepted = _evidence.tryAcceptFrame(
        incomingResults: detectorResults,
        rawText: trimmed,
        productName: frameResult.productName,
        frameMatch: frameMatch,
      );
      if (!accepted) return;

      final newFound = _evidence.foundCount;

      if (_disposed || !_sessionActive) return;

      if (newFound > previousFound) {
        final newlyFound = _evidence.foundParameters
            .where(
              (p) => detectorResults.any(
                (r) =>
                    r.parameterName == p.parameterName &&
                    r.status == DetectionStatus.found,
              ),
            )
            .toList();
        _lastFoundParameterName =
            newlyFound.isNotEmpty ? newlyFound.last.parameterName : null;
        _setState(
          ScanCaptureState.parameterFound,
          status: _lastFoundParameterName == null
              ? 'Parameter baru ditemukan.'
              : 'Ditemukan: $_lastFoundParameterName',
          notice: _lastFoundParameterName == null
              ? const ScanNotice(ScanNoticeKind.newParameter)
              : ScanNotice(
                  ScanNoticeKind.foundNamed,
                  detail: _lastFoundParameterName,
                ),
        );
      } else if (_state != ScanCaptureState.paused) {
        _setState(
          ScanCaptureState.scanning,
          status:
              'Memindai otomatis... ($foundCount dari $totalParameters ditemukan)',
          notice: ScanNotice(
            ScanNoticeKind.scanningCount,
            found: foundCount,
            total: totalParameters,
          ),
        );
      }
    } on OcrServiceException {
      // Abaikan kegagalan satu frame.
      if (!_disposed && isScanActive) {
        _setState(
          ScanCaptureState.scanning,
          status: 'Memindai otomatis...',
          notice: const ScanNotice(ScanNoticeKind.scanning),
        );
      }
    } catch (_) {
      if (!_disposed && isScanActive) {
        _setState(
          ScanCaptureState.scanning,
          status: 'Memindai otomatis...',
          notice: const ScanNotice(ScanNoticeKind.scanning),
        );
      }
    } finally {
      _isProcessingFrame = false;
    }
  }

  /// Logo Halal di frame utuh (termasuk yang terfilter karena posisi).
  static List<ParameterResult> _preferFullFrameHalal(
    List<ParameterResult> results,
    String fullFrameText,
  ) {
    final fromFull = HalalDetector().detect(fullFrameText);
    return results.map((result) {
      if (result.parameterName != HalalDetector.parameterName) return result;
      if (ScanEvidenceCollector.statusRank(fromFull.status) >
          ScanEvidenceCollector.statusRank(result.status)) {
        return fromFull;
      }
      return result;
    }).toList(growable: false);
  }

  ScanNotice _noticeForCamera(CameraServiceException error) {
    if (CameraService.isPermissionDeniedCode(error.code)) {
      return const ScanNotice(ScanNoticeKind.permissionDenied);
    }
    return switch (error.code) {
      'no_cameras' => const ScanNotice(ScanNoticeKind.noCamera),
      'missing_plugin' => const ScanNotice(ScanNoticeKind.missingPlugin),
      'not_ready' => const ScanNotice(ScanNoticeKind.cameraNotReady),
      _ => ScanNotice(ScanNoticeKind.cameraFailed, detail: error.code ?? ''),
    };
  }

  void _setState(
    ScanCaptureState next, {
    String? status,
    String? error,
    String? errorCode,
    ScanNotice? notice,
  }) {
    _state = next;
    _statusMessage = status;
    if (notice != null) _notice = notice;
    if (next == ScanCaptureState.error) {
      _errorMessage = error;
      _errorCode = errorCode;
    } else {
      _errorMessage = null;
      _errorCode = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionActive = false;
    _cameraService.close();
    _ocrService.dispose();
    super.dispose();
  }
}
