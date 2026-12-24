import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/detectors/bpom_detector.dart';
import 'package:smartlabelar/core/models/parameter_result.dart';

void main() {
  late BpomDetector detector;

  setUp(() {
    detector = BpomDetector();
  });

  group('BpomDetector.detect', () {
    test('"BPOM RI MD 123456789012" → found', () {
      final result = detector.detect('BPOM RI MD 123456789012');

      expect(result.parameterName, 'BPOM / Nomor Izin Edar');
      expect(result.status, DetectionStatus.found);
      expect(result.confidence, 0.95);
      expect(result.detectedText, contains('123456789012'));
    });

    test('"BPOM RI ML 987654321098" → found', () {
      final result = detector.detect('BPOM RI ML 987654321098');

      expect(result.status, DetectionStatus.found);
      expect(result.confidence, 0.95);
      expect(result.detectedText, '987654321098');
    });

    test('"P-IRT No. 2153273012345-28" → found', () {
      final result = detector.detect('P-IRT No. 2153273012345-28');

      expect(result.status, DetectionStatus.found);
      expect(result.confidence, 0.95);
      expect(result.detectedText, '2153273012345-28');
    });

    test('"Nomor izin edar BPOM" → needsVerification', () {
      final result = detector.detect('Nomor izin edar BPOM');

      expect(result.status, DetectionStatus.needsVerification);
      expect(result.confidence, 0.60);
      expect(result.detectedText, isNotNull);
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

    test('huruf kapital dan spasi tidak konsisten tetap found', () {
      final result = detector.detect('  BpOm   Ri  Md123456789012  ');

      expect(result.status, DetectionStatus.found);
      expect(result.confidence, 0.95);
      expect(result.detectedText, contains('123456789012'));
    });

    test('"PIRT 2153273012345" → found', () {
      final result = detector.detect('PIRT 2153273012345');

      expect(result.status, DetectionStatus.found);
      expect(result.detectedText, '2153273012345');
    });

    test('"pirt 40191" kode pos → notDetected', () {
      final result = detector.detect('sni pirt 40191');

      expect(result.status, DetectionStatus.notDetected);
    });

    test('label depan SNI/Halal tanpa nomor izin → notDetected', () {
      final result = detector.detect(
        'HALAL INDONESIA SNI Diproduksi Oleh : ASANDI COOKIES Bandung 40191',
      );

      expect(result.status, DetectionStatus.notDetected);
    });
  });
}
