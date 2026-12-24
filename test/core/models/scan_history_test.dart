import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/catalog/product_catalog.dart';
import 'package:smartlabelar/core/models/parameter_result.dart';
import 'package:smartlabelar/core/models/scan_history_entry.dart';
import 'package:smartlabelar/core/models/scan_result.dart';

void main() {
  group('ScanResult serialization', () {
    test('round-trip json', () {
      final original = ScanResult.fromDetectorResults(
        results: const [
          ParameterResult(
            parameterName: 'Halal',
            status: DetectionStatus.found,
            confidence: 0.95,
            detectedText: '32110001375450622',
          ),
          ParameterResult(
            parameterName: 'Komposisi',
            status: DetectionStatus.notDetected,
          ),
        ],
        productName: 'Cheese Stick',
        rawOcrText: 'sample ocr',
      );

      final restored = ScanResult.fromJson(original.toJson());

      expect(restored.productName, 'Cheese Stick');
      expect(restored.rawOcrText, 'sample ocr');
      expect(restored.detectorResults, hasLength(2));
      expect(restored.parameters.first.detectedText, '32110001375450622');
      expect(restored.completenessPercentage, 50);
    });

    test('round-trip json menyimpan catalogProduct', () {
      final original = ScanResult.fromDetectorResults(
        results: const [
          ParameterResult(
            parameterName: 'Halal',
            status: DetectionStatus.found,
          ),
        ],
        productName: 'CHEESE STICK OCR',
        catalogProduct: ProductCatalog.byId('cheese_stick'),
      );

      final restored = ScanResult.fromJson(original.toJson());
      expect(restored.catalogProduct?.id, 'cheese_stick');
      expect(restored.displayProductName, 'Cheese Stick');
      expect(restored.productName, 'Cheese Stick');
    });
  });

  group('ScanHistoryEntry serialization', () {
    test('round-trip json', () {
      final entry = ScanHistoryEntry(
        id: '1',
        savedAt: DateTime(2026, 8, 19, 12, 30),
        result: ScanResult.fromDetectorResults(
          results: const [
            ParameterResult(
              parameterName: 'Halal',
              status: DetectionStatus.found,
            ),
          ],
          productName: 'Produk Uji',
        ),
      );

      final restored = ScanHistoryEntry.fromJson(entry.toJson());

      expect(restored.id, '1');
      expect(restored.title, 'Produk Uji');
      expect(restored.result.parameters, hasLength(1));
    });
  });
}
