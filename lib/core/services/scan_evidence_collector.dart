import '../catalog/product_catalog.dart';
import '../models/parameter_result.dart';
import '../models/scan_result.dart';

/// Mengumpulkan evidence parameter antar-frame selama sesi scan realtime.
///
/// Status prioritas: [DetectionStatus.found] >
/// [DetectionStatus.needsVerification] > [DetectionStatus.notDetected].
class ScanEvidenceCollector {
  ScanEvidenceCollector({
    List<String>? knownParameterNames,
  }) : knownParameterNames = List<String>.unmodifiable(
          knownParameterNames ?? defaultParameterNames,
        );

  /// Nama parameter resmi (urutan tampilan ResultScreen).
  static const List<String> defaultParameterNames = [
    'Halal',
    'BPOM / Nomor Izin Edar',
    'Komposisi',
    'Kedaluwarsa',
    'Produsen',
    'Berat Bersih / Netto',
    'Nilai Gizi',
    'Alergen',
  ];

  final List<String> knownParameterNames;

  final Map<String, ParameterResult> _bestByParameter = {};
  final List<String> _uniqueRawTexts = [];
  DateTime? _startedAt;
  final Map<String, DateTime> _lastFoundAt = {};
  int _processedFrames = 0;
  String? _bestProductName;
  CatalogProduct? _lockedProduct;

  DateTime? get startedAt => _startedAt;
  int get processedFrames => _processedFrames;
  String? get productName => _lockedProduct?.name ?? _bestProductName;
  CatalogProduct? get lockedProduct => _lockedProduct;
  bool get isLocked => _lockedProduct != null;
  List<String> get uniqueRawTexts =>
      List<String>.unmodifiable(_uniqueRawTexts);

  /// Gabungan teks OCR sesi + frame saat ini, untuk deteksi lintas-frame.
  String combinedRawText({String? extra}) {
    final parts = <String>[..._uniqueRawTexts];
    final extraText = extra?.trim() ?? '';
    if (extraText.isNotEmpty && !parts.contains(extraText)) {
      parts.add(extraText);
    }
    return parts.join('\n');
  }

  /// Hasil terbaik saat ini (hanya yang sudah punya evidence).
  Map<String, ParameterResult> get bestResults =>
      Map<String, ParameterResult>.unmodifiable(_bestByParameter);

  /// Jumlah parameter berstatus found.
  int get foundCount => _bestByParameter.values
      .where((r) => r.status == DetectionStatus.found)
      .length;

  /// Parameter yang sudah found (untuk ringkasan UI).
  List<ParameterResult> get foundParameters => _bestByParameter.values
      .where((r) => r.status == DetectionStatus.found)
      .toList(growable: false);

  /// Total parameter yang ditargetkan.
  int get totalParameters => knownParameterNames.length;

  /// Memulai / mereset sesi evidence.
  void reset() {
    _bestByParameter.clear();
    _uniqueRawTexts.clear();
    _lastFoundAt.clear();
    _processedFrames = 0;
    _bestProductName = null;
    _lockedProduct = null;
    _startedAt = DateTime.now();
  }

  /// Id katalog sesi saat ini (kunci, atau nama produk yang sudah dicocokkan).
  String? get currentCatalogId =>
      _lockedProduct?.id ??
      ProductCatalog.match(_bestProductName)?.id ??
      ProductCatalog.match(_uniqueRawTexts.join('\n'))?.id;

  /// Reset sesi jika nama produk utama di frame berbeda dari yang sedang dipindai.
  ///
  /// Mengembalikan true jika evidence dihapus untuk pindah kemasan.
  bool switchIfDifferentProduct(CatalogProduct? framePrimaryMatch) {
    if (framePrimaryMatch == null) return false;
    final currentId = currentCatalogId;
    if (currentId == null) return false;
    if (framePrimaryMatch.id == currentId) return false;
    reset();
    return true;
  }

  /// Frame memuat produk katalog lain setelah sesi terkunci.
  bool isConflictingFrame(String rawText, {CatalogProduct? frameMatch}) {
    final locked = _lockedProduct;
    if (locked == null) return false;
    if (ProductCatalog.hasForeignProduct(rawText, locked)) return true;
    if (frameMatch != null && frameMatch.id != locked.id) return true;
    return false;
  }

  /// Kunci identitas begitu nama produk katalog terbaca (tanpa menunggu parameter).
  void considerLock(CatalogProduct? frameMatch, {String? ocrProductName}) {
    if (_lockedProduct != null) return;
    final candidate = frameMatch ??
        ProductCatalog.match(_uniqueRawTexts.join('\n')) ??
        ProductCatalog.match(ocrProductName ?? _bestProductName ?? '');
    if (candidate == null) return;
    _lockedProduct = candidate;
    _bestProductName = candidate.name;
  }

