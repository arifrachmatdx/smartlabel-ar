/// Status hasil deteksi parameter label pada tahap evaluasi OCR.
enum DetectionStatus {
  /// Parameter berhasil dikenali dari teks OCR.
  found,

  /// Parameter belum ditemukan pada teks OCR.
  notDetected,

  /// Parameter terdeteksi tetapi memerlukan konfirmasi manual.
  needsVerification,
}

/// Hasil evaluasi satu parameter label kemasan.
///
/// Digunakan oleh detector dan [EvaluationEngine] sebagai kontrak data
/// antara lapisan OCR dan lapisan presentasi (UI).
class ParameterResult {
  const ParameterResult({
    required this.parameterName,
    required this.status,
    this.confidence = 0.0,
    this.detectedText,
  });

  /// Nama parameter yang dievaluasi (mis. Halal, BPOM, Netto).
  final String parameterName;

  /// Status deteksi parameter.
  final DetectionStatus status;

  /// Tingkat keyakinan deteksi (0.0 – 1.0).
  final double confidence;

  /// Cuplikan teks yang dikenali, jika ada.
  final String? detectedText;

  Map<String, dynamic> toJson() => {
        'parameterName': parameterName,
        'status': status.name,
        'confidence': confidence,
        if (detectedText != null) 'detectedText': detectedText,
      };

  factory ParameterResult.fromJson(Map<String, dynamic> json) {
    return ParameterResult(
      parameterName: json['parameterName'] as String,
      status: DetectionStatus.values.byName(json['status'] as String),
      confidence: (json['confidence'] as num?)?.toDouble() ?? 0.0,
      detectedText: json['detectedText'] as String?,
    );
  }
}
