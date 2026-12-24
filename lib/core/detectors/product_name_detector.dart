import '../utils/text_normalizer.dart';

/// Mendeteksi nama produk / nama kemasan dari teks OCR.
///
/// Tidak masuk hitungan 8 parameter kelengkapan label.
class ProductNameDetector {
  ProductNameDetector._();

  static final RegExp _namedField = RegExp(
    r'(?:nama\s+produk|nama\s+kemasan|merk|merek|brand)\s*:?\s*(.+)$',
    caseSensitive: false,
  );

  static final RegExp _skipLine = RegExp(
    r'halal|bpom|p-?irt|sni|komposisi|ingredients|kedaluwarsa|kadaluarsa|'
    r'diproduksi|dibuat\s+oleh|netto|berat\s+bersih|nilai\s+gizi|alergen|'
    r'baik\s+digunakan|expired?|\bexp\b|energi|protein|lemak|karbohidrat|'
    r'bina-?umk|logo|sertifikat|nomor\s+izin',
    caseSensitive: false,
  );

  static final RegExp _foodCue = RegExp(
    r'stick|stik|keripik|kripik|snack|wafer|biskuit|cookies|kue|roti|'
    r'sambal|kopi|teh|susu|madu|keju|cheese|coklat|cokelat|chocolate|'
    r'kerupuk|sumpia|bolen|tarigu|tarpis|citrik|keremes|kreezbi|krezzbi|'
    r'sale\s+pisang|rujak|tempe|kacang|bawang|gabus|pie\s+fruit',
    caseSensitive: false,
  );

  /// Mengembalikan nama produk terbaik, atau null jika tidak yakin.
  static String? detect(String rawText) {
    final lines = rawText
        .split(RegExp(r'[\n\r]+'))
        .map((line) => line.trim())
        .where((line) => line.length >= 3 && line.length <= 48)
        .toList();

    for (final line in lines) {
      final named = _namedField.firstMatch(line);
      if (named != null) {
        final value = named.group(1)?.trim();
        if (value != null && value.length >= 3) {
          return _titleCase(value);
        }
      }
    }

    String? withFoodCue;
    String? fallback;
    for (final line in lines) {
      if (_skipLine.hasMatch(line)) continue;
      if (RegExp(r'\d{6,}').hasMatch(line)) continue;
      if (RegExp(r'\d{5}').hasMatch(line) && line.toLowerCase().contains('bandung')) {
        continue;
      }
      final words = line.split(RegExp(r'\s+'));
      if (words.isEmpty || words.length > 6) continue;

      final candidate = _titleCase(line);
      if (_foodCue.hasMatch(line)) {
        if (withFoodCue == null || line.length > withFoodCue.length) {
          withFoodCue = candidate;
        }
      } else if (fallback == null || line.length > fallback.length) {
        fallback = candidate;
      }
    }

    return withFoodCue ?? fallback;
  }

  static String _titleCase(String input) {
    final cleaned = TextNormalizer.normalize(input);
    if (cleaned.isEmpty) return input.trim();
    return cleaned.split(' ').map((word) {
      if (word.isEmpty) return word;
      return '${word[0].toUpperCase()}${word.substring(1)}';
    }).join(' ');
  }
}
