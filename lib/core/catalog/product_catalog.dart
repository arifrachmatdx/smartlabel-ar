/// Produk kemasan yang punya model 3D dan produsen tetap.
class CatalogProduct {
  const CatalogProduct({
    required this.id,
    required this.name,
    required this.producer,
    required this.aliases,
  });

  /// Slug aset, dipakai sebagai id kunci dan nama file GLB.
  final String id;

  /// Nama kanonik untuk tampilan.
  final String name;

  /// Nama produsen dari katalog UMKM.
  final String producer;

  /// Frasa OCR (sudah dinormalisasi saat match) untuk identifikasi.
  final List<String> aliases;

  String get modelAssetPath => 'assets/models/$id.glb';

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'producer': producer,
      };

  @override
  bool operator ==(Object other) =>
      other is CatalogProduct && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Katalog 14 kemasan UMKM + pencocokan alias terpanjang pada teks OCR.
abstract final class ProductCatalog {
  static const List<CatalogProduct> products = [
    CatalogProduct(
      id: 'cheese_stick',
      name: 'Cheese Stick',
      producer: 'Asandi Cookies',
      aliases: [
        'cheese stick',
        'cheese stik',
        'cheesestick',
        'cheesestik',
        'keju stick',
        'keju stik',
      ],
    ),
    CatalogProduct(
      id: 'pie_fruit_crispy',
      name: 'Pie Fruit Crispy',
      producer: 'Asandi Cookies',
      aliases: [
        'pie fruit crispy',
        'pie fruit',
      ],
    ),
    CatalogProduct(
      id: 'keripik_tempe_sagu',
      name: 'Keripik Tempe Sagu',
      producer: 'Berkah Palem Mandiri',
      aliases: [
        'keripik tempe sagu',
        'kripik tempe sagu',
        'keripik tempe',
        'citrik',
      ],
    ),
    CatalogProduct(
      id: 'telur_gabus_keju',
      name: 'Telur Gabus Keju',
      producer: 'Raffasa',
      aliases: [
        'telur gabus keju',
        'telur gabus',
        'telurgabus',
        'gabus keju',
        'raffasa',
      ],
    ),
    CatalogProduct(
      id: 'sale_pisang',
      name: 'Sale Pisang',
      producer: 'Kalapa Indung storeid',
      aliases: [
        'sale pisang',
      ],
    ),
    CatalogProduct(
      id: 'keripik_pare',
      name: 'Keripik Pare',
      producer: "D'Nafta",
      aliases: [
        'keripik pare',
        'kripik pare',
      ],
    ),
    CatalogProduct(
      id: 'keremes_ubi',
      name: 'Keremes Ubi',
      producer: 'Miss Keremes',
      aliases: [
        'keremes ubi',
        'kreezbi',
        'krezzbi',
      ],
    ),
    CatalogProduct(
      id: 'tarigu_ipis',
      name: 'Tarigu Ipis',
      producer: "D'Nafta",
      aliases: [
        'tarigu ipis',
        'tarpis',
      ],
    ),
    CatalogProduct(
      id: 'coklat_kacang',
      name: 'Coklat Kacang',
      producer: 'Christell',
      aliases: [
        'coklat kacang',
        'cokelat kacang',
        'chocolate kacang',
      ],
    ),
    CatalogProduct(
      id: 'bolen_unyil',
      name: 'Bolen Unyil',
      producer: 'HEGAR',
      aliases: [
        'bolen unyil',
      ],
    ),
    CatalogProduct(
      id: 'kacang_bawang',
      name: 'Kacang Bawang',
      producer: 'KAIDA',
      aliases: [
        'kacang bawang',
      ],
    ),
    CatalogProduct(
      id: 'rujak_ambu',
      name: 'Bumbu Rujak Ambu',
      producer: 'Rujak Ambu',
      aliases: [
        'bumbu rujak ambu',
        'rujak ambu',
      ],
    ),
    CatalogProduct(
      id: 'bawang_goreng',
      name: 'Bawang Goreng',
      producer: 'Kalapa Indung storeid',
      aliases: [
        'bawang goreng',
      ],
    ),
    CatalogProduct(
      id: 'sumpia_udang',
      name: 'Sumpia Udang',
      producer: "D'Nafta",
      aliases: [
        'sumpia udang',
      ],
    ),
  ];

  static final Map<String, CatalogProduct> _byId = {
    for (final product in products) product.id: product,
  };

  static CatalogProduct? byId(String id) => _byId[id];

  /// Huruf kecil, tanpa tanda baca, spasi dirapikan.
  static String normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Semua produk katalog yang aliasnya muncul di [rawText].
  static List<CatalogProduct> allMatches(String? rawText) {
    final normalized = normalize(rawText ?? '');
    if (normalized.isEmpty) return const [];

    final found = <CatalogProduct>[];
    for (final product in products) {
      for (final alias in product.aliases) {
        final needle = normalize(alias);
        if (needle.isEmpty) continue;
        if (normalized.contains(needle)) {
          found.add(product);
          break;
        }
      }
    }
    return found;
  }

  /// True jika teks memuat produk katalog selain [locked].
  static bool hasForeignProduct(String? rawText, CatalogProduct locked) {
    return allMatches(rawText).any((product) => product.id != locked.id);
  }

  /// Produk dengan alias terpanjang yang muncul di [rawText], atau null.
  static CatalogProduct? match(String? rawText) {
    final normalized = normalize(rawText ?? '');
    if (normalized.isEmpty) return null;

    CatalogProduct? best;
    var bestLength = 0;

    for (final product in products) {
      for (final alias in product.aliases) {
        final needle = normalize(alias);
        if (needle.isEmpty) continue;
        if (needle.length <= bestLength) continue;
        if (normalized.contains(needle)) {
          best = product;
          bestLength = needle.length;
        }
      }
    }

    return best;
  }

  static CatalogProduct? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    final id = json['id'] as String?;
    if (id != null) {
      final known = byId(id);
      if (known != null) return known;
    }
    final name = json['name'] as String?;
    if (name == null || name.isEmpty) return null;
    return CatalogProduct(
      id: id ?? '',
      name: name,
      producer: json['producer'] as String? ?? '',
      aliases: const [],
    );
  }
}
