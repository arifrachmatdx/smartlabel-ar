import '../catalog/product_catalog.dart';
import '../models/ocr_text_block.dart';

/// Memisahkan teks kemasan terkunci dari kemasan lain dalam frame yang sama.
abstract final class LockedScanFilter {
  /// Teks yang boleh di-merge ke sesi terkunci.
  ///
  /// `null` berarti seluruh frame harus dibuang (hanya kemasan lain).
  static String? textForLockedSession({
    required List<OcrTextBlock> blocks,
    required CatalogProduct locked,
    String? fullText,
  }) {
    final usable = blocks
        .where((block) => block.text.trim().isNotEmpty)
        .toList(growable: false);
    if (usable.isEmpty) {
      final fallback = fullText?.trim() ?? '';
      if (fallback.isEmpty) return null;
      if (ProductCatalog.hasForeignProduct(fallback, locked)) return null;
      return fallback;
    }

    final kept = keepBlocks(usable, locked);
    if (kept.isEmpty) return null;
    return kept.map((block) => block.text.trim()).join('\n');
  }

  /// Blok yang lebih dekat ke nama produk terkunci daripada ke produk asing.
  static List<OcrTextBlock> keepBlocks(
    List<OcrTextBlock> blocks,
    CatalogProduct locked,
  ) {
    final lockedBoxes = <OcrTextBlock>[];
    final foreignBoxes = <OcrTextBlock>[];

    for (final block in blocks) {
      final matches = ProductCatalog.allMatches(block.text);
      final hasLocked = matches.any((product) => product.id == locked.id);
      final hasForeign = matches.any((product) => product.id != locked.id);
      if (hasForeign) {
        foreignBoxes.add(block);
      } else if (hasLocked) {
        lockedBoxes.add(block);
      }
    }

    if (foreignBoxes.isEmpty) return blocks;
    if (lockedBoxes.isEmpty) {
      final primary = ProductCatalog.match(
        blocks.map((block) => block.text).join('\n'),
      );
      if (primary != null && primary.id != locked.id) {
        return const [];
      }
      return blocks
          .where((block) => !foreignBoxes.contains(block))
          .toList(growable: false);
    }

    // Nama kemasan terkunci ada di frame: jangan pakai jarak ke dinding
    // (logo Halal di atas kemasan sering lebih dekat ke gambar wall).
    // Buang hanya blok yang jelas nama produk lain.
    return blocks.where((block) {
      if (_looksLikeHalal(block.text)) return true;
      final matches = ProductCatalog.allMatches(block.text);
      return !matches.any((product) => product.id != locked.id);
    }).toList(growable: false);
  }

  static bool _looksLikeHalal(String text) {
    final normalized = ProductCatalog.normalize(text);
    return normalized.contains('halal') ||
        normalized.contains('bpjph') ||
        normalized.contains('lpomm');
  }
}