  /// Merge jika tidak konflik. Mengembalikan false jika frame dibuang.
  bool tryAcceptFrame({
    required List<ParameterResult> incomingResults,
    required String rawText,
    String? productName,
    CatalogProduct? frameMatch,
  }) {
    final switched = switchIfDifferentProduct(frameMatch);
    if (!switched && isConflictingFrame(rawText, frameMatch: frameMatch)) {
      return false;
    }
    merge(
      incomingResults,
      rawText,
      productName: _lockedProduct?.name ?? productName,
    );
    considerLock(frameMatch, ocrProductName: productName);
    return true;
  }

  /// Menggabungkan hasil detector satu frame ke evidence sesi.
  void merge(
    List<ParameterResult> incomingResults,
    String rawText, {
    String? productName,
  }) {
    _startedAt ??= DateTime.now();
    _processedFrames++;

    final trimmed = rawText.trim();
    if (trimmed.isNotEmpty && !_uniqueRawTexts.contains(trimmed)) {
      _uniqueRawTexts.add(trimmed);
    }

    if (_lockedProduct != null) {
      _bestProductName = _lockedProduct!.name;
    } else {
      final incomingName = productName?.trim();
      if (incomingName != null && incomingName.isNotEmpty) {
        _bestProductName =
            _pickBetterProductName(_bestProductName, incomingName);
      }
    }

    for (final incoming in incomingResults) {
      final current = _bestByParameter[incoming.parameterName];
      final merged = current == null
          ? incoming
          : _pickBetter(current, incoming);

      if (current == null ||
          merged.status != current.status ||
          merged.confidence != current.confidence ||
          merged.detectedText != current.detectedText) {
        _bestByParameter[incoming.parameterName] = merged;
        if (merged.status == DetectionStatus.found ||
            merged.status == DetectionStatus.needsVerification) {
          _lastFoundAt[incoming.parameterName] = DateTime.now();
        }
      }
    }
  }

  /// True jika [incoming] memperbaiki evidence parameter.
  bool wouldImprove(ParameterResult incoming) {
    final current = _bestByParameter[incoming.parameterName];
    if (current == null) {
      return incoming.status != DetectionStatus.notDetected;
    }
    final better = _pickBetter(current, incoming);
    return better.status != current.status ||
        better.confidence > current.confidence ||
        better.detectedText != current.detectedText;
  }

  /// Menyusun [ScanResult] final; parameter tanpa evidence → notDetected.
  ScanResult toScanResult() {
    final results = knownParameterNames.map((name) {
      return _bestByParameter[name] ??
          ParameterResult(
            parameterName: name,
            status: DetectionStatus.notDetected,
          );
    }).toList(growable: false);

    final rawCombined = _uniqueRawTexts.isEmpty
        ? null
        : _uniqueRawTexts.join('\n\n---\n\n');

    final catalog = _lockedProduct ??
        ProductCatalog.match(_bestProductName) ??
        ProductCatalog.match(rawCombined);

    return ScanResult.fromDetectorResults(
      results: results,
      rawOcrText: rawCombined,
      productName: catalog?.name ?? _bestProductName,
      catalogProduct: catalog,
    );
  }

  static int statusRank(DetectionStatus status) {
    return switch (status) {
      DetectionStatus.found => 2,
      DetectionStatus.needsVerification => 1,
      DetectionStatus.notDetected => 0,
    };
  }

  /// Memilih evidence lebih baik menurut prioritas status + confidence.
  static ParameterResult _pickBetter(
    ParameterResult current,
    ParameterResult incoming,
  ) {
    final currentRank = statusRank(current.status);
    final incomingRank = statusRank(incoming.status);

    // found tidak boleh turun ke needsVerification / notDetected.
    if (currentRank > incomingRank) return current;
    if (incomingRank > currentRank) return incoming;

    // Status sama: ambil yang punya lebih banyak digit (nomor ID / P-IRT).
    final incomingDigits = _digitCount(incoming.detectedText);
    final currentDigits = _digitCount(current.detectedText);
    if (incomingDigits > currentDigits) return incoming;

    // Status sama: ambil confidence lebih tinggi.
    if (incoming.confidence > current.confidence) return incoming;

    // Confidence sama: pertahankan detectedText yang sudah ada jika incoming kosong.
    if ((incoming.detectedText?.isNotEmpty ?? false) &&
        (current.detectedText == null || current.detectedText!.isEmpty)) {
      return incoming;
    }

    // Confidence sama: simpan cuplikan yang lebih lengkap ("sebelum: 2026"
    // lebih berguna daripada "sebelum:").
    final incomingLen = incoming.detectedText?.length ?? 0;
    final currentLen = current.detectedText?.length ?? 0;
    if (incomingLen > currentLen) return incoming;

    return current;
  }

  static int _digitCount(String? text) {
    return RegExp(r'\d').allMatches(text ?? '').length;
  }

  static String _pickBetterProductName(String? current, String incoming) {
    if (current == null || current.isEmpty) return incoming;
    final food = RegExp(
      r'stick|stik|keripik|kripik|snack|cheese|keju|kue|sambal',
      caseSensitive: false,
    );
    final incomingFood = food.hasMatch(incoming);
    final currentFood = food.hasMatch(current);
    if (incomingFood && !currentFood) return incoming;
    if (!incomingFood && currentFood) return current;
    return incoming.length > current.length ? incoming : current;
  }
}
