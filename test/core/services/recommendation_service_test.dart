import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/constants/app_data.dart';
import 'package:smartlabelar/core/services/recommendation_service.dart';

void main() {
  group('RecommendationService', () {
    test('rekomendasi hanya untuk parameter tidak ada', () {
      const parameters = [
        LabelParameter(name: 'Halal', status: LabelStatus.ditemukan),
        LabelParameter(
          name: 'BPOM / Nomor Izin Edar',
          status: LabelStatus.belumTerdeteksi,
        ),
        LabelParameter(
          name: 'Kedaluwarsa',
          status: LabelStatus.belumTerdeteksi,
        ),
      ];

      final missing = RecommendationService.forMissing(parameters);
      expect(missing, hasLength(2));
      expect(
        missing.first.advice.contains('Cantumkan'),
        isFalse,
      );
      expect(missing.first.advice, contains('izin edar'));
      expect(missing.map((e) => e.name), [
        'BPOM / Nomor Izin Edar',
        'Kedaluwarsa',
      ]);
    });

    test('cek Halal dari kata "halal" saja belum lengkap', () {
      final result = RecommendationService.checkHalal('halal');
      expect(result.items.first.passed, isTrue);
      expect(
        result.items.where((i) => i.passed).length,
        1,
      );
    });

    test('cek BPOM nomor pendek belum lolos digit', () {
      final result = RecommendationService.checkBpom('bpom');
      expect(result.items.first.passed, isTrue);
      expect(
        result.items.any((i) => i.label.contains('10 digit') && !i.passed),
        isTrue,
      );
    });
  });
}
