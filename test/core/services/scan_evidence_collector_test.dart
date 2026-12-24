import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/catalog/product_catalog.dart';
import 'package:smartlabelar/core/models/parameter_result.dart';
import 'package:smartlabelar/core/services/scan_evidence_collector.dart';

void main() {
  group('ScanEvidenceCollector', () {
    late ScanEvidenceCollector collector;

    setUp(() {
      collector = ScanEvidenceCollector();
      collector.reset();
    });

    ParameterResult p(
      String name,
      DetectionStatus status, {
      double confidence = 0.5,
      String? text,
    }) {
      return ParameterResult(
        parameterName: name,
        status: status,
        confidence: confidence,
        detectedText: text,
      );
    }

    test('notDetected kemudian found → hasil found', () {
      collector.merge(
        [p('Berat Bersih / Netto', DetectionStatus.notDetected)],
        'frame a',
      );
      collector.merge(
        [
          p(
            'Berat Bersih / Netto',
            DetectionStatus.found,
            confidence: 0.95,
            text: 'netto 100 g',
          ),
        ],
        'frame b',
      );

      expect(
        collector.bestResults['Berat Bersih / Netto']!.status,
        DetectionStatus.found,
      );
    });

    test('found kemudian notDetected → tetap found', () {
      collector.merge(
        [
          p(
            'Berat Bersih / Netto',
            DetectionStatus.found,
            confidence: 0.9,
            text: '100 g',
          ),
        ],
        'frame a',
      );
      collector.merge(
        [p('Berat Bersih / Netto', DetectionStatus.notDetected)],
        'frame b',
      );

      expect(
        collector.bestResults['Berat Bersih / Netto']!.status,
        DetectionStatus.found,
      );
      expect(
        collector.bestResults['Berat Bersih / Netto']!.detectedText,
        '100 g',
      );
    });

    test('needsVerification kemudian found → menjadi found', () {
      collector.merge(
        [
          p(
            'BPOM / Nomor Izin Edar',
            DetectionStatus.needsVerification,
            confidence: 0.6,
            text: 'bpom',
          ),
        ],
        'frame a',
      );
      collector.merge(
        [
          p(
            'BPOM / Nomor Izin Edar',
            DetectionStatus.found,
            confidence: 0.95,
            text: 'bpom ri md 123',
          ),
        ],
        'frame b',
      );

      expect(
        collector.bestResults['BPOM / Nomor Izin Edar']!.status,
        DetectionStatus.found,
      );
    });

    test('found confidence 0.85 kemudian 0.95 → simpan 0.95', () {
      collector.merge(
        [
          p(
            'Berat Bersih / Netto',
            DetectionStatus.found,
            confidence: 0.85,
            text: 'old',
          ),
        ],
        'a',
      );
      collector.merge(
        [
          p(
            'Berat Bersih / Netto',
            DetectionStatus.found,
            confidence: 0.95,
            text: 'new',
          ),
        ],
        'b',
      );

      final best = collector.bestResults['Berat Bersih / Netto']!;
      expect(best.confidence, 0.95);
      expect(best.detectedText, 'new');
    });

    test('raw text duplikat tidak disimpan berulang', () {
      collector.merge(
        [p('Halal', DetectionStatus.notDetected)],
        'teks sama',
      );
      collector.merge(
        [p('Halal', DetectionStatus.notDetected)],
        'teks sama',
      );
      collector.merge(
        [p('Halal', DetectionStatus.notDetected)],
        'teks lain',
      );

      expect(collector.uniqueRawTexts, ['teks sama', 'teks lain']);
    });

    test('reset menghapus seluruh evidence', () {
      collector.merge(
        [
          p(
            'Berat Bersih / Netto',
            DetectionStatus.found,
            confidence: 0.9,
          ),
        ],
        'teks',
      );
      expect(collector.foundCount, 1);

      collector.reset();
      expect(collector.foundCount, 0);
      expect(collector.uniqueRawTexts, isEmpty);
      expect(collector.bestResults, isEmpty);
      expect(collector.processedFrames, 0);
    });

    test('cuplikan lebih lengkap menggantikan yang pendek', () {
      collector.merge(
        [
          p(
            'Kedaluwarsa',
            DetectionStatus.found,
            confidence: 0.95,
            text: 'sebelum:',
          ),
        ],
        'frame a',
      );
      collector.merge(
        [
          p(
            'Kedaluwarsa',
            DetectionStatus.found,
            confidence: 0.95,
            text: 'baik digunakan sebelum: 2026',
          ),
        ],
        'frame b',
      );

      expect(
        collector.bestResults['Kedaluwarsa']!.detectedText,
        'baik digunakan sebelum: 2026',
      );
    });

    test('combinedRawText menggabungkan frame sebelumnya', () {
      collector.merge(
        [p('Halal', DetectionStatus.notDetected)],
        'netto',
      );

      expect(
        collector.combinedRawText(extra: '100 g'),
        'netto\n100 g',
      );
    });

    test('parameter belum ditemukan menjadi notDetected pada hasil akhir', () {
      collector.merge(
        [
          p(
            'Berat Bersih / Netto',
            DetectionStatus.found,
            confidence: 0.95,
            text: '150 g',
          ),
        ],
        'berat bersih 150 g',
      );

      final result = collector.toScanResult();
      expect(result.detectorResults, hasLength(8));
      expect(
        result.detectorResults
            .where((r) => r.status == DetectionStatus.found)
            .length,
        1,
      );
      expect(
        result.detectorResults
            .where((r) => r.status == DetectionStatus.notDetected)
            .length,
        7,
      );
      expect(result.completenessPercentage, closeTo(12.5, 0.01));
    });

    test('kunci setelah nama katalog + 1 parameter found', () {
      final accepted = collector.tryAcceptFrame(
        incomingResults: [
          p('Halal', DetectionStatus.found, confidence: 0.95, text: 'halal'),
        ],
        rawText: 'CHEESE STICK\nHALAL INDONESIA',
        productName: 'Cheese Stick',
        frameMatch: ProductCatalog.match('CHEESE STICK'),
      );

      expect(accepted, isTrue);
      expect(collector.isLocked, isTrue);
      expect(collector.lockedProduct?.id, 'cheese_stick');
      expect(collector.toScanResult().catalogProduct?.producer, 'Asandi Cookies');
      expect(collector.toScanResult().productName, 'Cheese Stick');
    });

    test('nama katalog langsung mengunci tanpa menunggu parameter', () {
      collector.tryAcceptFrame(
        incomingResults: [p('Halal', DetectionStatus.notDetected)],
        rawText: 'Cheese Stick Asandi',
        productName: 'Cheese Stick',
        frameMatch: ProductCatalog.match('Cheese Stick'),
      );

      expect(collector.isLocked, isTrue);
      expect(collector.lockedProduct?.id, 'cheese_stick');
      expect(collector.foundCount, 0);
    });

    test('nama kemasan lain mereset sesi lalu memindai produk baru', () {
      collector.tryAcceptFrame(
        incomingResults: [
          p('Halal', DetectionStatus.found, confidence: 0.95, text: 'halal'),
        ],
        rawText: 'Cheese Stick Halal',
        productName: 'Cheese Stick',
        frameMatch: ProductCatalog.match('Cheese Stick'),
      );
      expect(collector.lockedProduct?.id, 'cheese_stick');
      expect(collector.foundCount, 1);

      final accepted = collector.tryAcceptFrame(
        incomingResults: [
          p('Halal', DetectionStatus.found, confidence: 0.9, text: 'halal'),
          p(
            'Berat Bersih / Netto',
            DetectionStatus.found,
            confidence: 0.9,
            text: '100 gr',
          ),
        ],
        rawText: 'Telur Gabus Keju Raffasa Halal Netto 100 gr',
        productName: 'Telur Gabus Keju',
        frameMatch: ProductCatalog.match('Telur Gabus Keju'),
      );

      expect(accepted, isTrue);
      expect(collector.lockedProduct?.id, 'telur_gabus_keju');
      expect(collector.foundCount, 2);
      expect(
        collector.uniqueRawTexts.join(' '),
        isNot(contains('Cheese Stick')),
      );
    });

    test('frame campur Telur Gabus + Cheese Stick ditolak setelah kunci', () {
      collector.tryAcceptFrame(
        incomingResults: [
          p('Halal', DetectionStatus.found, confidence: 0.95, text: 'halal'),
        ],
        rawText: 'Telur Gabus Keju Raffasa Halal',
        productName: 'Telur Gabus Keju',
        frameMatch: ProductCatalog.match('Telur Gabus Keju'),
      );
      expect(collector.lockedProduct?.id, 'telur_gabus_keju');

      final rejected = collector.tryAcceptFrame(
        incomingResults: [
          p(
            'Komposisi',
            DetectionStatus.found,
            confidence: 0.9,
            text: 'tepung',
          ),
        ],
        rawText: 'TELUR GABUS KEJU\nCHEESE STICK\nKomposisi: tepung terigu',
        productName: 'Telur Gabus Keju',
        frameMatch: ProductCatalog.match(
          'TELUR GABUS KEJU\nCHEESE STICK\nKomposisi: tepung terigu',
        ),
      );

      expect(rejected, isFalse);
      expect(collector.foundCount, 1);
      expect(collector.lockedProduct?.id, 'telur_gabus_keju');
    });

    test('sisi belakang tanpa nama produk lain tetap di-merge', () {
      collector.tryAcceptFrame(
        incomingResults: [
          p('Halal', DetectionStatus.found, confidence: 0.95, text: 'halal'),
        ],
        rawText: 'Cheese Stick Halal',
        productName: 'Cheese Stick',
        frameMatch: ProductCatalog.match('Cheese Stick'),
      );

      final accepted = collector.tryAcceptFrame(
        incomingResults: [
          p(
            'Komposisi',
            DetectionStatus.found,
            confidence: 0.9,
            text: 'tepung terigu',
          ),
        ],
        rawText: 'Komposisi: tepung terigu, keju',
        productName: null,
        frameMatch: null,
      );

      expect(accepted, isTrue);
      expect(collector.foundCount, 2);
      expect(collector.lockedProduct?.id, 'cheese_stick');
    });

    test('reset menghapus kunci produk', () {
      collector.tryAcceptFrame(
        incomingResults: [
          p('Halal', DetectionStatus.found, confidence: 0.95, text: 'halal'),
        ],
        rawText: 'Cheese Stick Halal',
        productName: 'Cheese Stick',
        frameMatch: ProductCatalog.match('Cheese Stick'),
      );
      expect(collector.isLocked, isTrue);

      collector.reset();
      expect(collector.isLocked, isFalse);
      expect(collector.foundCount, 0);
      expect(collector.productName, isNull);
    });

    test('nama katalog tanpa kunci tetap mengisi produsen di hasil', () {
      collector.merge(
        [p('Halal', DetectionStatus.notDetected)],
        'Cheese Stick Asandi',
        productName: 'Cheese Stick',
      );

      final result = collector.toScanResult();
      expect(result.catalogProduct?.producer, 'Asandi Cookies');
      expect(result.displayProductName, 'Cheese Stick');
    });
  });
}
