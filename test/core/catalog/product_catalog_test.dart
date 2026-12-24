import 'package:flutter_test/flutter_test.dart';
import 'package:smartlabelar/core/catalog/product_catalog.dart';

void main() {
  group('ProductCatalog.match', () {
    test('mencocokkan Cheese Stick dari OCR berisik', () {
      const text = 'Keja San Katssa. Cheese Stick\nASANDI COOKIES';
      expect(ProductCatalog.match(text)?.id, 'cheese_stick');
      expect(ProductCatalog.match(text)?.producer, 'Asandi Cookies');
    });

    test('alias terpanjang: Telur Gabus Keju bukan Cheese Stick', () {
      expect(
        ProductCatalog.match('Telur Gabus Keju Raffasa')?.id,
        'telur_gabus_keju',
      );
    });

    test('citrik dan tarpis sebagai alias pendek yang unik', () {
      expect(ProductCatalog.match('CITRIK Keripik')?.id, 'keripik_tempe_sagu');
      expect(ProductCatalog.match('Tarpis D Nafta')?.id, 'tarigu_ipis');
    });

    test('bumbu rujak ambu lebih spesifik dari rujak ambu', () {
      expect(
        ProductCatalog.match('Bumbu Rujak Ambu')?.name,
        'Bumbu Rujak Ambu',
      );
    });

    test('teks tanpa produk katalog → null', () {
      expect(ProductCatalog.match('Keripik Pisang Manis UMKM Maju'), isNull);
      expect(ProductCatalog.match(''), isNull);
      expect(ProductCatalog.match(null), isNull);
    });

    test('kacang bawang tidak tertukar dengan bawang goreng', () {
      expect(ProductCatalog.match('Kacang Bawang KAIDA')?.id, 'kacang_bawang');
      expect(
        ProductCatalog.match('Bawang Goreng Kalapa')?.id,
        'bawang_goreng',
      );
    });

    test('byId dan path model', () {
      final product = ProductCatalog.byId('sumpia_udang');
      expect(product?.producer, "D'Nafta");
      expect(product?.modelAssetPath, 'assets/models/sumpia_udang.glb');
    });

    test('fromJson memakai katalog jika id dikenal', () {
      final restored = ProductCatalog.fromJson({
        'id': 'bolen_unyil',
        'name': 'nama lama',
        'producer': 'produsen lama',
      });
      expect(restored?.name, 'Bolen Unyil');
      expect(restored?.producer, 'HEGAR');
    });

    test('gabus keju dan raffasa cocok ke Telur Gabus Keju', () {
      expect(ProductCatalog.match('GABUS KEJU Raffasa')?.id, 'telur_gabus_keju');
    });

    test('allMatches menemukan dua produk dalam satu frame', () {
      const text = 'TELUR GABUS KEJU Raffasa\nCHEESE STICK Asandi';
      final ids = ProductCatalog.allMatches(text).map((p) => p.id).toSet();
      expect(ids, containsAll(['telur_gabus_keju', 'cheese_stick']));
      expect(
        ProductCatalog.match(text)?.id,
        'telur_gabus_keju',
      );
      expect(
        ProductCatalog.hasForeignProduct(
          text,
          ProductCatalog.byId('telur_gabus_keju')!,
        ),
        isTrue,
      );
    });
  });
}
