import '../models/parameter_result.dart';
import '../utils/text_normalizer.dart';

/// Detector informasi alergen pada label kemasan.
///
/// Hanya mengenali frasa peringatan alergen, bukan nama bahan di komposisi.
class AllergenDetector {
  static const String parameterName = 'Alergen';

  static const String _allergenCue =
      r'(?:alergen|allergens?|informasi\s+alergen|'
      r'produk\s+ini\s+mengandung|may\s+contain|'
      r'peringatan\s*(?:alergen|bahaya)?|'
      r'contains?\s+allergens?)';

  static final List<RegExp> _completePatterns = [
    RegExp('$_allergenCue\\s*:?\\s*.{3,}'),
    RegExp(r'peringatan\s*:?\s*produk\s+ini\s+mengandung.{2,}'),
    RegExp(r'produk\s+ini\s+mengandung\s+.{2,}'),
    RegExp(r'may\s+contain\s+.{2,}'),
    RegExp(
      r'(?:alergen|allergens?)\s*:?\s*'
      r'(?:mengandung|contains?)\s+.{2,}',
    ),
  ];

  static final List<RegExp> _partialPatterns = [
    RegExp(r'\balergen\b|\ballergens?\b'),
    RegExp(r'informasi\s+alergen'),
    RegExp(r'produk\s+ini\s+mengandung'),
    RegExp(r'may\s+contain'),
    RegExp(r'peringatan\s*(?:alergen|bahaya)'),
    RegExp(r'peringatan\s*:?\s*produk'),
  ];

  ParameterResult detect(String rawText) {
    final text = TextNormalizer.normalize(rawText);

    if (text.isEmpty) {
      return const ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.notDetected,
        confidence: 0.0,
      );
    }

    final completeMatch = _firstMatch(text, _completePatterns);
    if (completeMatch != null) {
      final snippet = completeMatch.group(0)!.trim();
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.found,
        confidence: 0.95,
        detectedText:
            snippet.length > 80 ? '${snippet.substring(0, 80)}...' : snippet,
      );
    }

    final partialMatch = _firstMatch(text, _partialPatterns);
    if (partialMatch != null) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.needsVerification,
        confidence: 0.60,
        detectedText: partialMatch.group(0)?.trim(),
      );
    }

    return const ParameterResult(
      parameterName: parameterName,
      status: DetectionStatus.notDetected,
      confidence: 0.0,
    );
  }

  static RegExpMatch? _firstMatch(String text, List<RegExp> patterns) {
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) return match;
    }
    return null;
  }
}
