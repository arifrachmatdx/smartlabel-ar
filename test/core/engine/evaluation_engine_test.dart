import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/constants/app_data.dart';
import 'package:smartlabelar/core/engine/evaluation_engine.dart';
import 'package:smartlabelar/core/models/parameter_result.dart';
import 'package:smartlabelar/core/services/simulation_scan_service.dart';

void main() {
  group('EvaluationEngine', () {
    test('menjalankan 8 detector dan menghitung completeness', () {
      const text = '''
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

      final result = EvaluationEngine().evaluate(text);

      expect(result.detectorResults, hasLength(8));
      expect(result.parameters, hasLength(8));
      expect(result.rawOcrText, text);

      for (final r in result.detectorResults) {
        expect(
          r.status,
          DetectionStatus.found,
          reason: '${r.parameterName} seharusnya found',
        );
      }

      expect(result.completenessPercentage, 100);
      expect(result.productName, 'Keripik Pisang Manis');
    });
  });

  group('SimulationScanService', () {
    test('memakai EvaluationEngine yang sama', () {
      final result = SimulationScanService().runSimulation();

      expect(result.rawOcrText, contains('Berat Bersih 150 g'));
      expect(result.parameters, hasLength(8));
      expect(
        result.parameters.any((p) => p.name == 'Berat Bersih / Netto'),
        isTrue,
      );
      expect(
        result.parameters
            .firstWhere((p) => p.name == 'Berat Bersih / Netto')
            .status,
        LabelStatus.ditemukan,
      );
    });
  });
}
