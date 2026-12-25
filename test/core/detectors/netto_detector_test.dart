import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabel/core/detectors/netto_detector.dart';
import 'package:smartlabel/core/models/parameter_result.dart';

void main() {
  late NettoDetector detector;

  setUp(() {
    detector = NettoDetector();
  });

  group('NettoDetector.detect', () {
    test('"Netto 100 g" → found', () {
      final result = detector.detect('Netto 100 g');

      expect(result.parameterName, 'Berat Bersih / Netto');
      expect(result.status, DetectionStatus.found);
      expect(result.confidence, inInclusiveRange(0.90, 1.00));
      expect(result.detectedText, contains('netto'));
      expect(result.detectedText, contains('100'));
      expect(result.detectedText, contains('g'));
    });

    test('"Berat Bersih: 250 gram" → found', () {
      final result = detector.detect('Berat Bersih: 250 gram');

      expect(result.status, DetectionStatus.found);
      expect(result.confidence, inInclusiveRange(0.90, 1.00));
      expect(result.detectedText, contains('berat bersih'));
      expect(result.detectedText, contains('250'));
      expect(result.detectedText, contains('gram'));
    });

    test('"Isi Bersih 500ML" → found', () {
      final result = detector.detect('Isi Bersih 500ML');

      expect(result.status, DetectionStatus.found);
      expect(result.confidence, inInclusiveRange(0.90, 1.00));
      expect(result.detectedText, contains('isi bersih'));
      expect(result.detectedText, contains('500'));
      expect(result.detectedText, contains('ml'));
    });

    test('"Net Weight 1.5 kg" → found', () {
      final result = detector.detect('Net Weight 1.5 kg');

      expect(result.status, DetectionStatus.found);
      expect(result.confidence, inInclusiveRange(0.90, 1.00));
      expect(result.detectedText, contains('net weight'));
      expect(result.detectedText, contains('1.5'));
      expect(result.detectedText, contains('kg'));
    });

    test('"Kemasan produk 100 g" → needsVerification', () {
      final result = detector.detect('Kemasan produk 100 g');

      expect(result.status, DetectionStatus.needsVerification);
      expect(result.confidence, inInclusiveRange(0.50, 0.75));
      expect(result.detectedText, contains('100'));
      expect(result.detectedText, contains('g'));
    });

    test('"Komposisi gula dan tepung" → notDetected', () {
      final result = detector.detect('Komposisi gula dan tepung');

      expect(result.status, DetectionStatus.notDetected);
      expect(result.confidence, 0.0);
      expect(result.detectedText, isNull);
    });

    test('input kosong → notDetected', () {
      final result = detector.detect('');

      expect(result.status, DetectionStatus.notDetected);
      expect(result.confidence, 0.0);
      expect(result.detectedText, isNull);
    });

    test('spasi dan huruf kapital tidak konsisten tetap found', () {
      final result = detector.detect('  NeTtO:100G  ');

      expect(result.status, DetectionStatus.found);
      expect(result.confidence, inInclusiveRange(0.90, 1.00));
      expect(result.detectedText, contains('netto'));
      expect(result.detectedText, contains('100'));
      expect(result.detectedText, contains('g'));
    });

    test('Net Content 1,5 liter → found', () {
      final result = detector.detect('Net Content 1,5 liter');

      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('net content'));
      expect(result.detectedText, contains('1,5'));
      expect(result.detectedText, contains('liter'));
    });

    test('OCR "NETT0 100g" → found', () {
      final result = detector.detect('NETT0 100g');

      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('netto'));
      expect(result.detectedText, contains('100'));
    });

    test('OCR "neto 100gr" → found', () {
      expect(detector.detect('neto 100gr').status, DetectionStatus.found);
    });

    test('OCR "1 00 g" dengan kata netto → found 100 g', () {
      final result = detector.detect('Netto 1 00 g');

      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('100'));
    });

    test('"00 g" atau "0 g" tidak dianggap netto', () {
      expect(detector.detect('00 g').status, DetectionStatus.notDetected);
      expect(detector.detect('0 g').status, DetectionStatus.notDetected);
    });

    test('angka gram pada nilai gizi tidak dianggap netto', () {
      expect(
        detector
            .detect('Informasi Nilai Gizi Protein 3 g Lemak 10 g Karbohidrat 20 g')
            .status,
        DetectionStatus.notDetected,
      );
    });

    test('nilai gizi 0 g tidak menghalangi netto 100 g', () {
      final result = detector.detect('Lemak 0 g NETTO 100 g');

      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('100'));
    });

    test('"NET WT 80g" → found', () {
      expect(detector.detect('NET WT 80g').status, DetectionStatus.found);
    });

    test('"Berat Bersih : 100 gr" → found', () {
      final result = detector.detect('Berat Bersih : 100 gr');
      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('100'));
      expect(result.detectedText, contains('berat bersih'));
    });

    test('OCR "Berat Bersih : lOO gr" → found', () {
      expect(
        detector.detect('Berat Bersih : lOO gr').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Berat Bersih : 1OO gr" → found', () {
      expect(
        detector.detect('Berat Bersih : 1OO gr').status,
        DetectionStatus.found,
      );
    });

    test('kata kunci dan angka terpisah dalam teks gabungan → found', () {
      final result = detector.detect(
        'halal id komposisi terigu berat bersih : p-irt 2053273080314 100 gr',
      );
      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('100'));
    });

    test('OCR "8erat Bersih : 100 gr" → found', () {
      expect(
        detector.detect('8erat Bersih : 100 gr').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Berat Bersihi" + satuan → found', () {
      expect(
        detector.detect('Berat Bersihi\n100 gr').status,
        DetectionStatus.found,
      );
      expect(
        detector.detect('Berat Bersihi : 250 ml').status,
        DetectionStatus.found,
      );
      expect(
        detector.detect('Berat Bersihh 80 g').status,
        DetectionStatus.found,
      );
    });

    test('OCR "Berat Bersil" + "100 gr" → found', () {
      final result = detector.detect('Berat Bersil : 100 gr');
      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('100'));
      expect(result.detectedText, contains('berat bersih'));
    });

    test('angka dan satuan tanpa kata netto belum found', () {
      expect(
        detector.detect('P-IRT 2053273080314 100 gr').status,
        DetectionStatus.needsVerification,
      );
      expect(
        detector.detect('isi kemasan 250 ml').status,
        DetectionStatus.needsVerification,
      );
      expect(
        detector.detect('Kemasan produk 80 g').status,
        DetectionStatus.needsVerification,
      );
    });

    test('berat bersih valid untuk berbagai angka dan satuan', () {
      const samples = [
        'Berat Bersih : 50 gr',
        'Berat Bersih: 75 gram',
        'Isi Bersih 330 ml',
        'Netto 2 kg',
        'Net Weight 1.25 kg',
        'Berat Bersil : 40 gr',
        'Isi Bersih : 1,5 liter',
      ];
      for (final sample in samples) {
        expect(
          detector.detect(sample).status,
          DetectionStatus.found,
          reason: sample,
        );
      }
    });

    test('OCR "100 9r" → found', () {
      expect(detector.detect('Berat Bersih : 100 9r').status, DetectionStatus.found);
    });

    test('kata bersih dan angka di frame terpisah → found', () {
      final result = detector.detect(
        'Berat Bersil\nHALAL-ID.32110001375450622\nP-IRT NO 2053273080314-28\n100 gr',
      );
      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, contains('100'));
    });

    test('baris nilai gizi tidak jadi netto, berapa pun angkanya', () {
      expect(
        detector.detect('Takaran Saji / Serving Size 30 g Informasi Nilai Gizi').status,
        DetectionStatus.notDetected,
      );
      expect(
        detector.detect('Protein 12 g Lemak 8 g Karbohidrat 45 g').status,
        DetectionStatus.notDetected,
      );
      expect(
        detector
            .detect('Komposisi gula terigu. Berat Bersih: 250 g')
            .status,
        DetectionStatus.found,
      );
    });
  });
}
