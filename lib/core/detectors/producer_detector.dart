import '../models/parameter_result.dart';
import '../utils/text_normalizer.dart';

/// Detector informasi produsen / pembuat pada label kemasan.
///
/// Mendeteksi frasa label produsen (mis. "Diproduksi Oleh", "Dibuat Oleh",
/// "Produsen", "Dikemas Oleh", "Didistribusikan Oleh", dll.).
class ProducerDetector {
  static const String parameterName = 'Produsen';

  /// Frasa utama yang valid sebagai bukti produsen (status found).
  static final List<RegExp> _foundPatterns = [
    // Diproduksi
    RegExp(r'\b(diproduksi\s+oleh)\b'),
    RegExp(r'\b(diproduksi\s+di)\b'),
    RegExp(r'\b(diproduksi\s+untuk)\b'),
    RegExp(r'\b(diproduksi\s*:)\b'),
    RegExp(r'\b(diproduksi)\b'),
    // Dibuat
    RegExp(r'\b(dibuat\s+oleh)\b'),
    RegExp(r'\b(dibuat\s+di)\b'),
    RegExp(r'\b(dibuat\s*:)\b'),
    // Dikemas
    RegExp(r'\b(dikemas\s+oleh)\b'),
    RegExp(r'\b(dikemas\s+di)\b'),
    RegExp(r'\b(dikemas\s*:)\b'),
    // Didistribusikan / Diimpor
    RegExp(r'\b(didistribusikan\s+oleh)\b'),
    RegExp(r'\b(didistribusikan\s*:)\b'),
    RegExp(r'\b(diimpor\s+oleh)\b'),
    RegExp(r'\b(diimpor\s*:)\b'),
    // Bahasa Inggris
    RegExp(r'\b(manufactured\s+(?:by|in|for))\b'),
    RegExp(r'\b(produced\s+(?:by|in|for))\b'),
    RegExp(r'\b(distributed\s+by)\b'),
    RegExp(r'\b(imported\s+by)\b'),
    RegExp(r'\b(packed\s+by)\b'),
    // Kata kunci produsen / pabrik / produksi
    RegExp(r'\b(produsen\s*:)\b'),
    RegExp(r'\b(produsen)\b'),
    RegExp(r'\b(pabrik\s*:)\b'),
    RegExp(r'\b(produksi\s+oleh)\b'),
    RegExp(r'\b(produksi\s+di)\b'),
    RegExp(r'\b(produksi\s*:)\b'),
    // Pola "oleh : <nama usaha/kota>"
    RegExp(r'\b(oleh\s*:\s*[a-z0-9])'),
  ];

  /// Frasa parsial / pendukung jika frasa utama belum lengkap.
  static final List<RegExp> _partialPatterns = [
    RegExp(r'\bpabrik\b'),
    RegExp(r'\bdistribusi\b'),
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

    final foundMatch = _firstMatch(text, _foundPatterns);
    if (foundMatch != null) {
      final phrase = (foundMatch.group(1) ?? foundMatch.group(0))!.trim();
      return _found(_formatEvidence(phrase));
    }

    final partialMatch = _firstMatch(text, _partialPatterns);
    if (partialMatch != null) {
      return ParameterResult(
        parameterName: parameterName,
        status: DetectionStatus.needsVerification,
        confidence: 0.60,
        detectedText: _formatEvidence(partialMatch.group(0)!.trim()),
      );
    }

    return const ParameterResult(
      parameterName: parameterName,
      status: DetectionStatus.notDetected,
      confidence: 0.0,
    );
  }

  /// Normalisasi teks dan perbaikan variasi OCR pada kata produsen.
  static String _prepare(String rawText) {
    var text = TextNormalizer.normalize(rawText);

    // 1. Perbaiki kata "diproduksi" dari kesalahan OCR
    text = text.replaceAll(
      RegExp(r'\b(?:d[il1|][\s\-_.]*)?produk(?:si|s[il1|]?|[s5][i1l|])\b'),
      'diproduksi',
    );
    text = text.replaceAll(
      RegExp(r'\b(?:d[il1|][\s\-_.]*)?prod[uv]k(?:si|s[il1|]?)\b'),
      'diproduksi',
    );
    text = text.replaceAll(
      RegExp(r'\b(?:d[il1|][\s\-_.]*)?procluk(?:si|s[il1|]?)\b'),
      'diproduksi',
    );
    text = text.replaceAll(
      RegExp(r'\b(?:d[il1|][\s\-_.]*)?produs(?:i|ir|l)\b'),
      'diproduksi',
    );
    text = text.replaceAll(
      RegExp(r'\bcl[il1|]produks[il1]?\b'),
      'diproduksi',
    );
    text = text.replaceAll(RegExp(r'\bdi\s+produksi\b'), 'diproduksi');
    text = text.replaceAll(RegExp(r'\bd\s+produksi\b'), 'diproduksi');

    // 2. Perbaiki kata "dibuat", "dikemas", "didistribusikan"
    text = text.replaceAll(RegExp(r'\bdi\s+buat\b'), 'dibuat');
    text = text.replaceAll(RegExp(r'\bd[il1|]buat\b'), 'dibuat');
    text = text.replaceAll(RegExp(r'\bdi\s+kemas\b'), 'dikemas');
    text = text.replaceAll(RegExp(r'\bd[il1|]kemas\b'), 'dikemas');
    text = text.replaceAll(
      RegExp(r'\b(?:d[il1|][\s\-_.]*)?distribusi(?:kan)?\b'),
      'didistribusikan',
    );

    // 3. Perbaiki kata "oleh" dari kesalahan OCR
    text = text.replaceAll(
      RegExp(r'\b(?:oleh|oieh|0leh|o1eh|olch|oleb|ole|olh|oie|0le|olsh|olehh)\b'),
      'oleh',
    );

    // 4. Perbaiki pemisah antara kata kerja dan "oleh / di / :"
    text = text.replaceAllMapped(
      RegExp(
        r'\b(diproduksi|dibuat|dikemas|didistribusikan|diimpor)\s*[.\-_/]+\s*(oleh|di|untuk)\b',
      ),
      (m) => '${m[1]} ${m[2]}',
    );
    text = text.replaceAllMapped(
      RegExp(
        r'\b(diproduksi|dibuat|dikemas|didistribusikan|diimpor|produsen|pabrik|produksi)\s*[.\-_/]+\s*:',
      ),
      (m) => '${m[1]}:',
    );

    // 5. Kata yang menempel: "diproduksioleh" -> "diproduksi oleh"
    text = text.replaceAll('diproduksioleh', 'diproduksi oleh');
    text = text.replaceAll('diproduksidi', 'diproduksi di');
    text = text.replaceAll('dibuatoleh', 'dibuat oleh');
    text = text.replaceAll('dibuatdi', 'dibuat di');
    text = text.replaceAll('dikemasoleh', 'dikemas oleh');
    text = text.replaceAll('didistribusikanoleh', 'didistribusikan oleh');

    return text;
  }

  /// Format teks evidence agar rapi.
  static String _formatEvidence(String phrase) {
    var evidence = phrase.replaceAll(RegExp(r'[:\s]+$'), '').trim();
    if (evidence == 'diproduksi o') evidence = 'diproduksi oleh';
    if (evidence == 'produksi o') evidence = 'produksi oleh';
    return evidence;
  }

  static ParameterResult _found(String snippet) {
    return ParameterResult(
      parameterName: parameterName,
      status: DetectionStatus.found,
      confidence: 0.95,
      detectedText: snippet,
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
