import '../detectors/allergen_detector.dart';
import '../detectors/bpom_detector.dart';
import '../detectors/composition_detector.dart';
import '../detectors/expiry_detector.dart';
import '../detectors/halal_detector.dart';
import '../detectors/netto_detector.dart';
import '../detectors/nutrition_detector.dart';
import '../detectors/producer_detector.dart';
import '../detectors/product_name_detector.dart';
import '../models/parameter_result.dart';
import '../models/scan_result.dart';

/// Mesin evaluasi kelengkapan label kemasan.
///
/// Menerima teks OCR mentah, menjalankan seluruh detector,
/// lalu menyusun [ScanResult].
class EvaluationEngine {
  EvaluationEngine({
    HalalDetector? halalDetector,
    BpomDetector? bpomDetector,
    CompositionDetector? compositionDetector,
    ExpiryDetector? expiryDetector,
    ProducerDetector? producerDetector,
    NettoDetector? nettoDetector,
    NutritionDetector? nutritionDetector,
    AllergenDetector? allergenDetector,
  })  : _halalDetector = halalDetector ?? HalalDetector(),
        _bpomDetector = bpomDetector ?? BpomDetector(),
        _compositionDetector = compositionDetector ?? CompositionDetector(),
        _expiryDetector = expiryDetector ?? ExpiryDetector(),
        _producerDetector = producerDetector ?? ProducerDetector(),
        _nettoDetector = nettoDetector ?? NettoDetector(),
        _nutritionDetector = nutritionDetector ?? NutritionDetector(),
        _allergenDetector = allergenDetector ?? AllergenDetector();

  final HalalDetector _halalDetector;
  final BpomDetector _bpomDetector;
  final CompositionDetector _compositionDetector;
  final ExpiryDetector _expiryDetector;
  final ProducerDetector _producerDetector;
  final NettoDetector _nettoDetector;
  final NutritionDetector _nutritionDetector;
  final AllergenDetector _allergenDetector;

  /// Mengevaluasi [rawOcrText] dengan seluruh detector → [ScanResult].
  ScanResult evaluate(String rawOcrText) {
    final results = <ParameterResult>[
      _halalDetector.detect(rawOcrText),
      _bpomDetector.detect(rawOcrText),
      _compositionDetector.detect(rawOcrText),
      _expiryDetector.detect(rawOcrText),
      _producerDetector.detect(rawOcrText),
      _nettoDetector.detect(rawOcrText),
      _nutritionDetector.detect(rawOcrText),
      _allergenDetector.detect(rawOcrText),
    ];

    return ScanResult.fromDetectorResults(
      results: results,
      rawOcrText: rawOcrText,
      productName: ProductNameDetector.detect(rawOcrText),
    );
  }
}
