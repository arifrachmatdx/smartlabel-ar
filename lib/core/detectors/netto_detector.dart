import '../models/parameter_result.dart';
import '../utils/text_normalizer.dart';

/// Detector informasi berat bersih / isi bersih (netto) pada label.
class NettoDetector {
  /// Nama parameter resmi untuk hasil evaluasi.
  static const String parameterName = 'Berat Bersih / Netto';

  /// Satuan massa/volume yang didukung (urutan terpanjang dulu).
  static const String _units = 'mg|gram|liter|kg|ml|gr|g|l';

  /// Angka bulat atau desimal (titik/koma).
  static const String _number = r'\d+(?:[.,]\d+)?';

  /// Frasa berat/isi bersih, termasuk variasi OCR yang sering muncul.
  static const String _keywords =
      r'(netto|neto|ntto|nett|'
      r'berat\s*:?\s*bersih|brt\.?\s*:?\s*bersih|beratbersih|'
      r'isi\s*bersih|isi\s*netto|isi\s*neto|'
      r'net\s*weight|net\s*content[s]?|net\s*wt\.?|'
      r'berat\s*net)';

  static const String _keywordAnchor =
      r'\b(?:netto|neto|ntto|nett|'
      r'berat\s*:?\s*bersih|brt\.?\s*:?\s*bersih|beratbersih|'
      r'isi\s*bersih|isi\s*netto|isi\s*neto|'
      r'net\s*weight|net\s*content[s]?|net\s*wt\.?|'
      r'berat\s*net)\b';

  /// Cadangan jarak jika kata kunci dan angka ada di frame yang sama.
  static const int _nearWindow = 120;

  /// Kata kunci netto diikuti nilai + satuan.
  static final RegExp _keywordWithValue = RegExp(
    '$_keywords'
    r'\s*:?\s*'
    '($_number)\\s*($_units)\\b',
  );

  /// Kata kunci + angka (satuan opsional) — OCR sering memisahkan "gr".
  static final RegExp _keywordWithNumber = RegExp(
    '$_keywords'
    r'\s*:?\s*'
    '($_number)(?:\\s*($_units))?\\b',
  );

  /// Angka + satuan tanpa kata kunci (perlu verifikasi).
  static final RegExp _valueOnly = RegExp('($_number)\\s*($_units)\\b');

  /// Hanya kata kunci berat (OCR belum menangkap angka di frame yang sama).
  static final RegExp _keywordOnly = RegExp(_keywordAnchor);

  static final RegExp _nutritionCue = RegExp(
    r'protein|lemak|karbohidrat|karbo|gula|natrium|serat|energi|'
    r'kkal|kcal|takaran|saji|serving|kolesterol|cholesterol|'
    r'vitamin|kalori|sodium',
  );

  /// Mendeteksi parameter netto dari [rawText] hasil OCR.
  ParameterResult detect(String rawText) {
    final text = _prepare(rawText);

    if (text.isEmpty) {
      return const ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.notDetected,
        confidence: 0.0,
      );
    }

