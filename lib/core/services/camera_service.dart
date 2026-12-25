import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';

/// Exception spesifik layanan kamera.
class CameraServiceException implements Exception {
  CameraServiceException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Layanan akses kamera (preview + image stream untuk OCR otomatis).
class CameraService {
  CameraController? _controller;
  bool _streaming = false;

  /// Controller aktif untuk [CameraPreview], jika sudah diinisialisasi.
  CameraController? get controller => _controller;

  /// True jika kamera siap menampilkan preview.
  bool get isInitialized => _controller?.value.isInitialized ?? false;

  /// True jika image stream sedang aktif.
  bool get isStreaming => _streaming;

  /// Deskripsi kamera aktif.
  CameraDescription? get description => _controller?.description;

  /// Orientasi perangkat menurut controller.
  DeviceOrientation get deviceOrientation =>
      _controller?.value.deviceOrientation ?? DeviceOrientation.portraitUp;

  /// Membuka kamera belakang dengan resolusi medium (cocok untuk stream OCR).
  Future<void> open() async {
    await close();

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw CameraServiceException(
          'Kamera tidak tersedia pada perangkat ini.',
          code: 'no_cameras',
        );
      }

      final backCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        backCamera,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );

      try {
        await controller.initialize();
      } on CameraException catch (error) {
        await controller.dispose();
        throw _mapCameraException(error);
      }

      _controller = controller;
    } on CameraServiceException {
      rethrow;
    } on MissingPluginException catch (_) {
      throw CameraServiceException(
        'Plugin kamera belum terpasang di build ini. '
        'Stop aplikasi, lalu Run ulang (bukan Hot Reload).',
        code: 'missing_plugin',
      );
    } on CameraException catch (error) {
      throw _mapCameraException(error);
    }
  }

  /// Memulai image stream (abaikan jika sudah streaming).
  Future<void> startImageStream(
    void Function(CameraImage image) onImage,
  ) async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw CameraServiceException(
        'Kamera belum siap.',
        code: 'not_ready',
      );
    }
    if (_streaming || controller.value.isStreamingImages) return;

    try {
      await controller.startImageStream(onImage);
      _streaming = true;
    } on CameraException catch (error) {
      _streaming = false;
      throw _mapCameraException(error);
    }
  }

  /// Menghentikan image stream dengan aman.
  Future<void> stopImageStream() async {
    final controller = _controller;
    if (controller == null) {
      _streaming = false;
      return;
    }
    if (!_streaming && !controller.value.isStreamingImages) {
      _streaming = false;
      return;
    }

    try {
      await controller.stopImageStream();
    } on CameraException {
      // Stream mungkin sudah berhenti — abaikan.
    } finally {
      _streaming = false;
    }
  }

  /// Menutup sesi kamera dan melepaskan resource.
  Future<void> close() async {
    final controller = _controller;
    _controller = null;
    if (controller == null) {
      _streaming = false;
      return;
    }

    try {
      if (_streaming || controller.value.isStreamingImages) {
        await controller.stopImageStream();
      }
    } catch (_) {
      // Abaikan error saat shutdown.
    } finally {
      _streaming = false;
    }

    await controller.dispose();
  }

  CameraServiceException _mapCameraException(CameraException error) {
    final code = error.code;
    if (isPermissionDeniedCode(code)) {
      return CameraServiceException(
        'Izin kamera ditolak. Aktifkan izin kamera di pengaturan perangkat.',
        code: code,
      );
    }
    return CameraServiceException(
      error.description?.isNotEmpty == true
          ? error.description!
          : 'Gagal mengakses kamera ($code).',
      code: code,
    );
  }

  /// True jika [code] menandakan izin kamera ditolak / dibatasi.
  static bool isPermissionDeniedCode(String? code) {
    return code == 'CameraAccessDenied' ||
        code == 'CameraAccessDeniedWithoutPrompt' ||
        code == 'CameraAccessRestricted';
  }
}
