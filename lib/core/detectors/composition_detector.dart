import '../models/parameter_result.dart';
import '../utils/text_normalizer.dart';

/// Detector daftar komposisi / bahan pada label kemasan.
class CompositionDetector {
  static const String parameterName = 'Komposisi';

  static final List<RegExp> _completePatterns = [
    RegExp(
      r'(?:komposisi|ingredients|bahan(?:\s+baku)?)\s*:?\s*'
      r'.{8,}',
    ),
    // Frasa tambahan (OCR / label UMKM)
    RegExp(
      r'(?:komposisi|komposlsi|komposlsl|kompos isi|ingredients|'
      r'daftar\s+bahan|bahan\s+baku|terdiri\s+dari|dibuat\s+dari)\s*:?\s*'
      r'.{3,}',
    ),
    RegExp(r'komposisi\s*:?\s*\w+'),
    RegExp(r'bahan\s*:?\s*(?:terigu|gula|garam|minyak|susu|keju|tapioka)'),
    // Daftar bahan ber-koma tanpa kata "komposisi" (OCR sering melewatkan header)
    RegExp(
      r'(?:terigu|tepung|gula|garam|minyak|susu|keju|tapioka|telur|'
      r'santan|mentega|garam|coklat|vanili|ragi|air)\b'
      r'(?:\s*,\s*[\w]+(?:\s+[\w]+)?){2,}',
    ),
  ];

  static final List<RegExp> _partialPatterns = [
    RegExp(r'\bkomposisi\b'),
    RegExp(r'\bkomposlsi\b|\bkomposlsl\b'),
    RegExp(r'\bingredients\b'),
    RegExp(r'\bbahan\s+baku\b'),
    RegExp(r'\bbahan\b'),
    RegExp(r'daftar\s+bahan'),
    RegExp(r'terdiri\s+dari|dibuat\s+dari'),
    RegExp(r'\bterigu\b|\btapioka\b|\bmentega\b|\bsantan\b'),
  ];

  static final RegExp _ingredientToken = RegExp(
    r'\b(?:terigu|tepung|gula|garam|minyak|susu|keju|edam|tapioka|telur|'
    r'santan|mentega|margarin|coklat|cokelat|vanili|ragi)\b',
  );

  ParameterResult detect(String rawText) {
    final text = _prepare(rawText);

    if (text.isEmpty) {
      return const ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.notDetected,
        confidence: 0.0,
      );
    }

    if (_ingredientCount(text) >= 3) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.found,
        confidence: 0.93,
        detectedText: _snippet(text),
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

  /// Rapikan ejaan OCR yang sering muncul pada judul dan daftar bahan.
  static String _prepare(String rawText) {
    var text = TextNormalizer.normalize(rawText);
    text = text.replaceAll(
      RegExp(r'\bkompos(?:isi|isi|si|i|lsi|lsl|isl)\b'),
      'komposisi',
    );
    text = text.replaceAll(RegExp(r'\bkompi\b'), 'komposisi');
    text = text.replaceAll(
      RegExp(r'\bteriau\b|\bterlgu\b|\bter1gu\b'),
      'terigu',
    );
    text = text.replaceAll(RegExp(r'\bkelu\b|\bkeiu\b'), 'keju');
    text = text.replaceAll(RegExp(r'\bedan\b|\bede\b'), 'edam');
    text = text.replaceAll(RegExp(r'\bsantn\b'), 'santan');
    text = text.replaceAll(RegExp(r'\bmargarine\b'), 'margarin');
    return text;
  }

  static int _ingredientCount(String text) {
    return _ingredientToken
        .allMatches(text)
        .map((match) => match.group(0)!)
        .toSet()
        .length;
  }

  static String _snippet(String text) {
    final match = _ingredientToken.firstMatch(text);
    if (match == null) return text;
    final end = (match.start + 80).clamp(0, text.length);
    final snippet = text.substring(match.start, end).trim();
    return snippet.length < text.length - match.start
        ? '$snippet...'
        : snippet;
  }

  static RegExpMatch? _firstMatch(String text, List<RegExp> patterns) {
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) return match;
    }
    return null;
  }
}
