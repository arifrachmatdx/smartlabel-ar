import '../models/parameter_result.dart';
import '../utils/text_normalizer.dart';

/// Detector informasi tanggal kedaluwarsa / best before pada label.
class ExpiryDetector {
  static const String parameterName = 'Kedaluwarsa';

  static const String _date =
      r'(?:\d{1,2}[/\-.]\d{1,2}[/\-.]\d{2,4}|'
      r'\d{1,2}[/\-.]\d{2,4}|'
      r'\d{1,2}\s+\w+\s+\d{2,4}|'
      r'(?:jan|feb|mar|apr|mei|may|jun|jul|agu|aug|sep|okt|oct|nov|des|dec)'
      r'[a-z]*\.?\s*\d{2,4}|'
      r'20\d{2})';

  static const String _sebelum =
      r'(?:sebelum|sebefum|sebelun|sebelom|sebclum|sebetum|seblm|sblm|sebelurn)';

  static const String _expiryWord =
      r'(?:kedaluwarsa|kadaluarsa|kadaluwarsa|kedaluarsa|'
      r'expired?(?:\s+date)?|best\s+before|'
      r'exp(?:iry)?(?:\s+date)?|bb|bds|tgl\.?\s*exp|tgl\.?\s*ed)';

  static final String _anchor =
      r'\b(?:baik\s+digunakan|baik\s+di\s*gunakan|digunakan|'
      r'kode\s+produksi|kedaluwarsa|kadaluarsa|best\s+before|'
      '$_sebelum|'
      r'exp(?:iry)?|bb|bds|tgl\s*ed|tanggal\s+(?:kedaluwarsa|kadaluarsa)|'
      r'berlaku\s+(?:hingga|sampai))\b';

  static const int _nearWindow = 140;

  static final RegExp _monthYear = RegExp(
    r'\b(0?[1-9]|1[0-2])\s*[/\-.]\s*(20(?:2[0-9]|3[0-9]))\b',
  );

  static final RegExp _yearGrid = RegExp(
    r'20(?:2[0-9]|3[0-9])(?:\s+20(?:2[0-9]|3[0-9])){1,5}',
  );

  static final RegExp _monthStampGrid = RegExp(
    r'(?:\b[1-9]\b|\b1[0-2]\b)(?:\s+(?:\b[1-9]\b|\b1[0-2]\b)){2,}',
  );

  static final List<RegExp> _completePatterns = [
    RegExp('$_expiryWord\\s*:?\\s*$_date'),
    RegExp(
      r'tanggal\s+(?:kedaluwarsa|kadaluarsa)\s*:?\s*'
      '$_date',
    ),
    RegExp(
      r'tgl\.?\s*(?:kedaluwarsa|kadaluarsa|exp|ed)\s*:?\s*'
      '$_date',
    ),
    RegExp(
      r'(?:exp|bb|bds|ed)\s*\.?\s*:?\s*'
      '$_date',
    ),
    RegExp('$_sebelum\\s+tanggal\\s*:?\\s*$_date'),
    RegExp(
      r'use\s+by\s*:?\s*'
      '$_date',
    ),
    RegExp(
      r'berlaku\s+(?:hingga|sampai|sd|s/?d\.?)\s*:?\s*'
      '$_date',
    ),
    RegExp('baik.{0,40}$_sebelum\\s*:?\\s*$_date'),
    RegExp(r'baik.{0,40}20\d{2}'),
    RegExp('$_sebelum.{0,80}20\\d{2}'),
    RegExp(_monthYear.pattern),
    RegExp(_yearGrid.pattern),
    RegExp(r'baik\s+di\s*gunakan\s+sebelum'),
    RegExp(r'baik\s+digunakan\s+sblm'),
    RegExp('baik.{0,24}$_sebelum'),
    RegExp('baik\\s+di\\s*guna\\w*\\s+$_sebelum'),
    RegExp(r'baik\s+di\s*konsumsi'),
    RegExp('(?:di)?guna(?:kan)?\\s+$_sebelum'),
    RegExp(
      r'(?:di)?konsumsi\s+'
      '$_sebelum',
    ),
    RegExp(r'berlaku\s+(?:hingga|sampai|sd|s/?d)'),
    RegExp('$_sebelum\\s*:'),
    RegExp(r'baik\s+digunakan\s*:'),
  ];

  static final List<RegExp> _partialPatterns = [
    RegExp(r'kedaluwarsa|kadaluarsa|kadaluwarsa|kedaluarsa'),
    RegExp(r'best\s+before'),
    RegExp(r'baik\s+digunakan'),
    RegExp(r'baik\s+di\s*gunakan'),
    RegExp(r'\bexpired?\b'),
    RegExp(r'\bexp(?:iry)?\b'),
    RegExp(r'\bbb\b'),
    RegExp(r'\bbds\b'),
    RegExp(r'tanggal\s+(?:kedaluwarsa|kadaluarsa)'),
    RegExp('$_sebelum\\s+tanggal'),
    RegExp(r'use\s+by'),
    RegExp(r'berlaku\s+(?:hingga|sampai)'),
    RegExp(r'kode\s+produksi'),
    RegExp(_sebelum),
  ];

  ParameterResult detect(String rawText) {
    final text = _prepare(rawText);

    if (text.isEmpty) {
      return const ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.notDetected,
        confidence: 0.0,
      );
    }

