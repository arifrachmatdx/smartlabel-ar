/// Utilitas normalisasi teks hasil OCR sebelum evaluasi parameter.
///
/// Membersihkan noise OCR (huruf besar/kecil, spasi, karakter asing)
/// dan memisahkan angka dari satuan agar detector lebih konsisten.
class TextNormalizer {
  TextNormalizer._();

  /// Pola satuan yang didukung (urutan dari yang terpanjang).
  static final RegExp _unitPattern = RegExp(
    r'(\d+(?:[.,]\d+)?)(mg|gram|liter|kg|ml|gr|g|l)\b',
  );

  /// Menormalisasi [input] menjadi teks siap evaluasi.
  ///
  /// Langkah: huruf kecil → baris baru/tab ke spasi → filter karakter →
  /// rapatkan spasi → spasi di sekitar `:` → pisahkan angka & satuan.
  static String normalize(String input) {
    var text = input.toLowerCase();

    // Baris baru dan tab menjadi spasi.
    text = text.replaceAll(RegExp(r'[\n\r\t]+'), ' ');

    // Pertahankan huruf, angka, titik, koma, /, -, :, %, dan spasi.
    text = text.replaceAll(RegExp(r'[^a-z0-9.,/\-:%\s]'), '');

    // Hapus spasi berulang.
    text = text.replaceAll(RegExp(r'\s+'), ' ').trim();

    // Seragamkan spasi di sekitar titik dua → "label: nilai".
    text = text.replaceAll(RegExp(r'\s*:\s*'), ': ');

    // Beri spasi antara angka dan satuan jika menempel.
    text = text.replaceAllMapped(
      _unitPattern,
      (match) => '${match[1]} ${match[2]}',
    );

    return text.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
