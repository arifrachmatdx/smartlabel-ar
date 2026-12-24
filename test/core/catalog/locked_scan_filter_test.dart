import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/catalog/locked_scan_filter.dart';
import 'package:smartlabelar/core/catalog/product_catalog.dart';
import 'package:smartlabelar/core/models/ocr_text_block.dart';

void main() {
  final telur = ProductCatalog.byId('telur_gabus_keju')!;

  OcrTextBlock block(String text, double x, double y) {
    return OcrTextBlock(
      text: text,
      rect: Rect.fromLTWH(x, y, 80, 20),
    );
  }

  group('LockedScanFilter', () {
    test('membuang frame yang hanya berisi kemasan lain', () {
      final text = LockedScanFilter.textForLockedSession(
        blocks: [
          block('CHEESE STICK', 10, 10),
          block('ASANDI COOKIES', 10, 40),
          block('Halal', 10, 70),
        ],
        locked: telur,
      );
      expect(text, isNull);
    });

    test('menyimpan sisi belakang tanpa nama produk asing', () {
      final text = LockedScanFilter.textForLockedSession(
        blocks: [
          block('Komposisi: tepung, keju', 10, 200),
          block('Netto 100 gr', 10, 240),
        ],
        locked: telur,
      );
      expect(text, contains('Netto 100 gr'));
    });

    test('close-up GABUS KEJU + Halal tidak dibuang meski Cheese Stick di dinding', () {
      final text = LockedScanFilter.textForLockedSession(
        blocks: [
          block('CHEESE STICK', 20, 10),
          block('GABUS KEJU', 80, 220),
          block('HALAL INDONESIA', 90, 260),
          block('Diproduksi oleh: Raffasa', 90, 300),
        ],
        locked: telur,
      );
      expect(text, isNotNull);
      expect(text, contains('HALAL INDONESIA'));
      expect(text, isNot(contains('CHEESE STICK')));
    });

    test('logo Halal di atas kemasan tetap dipakai meski lebih dekat ke Cheese Stick', () {
      final text = LockedScanFilter.textForLockedSession(
        blocks: [
          block('CHEESE STICK', 20, 8),
          block('HALAL INDONESIA', 30, 40),
          block('GABUS KEJU', 40, 280),
          block('Diproduksi oleh: Raffasa', 40, 320),
        ],
        locked: telur,
      );
      expect(text, contains('HALAL INDONESIA'));
      expect(text, isNot(contains('CHEESE STICK')));
    });

    test('pada frame campur membuang nama produk lain, bukan logo Halal', () {
      final kept = LockedScanFilter.keepBlocks(
        [
          block('CHEESE STICK', 20, 20),
          block('Halal Cheese', 20, 50),
          block('TELUR GABUS KEJU', 400, 300),
          block('Netto 100 gr', 400, 340),
        ],
        telur,
      );
      final texts = kept.map((b) => b.text).toList();
      expect(texts, contains('TELUR GABUS KEJU'));
      expect(texts, contains('Netto 100 gr'));
      expect(texts, contains('Halal Cheese'));
      expect(texts, isNot(contains('CHEESE STICK')));
    });
  });
}