    final completeMatch = _firstMatch(text, _completePatterns);
    if (completeMatch != null) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.found,
        confidence: _confidenceFor(completeMatch.group(0) ?? ''),
        detectedText: _withNearbyDate(text, completeMatch),
      );
    }

    final nearMatch = _detectAnchorNearDate(text);
    if (nearMatch != null) return nearMatch;

    final gridMatch = _detectMonthYearGrid(text);
    if (gridMatch != null) return gridMatch;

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

  static String _prepare(String rawText) {
    var text = TextNormalizer.normalize(rawText);
    text = text.replaceAll(RegExp(r'k[ea]d[ao0]luw?arsa'), 'kedaluwarsa');
    text = text.replaceAll(RegExp(r'c[ea]d[ao0]luw?arsa'), 'kedaluwarsa');
    text = text.replaceAll(RegExp(r'dlgunakan'), 'digunakan');
    text = text.replaceAll(
      RegExp(r'baik\s+di\s+guna\s+kan'),
      'baik di gunakan',
    );
    text = text.replaceAll(
      RegExp(r'baik\s+di\s*guna\s*kan'),
      'baik di gunakan',
    );
    return text;
  }

  /// Frasa kedaluwarsa dan tanggal/tahun terpisah (scan stream / OCR terpotong).
  static ParameterResult? _detectAnchorNearDate(String text) {
    final anchorRe = RegExp(_anchor);

    for (final anchor in anchorRe.allMatches(text)) {
      final from = anchor.start;
      final to = (anchor.end + _nearWindow).clamp(0, text.length);
      final window = text.substring(from, to);

      final monthYear = _monthYear.firstMatch(window);
      if (monthYear != null) {
        return _foundResult(text, from, from + monthYear.end);
      }

      final yearGrid = _yearGrid.firstMatch(window);
      if (yearGrid != null) {
        return _foundResult(text, from, from + yearGrid.end);
      }

      final year = RegExp(r'20(?:2[0-9]|3[0-9])').firstMatch(window);
      if (year != null) {
        return _foundResult(text, from, from + year.end);
      }
    }

    return null;
  }

  /// Stempel bulan (1–12) + deret tahun tanpa frasa "baik digunakan sebelum".
  static ParameterResult? _detectMonthYearGrid(String text) {
    final years = _yearGrid.firstMatch(text);
    if (years == null) return null;

    final before = text.substring(
      (years.start - 80).clamp(0, text.length),
      years.start,
    );
    final hasMonthGrid =
        _monthStampGrid.hasMatch(before) ||
        _monthStampGrid.hasMatch(
          text.substring(years.start, (years.end + 40).clamp(0, text.length)),
        );

    if (!hasMonthGrid && !_hasMultipleYears(years.group(0)!)) {
      return null;
    }

    final start = hasMonthGrid
        ? (years.start - 40).clamp(0, text.length)
        : years.start;
    final snippet = text.substring(start, years.end).trim();
    return ParameterResult(
      parameterName: parameterName,
      status: DetectionStatus.found,
      confidence: hasMonthGrid ? 0.93 : 0.90,
      detectedText: snippet.length > 80
          ? '${snippet.substring(0, 80)}...'
          : snippet,
    );
  }

  static bool _hasMultipleYears(String value) {
    return RegExp(r'20(?:2[0-9]|3[0-9])').allMatches(value).length >= 2;
  }

  static ParameterResult _foundResult(String text, int start, int end) {
    var snippet = text.substring(start, end.clamp(0, text.length)).trim();
    if (snippet.length > 80) snippet = '${snippet.substring(0, 80)}...';
    return ParameterResult(
      parameterName: parameterName,
      status: DetectionStatus.found,
      confidence: 0.94,
      detectedText: snippet,
    );
  }

  static double _confidenceFor(String matched) {
    if (_monthYear.hasMatch(matched) || _yearGrid.hasMatch(matched)) {
      return 0.92;
    }
    return 0.95;
  }

  /// Ambil tahun/tanggal di dekat frasa, agar bukti tidak berhenti di "sebelum:".
  static String _withNearbyDate(String text, RegExpMatch match) {
    final end = (match.end + 100).clamp(0, text.length);
    final window = text.substring(match.start, end);

    final monthYear = _monthYear.firstMatch(window);
    if (monthYear != null) {
      return window.substring(0, monthYear.end).trim();
    }

    final date = RegExp(
      r'\d{1,2}[/\-.]\d{1,2}[/\-.]\d{2,4}|\d{1,2}[/\-.]\d{2,4}',
    ).firstMatch(window);
    if (date != null) {
      return window.substring(0, date.end).trim();
    }

    final yearGrid = _yearGrid.firstMatch(window);
    if (yearGrid != null) {
      return window.substring(0, yearGrid.end).trim();
    }

    final year = RegExp(r'20(?:2[0-9]|3[0-9])').firstMatch(window);
    if (year != null) {
      return window.substring(0, year.end).trim();
    }

    return match.group(0)?.trim() ?? '';
  }

  static RegExpMatch? _firstMatch(String text, List<RegExp> patterns) {
    for (final pattern in patterns) {
      final match = pattern.firstMatch(text);
      if (match != null) return match;
    }
    return null;
  }
}
