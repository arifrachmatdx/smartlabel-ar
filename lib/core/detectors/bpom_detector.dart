import '../models/parameter_result.dart';
import '../utils/text_normalizer.dart';

/// Detector nomor izin edar / registrasi BPOM (atau setara) pada label.
class BpomDetector {
  static const String parameterName = 'BPOM / Nomor Izin Edar';

  /// Nomor izin edar / P-IRT umumnya panjang (≥10 digit), bukan kode pos.
  static const String _regNumber = r'(\d{10,}(?:-\d+)?)';

  static final List<RegExp> _completePatterns = [
    RegExp(r'bpom\s+ri\s+md\s*' + _regNumber),
    RegExp(r'bpom\s+ri\s+ml\s*' + _regNumber),
    RegExp(r'p-irt\s*(?:no\.?\s*)?' + _regNumber),
    RegExp(r'pirt\s*(?:no\.?\s*)?' + _regNumber),
    RegExp(r'nomor\s+izin\s+edar\s*:?\s*' + _regNumber),
  ];

  static final List<RegExp> _partialPatterns = [
    RegExp(r'nomor\s+izin\s+edar'),
    RegExp(r'izin\s+edar'),
    RegExp(r'\bbpom\b'),
    RegExp(r'p-irt'),
    RegExp(r'\bpirt\b'),
  ];

  static final RegExp _sniOnlyContext = RegExp(r'\bsni\b');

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
      final number = completeMatch.group(1)?.trim() ??
          completeMatch.group(0)?.trim();
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.found,
        confidence: 0.95,
        detectedText: number,
      );
    }

    if (_sniOnlyContext.hasMatch(text) &&
        !RegExp(r'\bbpom\b|p-irt|nomor\s+izin\s+edar').hasMatch(text)) {
      return const ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.notDetected,
        confidence: 0.0,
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
