import '../engine/evaluation_engine.dart';
import '../models/scan_result.dart';

/// Menjalankan evaluasi label dari teks simulasi (mode pengujian).
///
/// Memakai [EvaluationEngine] yang sama dengan alur OCR asli.
class SimulationScanService {
  SimulationScanService({EvaluationEngine? evaluationEngine})
      : _evaluationEngine = evaluationEngine ?? EvaluationEngine();

  final EvaluationEngine _evaluationEngine;

  /// Teks label kemasan contoh untuk simulasi scan.
  static const String simulatedOcrText = '''
Keripik Pisang Manis
Halal MUI
Komposisi: pisang, gula, minyak nabati
BPOM RI MD 123456789012
Kedaluwarsa: 12/2027
Diproduksi oleh UMKM Maju Jaya
Berat Bersih 150 g
Informasi Nilai Gizi: Energi 520 kkal Protein 3 g
Alergen: mengandung kacang
''';

  /// Mengevaluasi teks simulasi melalui [EvaluationEngine].
  ScanResult runSimulation({String? ocrText}) {
    return _evaluationEngine.evaluate(ocrText ?? simulatedOcrText);
  }
}
