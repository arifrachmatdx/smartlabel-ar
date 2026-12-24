import '../models/parameter_result.dart';
import '../utils/text_normalizer.dart';

/// Detector informasi/logo halal pada teks label kemasan.
class HalalDetector {
  static const String parameterName = 'Halal';

  static final List<RegExp> _idPatterns = [
    RegExp(r'halal[\s\-:]*id[\s\-.:]*(\d{8,})'),
    RegExp(r'id\s*halal\s*:?\s*(\d{8,})'),
    RegExp(r'no\.?\s*reg\.?\s*halal\s*:?\s*([a-z0-9\-/]{8,})'),
    RegExp(r'nomor\s+reg(?:istrasi)?\s+halal\s*:?\s*([a-z0-9\-/]{8,})'),
  ];

  static final List<RegExp> _completePatterns = [
    RegExp(r'halal\s+(?:mui|lpomm|bpjph)'),
    RegExp(r'(?:mui|lpomm|bpjph)\s+halal'),
    RegExp(r'logo\s+halal'),
    RegExp(r'sertifikat\s+halal'),
    RegExp(r'halal\s*indonesia'),
    RegExp(r'indonesia\s*halal'),
    RegExp(r'halalindonesia'),
    RegExp(r'halal.{0,60}indones'),
    RegExp(r'indones.{0,60}halal'),
    RegExp(r'h\s*a\s*l\s*a\s*l.{0,40}indones'),
    RegExp(r'halal[\s\-:]*id[\s\-.:]*\d*'),
    RegExp(r'halalid[\s\-.:]*\d*'),
    RegExp(r'halal[\s\-]+id\b'),
    RegExp(r'no\.?\s*halal\s*:?\s*[\w\-./]+'),
    RegExp(r'id\s*halal\s*:?\s*[\w\-./]+'),
  ];

  static final List<RegExp> _partialPatterns = [
    RegExp(r'\bhalal\b'),
    RegExp(r'\bmui\b'),
    RegExp(r'\blpomm\b'),
    RegExp(r'\bbpjph\b'),
    RegExp(r'halalid'),
    RegExp(r'logo\s+halal|sertifikat\s+halal'),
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

    final id = _extractId(text);
    if (id != null) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.found,
        confidence: 0.95,
        detectedText: id,
      );
    }

    final completeMatch = _firstMatch(text, _completePatterns);
    if (completeMatch != null) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.found,
        confidence: 0.95,
        detectedText: completeMatch.group(0)?.trim(),
      );
    }

    final partialMatch = _firstMatch(text, _partialPatterns);
    if (partialMatch != null) {
      final token = partialMatch.group(0)?.trim() ?? '';
      final isHalalWord = token == 'halal' || token == 'halalid';
      return ParameterResult(
        parameterName: parameterName,
        status: isHalalWord
            ? DetectionStatus.found
            : DetectionStatus.needsVerification,
        confidence: isHalalWord ? 0.9 : 0.60,
        detectedText: token,
      );
    }

    return const ParameterResult(
      parameterName: parameterName,
      status: DetectionStatus.notDetected,
      confidence: 0.0,
    );
  }

  static String? _extractId(String text) {
    for (final pattern in _idPatterns) {
      final match = pattern.firstMatch(text);
      final id = match?.group(1)?.trim();
      if (id != null && id.isNotEmpty) return id;
    }
    return null;
  }

  static RegExpMatch? _firstMatch(String text, List<RegExp> patterns) {
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) return match;
    }
    return null;
  }
}
