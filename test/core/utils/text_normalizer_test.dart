import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/utils/text_normalizer.dart';

void main() {
  group('TextNormalizer.normalize', () {
    test('NETTO:100G menjadi netto: 100 g', () {
      expect(TextNormalizer.normalize('NETTO:100G'), 'netto: 100 g');
    });

    test('spasi berulang dan satuan gram menempel', () {
      expect(
        TextNormalizer.normalize('Berat   Bersih 250gram'),
        'berat bersih 250 gram',
      );
    });

    test('baris baru dan tab diganti spasi, ML dipisah', () {
      expect(
        TextNormalizer.normalize('Isi\nBersih\t500ML'),
        'isi bersih 500 ml',
      );
    });

    test('spasi sebelum titik dua dirapikan, KG dipisah', () {
      expect(
        TextNormalizer.normalize('Netto : 1,5KG'),
        'netto: 1,5 kg',
      );
    });

    test('huruf diubah menjadi kecil', () {
      expect(TextNormalizer.normalize('HALAL MUI'), 'halal mui');
    });

    test('karakter asing dihapus, karakter penting dipertahankan', () {
      expect(
        TextNormalizer.normalize('BPOM#MD-123/45 10%'),
        'bpommd-123/45 10%',
      );
    });

    test('mendukung satuan mg, gr, l, dan liter', () {
      expect(TextNormalizer.normalize('10MG'), '10 mg');
      expect(TextNormalizer.normalize('5GR'), '5 gr');
      expect(TextNormalizer.normalize('2L'), '2 l');
      expect(TextNormalizer.normalize('1LITER'), '1 liter');
    });

    test('string kosong tetap kosong', () {
      expect(TextNormalizer.normalize(''), '');
    });

    test('hanya spasi/whitespace menjadi kosong', () {
      expect(TextNormalizer.normalize('  \n\t  '), '');
    });
  });
}
