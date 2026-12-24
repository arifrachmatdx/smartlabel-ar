import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/detectors/product_name_detector.dart';
import 'package:smartlabelar/core/engine/evaluation_engine.dart';

void main() {
  group('ProductNameDetector', () {
    test('nama produk eksplisit', () {
      expect(
        ProductNameDetector.detect('Nama Produk: Cheese Stick'),
        'Cheese Stick',
      );
    });

    test('baris produk Cheese Stick lebih dipilih dari alamat', () {
      const text = '''
CHEESE STICK
HALAL INDONESIA
Diproduksi Oleh : ASANDI COOKIES Bandung 40191
''';
      expect(ProductNameDetector.detect(text), 'Cheese Stick');
    });

    test('Keripik Pisang Manis dari simulasi', () {
      expect(
        ProductNameDetector.detect('Keripik Pisang Manis\nHalal MUI'),
        'Keripik Pisang Manis',
      );
    });

    test('alias katalog seperti Sumpia dan Bolen terdeteksi', () {
      expect(
        ProductNameDetector.detect('Sumpia Udang\nHALAL'),
        'Sumpia Udang',
      );
      expect(
        ProductNameDetector.detect('Bolen Unyil\nP-IRT'),
        'Bolen Unyil',
      );
    });
  });

  group('EvaluationEngine productName', () {
    test('menyertakan nama produk tanpa mengubah 8 parameter', () {
      final result = EvaluationEngine().evaluate('''
Keripik Pisang Manis
Halal MUI
''');
      expect(result.productName, 'Keripik Pisang Manis');
      expect(result.detectorResults, hasLength(8));
    });
  });
}
