import '../catalog/product_catalog.dart';
import '../constants/app_data.dart';
import 'parameter_result.dart';

/// Hasil satu sesi evaluasi label dari OCR / simulasi.
class ScanResult {
  const ScanResult({
    required this.detectorResults,
    required this.parameters,
    this.rawOcrText,
    this.productName,
    this.catalogProduct,
  });

  /// Hasil mentah seluruh detector.
  final List<ParameterResult> detectorResults;

  /// Parameter siap ditampilkan di ResultScreen.
  final List<LabelParameter> parameters;

  /// Teks OCR mentah (atau teks simulasi).
  final String? rawOcrText;

  /// Nama produk / kemasan jika terdeteksi.
  final String? productName;

  /// Item katalog jika sesi terkunci ke salah satu 14 kemasan.
  final CatalogProduct? catalogProduct;

  /// Nama untuk kartu Hasil: katalog jika ada, selain itu OCR.
  String? get displayProductName =>
      catalogProduct?.name ??
      (productName != null && productName!.trim().isNotEmpty
          ? productName
          : null);

  /// Factory dari daftar [ParameterResult].
  factory ScanResult.fromDetectorResults({
    required List<ParameterResult> results,
    String? rawOcrText,
    String? productName,
    CatalogProduct? catalogProduct,
  }) {
    return ScanResult(
      detectorResults: List<ParameterResult>.unmodifiable(results),
      parameters: List<LabelParameter>.unmodifiable(
        results.map(toLabelParameter).toList(),
      ),
      rawOcrText: rawOcrText,
      productName: catalogProduct?.name ?? productName,
      catalogProduct: catalogProduct,
    );
  }

  /// Persentase kelengkapan berdasarkan status [DetectionStatus.found].
  double get completenessPercentage {
    if (detectorResults.isEmpty) return 0;
    final found = detectorResults
        .where((r) => r.status == DetectionStatus.found)
        .length;
    return (found / detectorResults.length) * 100;
  }

  /// Alias untuk UI yang sudah memakai nama ini.
  double get completenessPercent => completenessPercentage;

  Map<String, dynamic> toJson() => {
        if (productName != null) 'productName': productName,
        if (rawOcrText != null) 'rawOcrText': rawOcrText,
        if (catalogProduct != null) 'catalogProduct': catalogProduct!.toJson(),
        'detectorResults':
            detectorResults.map((result) => result.toJson()).toList(),
      };

  factory ScanResult.fromJson(Map<String, dynamic> json) {
    final rawResults = json['detectorResults'] as List<dynamic>? ?? [];
    final results = rawResults
        .map(
          (item) => ParameterResult.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();

    final catalogJson = json['catalogProduct'];
    return ScanResult.fromDetectorResults(
      results: results,
      rawOcrText: json['rawOcrText'] as String?,
      productName: json['productName'] as String?,
      catalogProduct: ProductCatalog.fromJson(
        catalogJson is Map
            ? Map<String, dynamic>.from(catalogJson)
            : null,
      ),
    );
  }

  /// Memetakan [ParameterResult] ke model tampilan [LabelParameter].
  static LabelParameter toLabelParameter(ParameterResult result) {
    return LabelParameter(
      name: result.parameterName,
      status: toLabelStatus(result.status),
      description: null,
      detectedText: result.detectedText,
      confidence: result.confidence,
    );
  }

  static LabelStatus toLabelStatus(DetectionStatus status) {
    return switch (status) {
      DetectionStatus.found => LabelStatus.ditemukan,
      DetectionStatus.notDetected => LabelStatus.belumTerdeteksi,
      DetectionStatus.needsVerification => LabelStatus.perluVerifikasi,
    };
  }
}
