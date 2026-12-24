/// Model status deteksi parameter label (UI mock untuk tahap desain).
enum LabelStatus {
  ditemukan,
  belumTerdeteksi,
  perluVerifikasi,
}

/// Data parameter label kemasan untuk tampilan ResultScreen.
class LabelParameter {
  const LabelParameter({
    required this.name,
    required this.status,
    this.description,
    this.detectedText,
    this.confidence,
  });

  final String name;
  final LabelStatus status;
  final String? description;

  /// Cuplikan teks terdeteksi (mis. dari NettoDetector).
  final String? detectedText;

  /// Tingkat keyakinan 0.0–1.0, jika tersedia.
  final double? confidence;
}