    final keywordMatch = _firstUsable(_keywordWithValue.allMatches(text));
    if (keywordMatch != null) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.found,
        confidence: _confidenceFound(keywordMatch.group(1) ?? ''),
        detectedText: keywordMatch.group(0)?.trim(),
      );
    }

    final nearMatch = _detectKeywordNearWeight(text);
    if (nearMatch != null) return nearMatch;

    final keywordNumberMatch =
        _firstUsable(_keywordWithNumber.allMatches(text));
    if (keywordNumberMatch != null) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.found,
        confidence: 0.92,
        detectedText: keywordNumberMatch.group(0)?.trim(),
      );
    }

    final valueMatch = _firstUsable(
      _valueOnly.allMatches(text),
      skipNutrition: true,
      text: text,
    );
    if (valueMatch != null) {
      // Angka + satuan saja belum cukup. Netto yang valid butuh kata kunci
      // (berat/isi bersih, netto, net weight) apa pun besar angkanya.
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.needsVerification,
        confidence: 0.65,
        detectedText: valueMatch.group(0)?.trim(),
      );
    }

    final keywordOnlyMatch = _keywordOnly.firstMatch(text);
    if (keywordOnlyMatch != null) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.needsVerification,
        confidence: 0.70,
        detectedText: keywordOnlyMatch.group(0)?.trim(),
      );
    }

    return const ParameterResult(
      parameterName: parameterName,
      status: DetectionStatus.notDetected,
      confidence: 0.0,
    );
  }

  /// Rapikan kebingungan OCR yang umum pada kata netto dan angka berat.
  static String _prepare(String rawText) {
    var text = TextNormalizer.normalize(rawText);

    text = text.replaceAll(RegExp(r'\bnett[o0]\b'), 'netto');
    text = text.replaceAll(RegExp(r'\bnett\s+[o0]\b'), 'netto');
    // Font kemasan sering menukar i, l, dan h pada kata "bersih"
    // (Bersil, Berslh, Bersihi, Bersihh).
    text = text.replaceAll(
      RegExp(r'\b(?:8erat|berat|brat|brt)\s*:?\s*bers[il1h]{1,4}\b'),
      'berat bersih',
    );
    text = text.replaceAll(
      RegExp(r'\bbers[il1h]{1,4}\b'),
      'bersih',
    );
    text = text.replaceAll(RegExp(r'\bbrsih\b|\b8ersih\b'), 'bersih');
    text = text.replaceAll(RegExp(r'\b8erat\b'), 'berat');
    text = text.replaceAll(RegExp(r'berat\s+8ersih'), 'berat bersih');
    text = text.replaceAll(RegExp(r'berat\s+ber\s+sih'), 'berat bersih');
    text = text.replaceAll(RegExp(r'berat\s+brsih'), 'berat bersih');
    text = text.replaceAll(RegExp(r'brat\s+bersih'), 'berat bersih');

    text = text.replaceAllMapped(
      RegExp(r'\b(\d+(?:[.,]\d+)?)\s*[9q]r\b'),
      (m) => '${m[1]} gr',
    );
    text = text.replaceAllMapped(
      RegExp(r'\b(\d+(?:[.,]\d+)?)\s*g\s+r\b'),
      (m) => '${m[1]} gr',
    );

    text = _normalizeWeightNumbers(text);

    return text;
  }

  /// Perbaiki angka berat yang terbaca salah OCR (l00, 1OO, 1 00, dll).
  static String _normalizeWeightNumbers(String text) {
    // "1 00 g" → "100 g" (angka terpotong spasi).
    text = text.replaceAllMapped(
      RegExp(r'\b(\d)\s+(\d{2})\s*(mg|gram|kg|ml|gr|g|l)\b'),
      (m) => '${m[1]}${m[2]} ${m[3]}',
    );

    // Token angka + satuan dengan huruf mirip angka (l/I/o/O).
    text = text.replaceAllMapped(
      RegExp(
        r'\b([\d\soOil1|]{2,10})\s*(mg|gram|liter|kg|ml|gr|g|l)\b',
      ),
      (m) {
        final normalized = _ocrDigitsToNumber(m[1]!);
        if (normalized == null) return m[0]!;
        return '$normalized ${m[2]}';
      },
    );

    return text;
  }

  static String? _ocrDigitsToNumber(String raw) {
    var digits = raw.replaceAll(' ', '');
    digits = digits
        .replaceAll(RegExp(r'[oO]'), '0')
        .replaceAll(RegExp(r'[il|]'), '1');

    if (!RegExp(r'^\d+(?:[.,]\d+)?$').hasMatch(digits)) return null;

    final parsed = double.tryParse(digits.replaceAll(',', '.'));
    if (parsed == null || parsed == 0) return null;

    return digits;
  }

  /// Kata kunci netto dan angkanya terpisah (umum saat scan stream).
  ///
  /// Angka boleh berada jauh dari kata kunci karena teks beberapa frame
  /// digabung. Angka di tabel nilai gizi tetap diabaikan.
  static ParameterResult? _detectKeywordNearWeight(String text) {
    final keywordRe = RegExp(_keywordAnchor);
    final valueRe = RegExp('($_number)\\s*($_units)\\b');
    final keywords = keywordRe.allMatches(text).toList(growable: false);
    if (keywords.isEmpty) return null;

    RegExpMatch? bestValue;
    RegExpMatch? bestKeyword;
    var bestDistance = 1 << 30;

    for (final value in valueRe.allMatches(text)) {
      if (_isZeroWeight(value.group(1))) continue;
      if (_isNutritionContextAt(text, value.start, value.end)) continue;

      for (final keyword in keywords) {
        final distance = value.start >= keyword.end
            ? value.start - keyword.end
            : keyword.start - value.end;
        if (distance < bestDistance) {
          bestDistance = distance;
          bestValue = value;
          bestKeyword = keyword;
        }
      }
    }

    final value = bestValue;
    final keyword = bestKeyword;
    if (value == null || keyword == null) return null;

    final snippetStart = keyword.start < value.start ? keyword.start : value.start;
    final snippetEnd = keyword.end > value.end ? keyword.end : value.end;
    var snippet = text.substring(snippetStart, snippetEnd).trim();
    if (snippet.length > 80) {
      snippet = '${keyword.group(0)} ${value.group(0)}'.trim();
    }

    return ParameterResult(
      parameterName: parameterName,
      status: DetectionStatus.found,
      confidence: 0.94,
      detectedText: snippet.trim(),
    );
  }

  static RegExpMatch? _firstUsable(
    Iterable<RegExpMatch> matches, {
    bool skipNutrition = false,
    String? text,
  }) {
    for (final match in matches) {
      if (_isZeroWeight(_numberFrom(match))) continue;
      if (skipNutrition && text != null && _isNutritionContext(text, match)) {
        continue;
      }
      return match;
    }
    return null;
  }

  static String? _numberFrom(RegExpMatch match) {
    for (var i = 1; i <= match.groupCount; i++) {
      final group = match.group(i);
      if (group != null && RegExp(r'^\d+(?:[.,]\d+)?$').hasMatch(group)) {
        return group;
      }
    }
    return null;
  }

  static bool _isZeroWeight(String? number) {
    if (number == null) return true;
    final parsed = double.tryParse(number.replaceAll(',', '.'));
    return parsed == null || parsed == 0;
  }

  static bool _isNutritionContext(String text, RegExpMatch match) {
    return _isNutritionContextAt(text, match.start, match.end);
  }

  /// Angka milik tabel gizi, bukan berat kemasan.
  ///
  /// Petunjuk gizi harus menempel di depan angka. Kalau kata kunci netto
  /// ada di antara petunjuk itu dan angkanya, angka tetap dihitung netto.
  static bool _isNutritionContextAt(String text, int start, int end) {
    final windowStart = start > 24 ? start - 24 : 0;
    final before = text.substring(windowStart, start);
    final cue = _nutritionCue.firstMatch(before);
    if (cue == null) return false;
    final between = before.substring(cue.end);
    return !RegExp(_keywordAnchor).hasMatch(between);
  }

  /// Confidence 0.90–1.00 saat kata kunci + nilai ditemukan.
  static double _confidenceFound(String keyword) {
    final key = keyword.trim();
    if (key == 'netto' ||
        key == 'neto' ||
        key.contains('bersih') ||
        key.contains('netto')) {
      return 0.98;
    }
    if (key.contains('weight') || key.contains('content')) {
      return 0.95;
    }
    return 0.92;
  }
}
