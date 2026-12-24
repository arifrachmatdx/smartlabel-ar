import '../models/parameter_result.dart';
import '../utils/text_normalizer.dart';

/// Detector informasi nilai gizi / nutrition facts pada label.
class NutritionDetector {
  static const String parameterName = 'Nilai Gizi';

  static final List<RegExp> _completePatterns = [
    RegExp(
      r'(?:informasi\s+nilai\s+gizi|nilai\s+gizi|nutrition\s+facts?'
      r'|nutrition\s+information)\s*:?\s*.{3,}',
    ),
    RegExp(r'energi\s*:?\s*\d+(?:[.,]\d+)?\s*(?:kkal|kcal|kj)'),
    RegExp(r'kalori\s*:?\s*\d+(?:[.,]\d+)?'),
    RegExp(r'protein\s*:?\s*\d+(?:[.,]\d+)?\s*g'),
    RegExp(r'lemak(?:\s+total)?\s*:?\s*\d+(?:[.,]\d+)?\s*g'),
    RegExp(r'karbohidrat(?:\s+total)?\s*:?\s*\d+(?:[.,]\d+)?\s*g'),
  ];

  static final List<RegExp> _partialPatterns = [
    RegExp(r'nilai\s+gizi'),
    RegExp(r'nutrition\s+facts?'),
    RegExp(r'\benergi\b|\bkalori\b|\bkkal\b'),
    RegExp(r'\bprotein\b|\blemak\b|\bkarbohidrat\b'),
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
