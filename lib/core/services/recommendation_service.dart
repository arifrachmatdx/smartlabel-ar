import '../constants/app_data.dart';

/// Menyusun rekomendasi berdasarkan parameter yang tidak ada / perlu verifikasi.
class RecommendationService {
  RecommendationService._();

  static const Map<String, String> _missingAdvice = {
    'Halal':
        'Tambahkan tanda halal yang resmi pada kemasan, agar pembeli yakin produk ini halal.',
    'BPOM / Nomor Izin Edar':
        'Tambahkan nomor izin edar pada kemasan, agar produk jelas sudah terdaftar.',
    'Komposisi':
        'Tuliskan bahan-bahan yang dipakai, agar pembeli tahu isi produknya.',
    'Kedaluwarsa':
        'Tuliskan sampai kapan produk aman dikonsumsi.',
    'Produsen':
        'Tuliskan siapa yang membuat produk ini dan di mana dibuatnya.',
    'Berat Bersih / Netto':
        'Tuliskan berapa isi atau berat produk di dalam kemasan.',
    'Nilai Gizi':
        'Tuliskan kandungan gizi produk, agar pembeli tahu nilai nutrisinya.',
    'Alergen':
        'Beritahu jika produk mengandung bahan yang bisa menimbulkan alergi.',
  };

  static const Map<String, String> _verifyAdvice = {
    'Halal':
        'Tanda halal sudah terlihat, tetapi belum lengkap. Periksa lagi logo atau nomor halalnya.',
    'BPOM / Nomor Izin Edar':
        'Izin edar sudah terlihat sebagian. Pastikan nomornya tercetak lengkap dan mudah dibaca.',
    'Komposisi':
        'Daftar bahan sudah terlihat sebagian. Pastikan penulisannya lengkap dan jelas.',
    'Kedaluwarsa':
        'Tanggal kedaluwarsa sudah terlihat sebagian. Pastikan tanggalnya tercetak jelas.',
    'Produsen':
        'Nama pembuat sudah terlihat sebagian. Pastikan nama dan alamatnya lengkap.',
    'Berat Bersih / Netto':
        'Isi atau berat produk sudah terlihat sebagian. Pastikan angkanya tercetak jelas.',
    'Nilai Gizi':
        'Informasi gizi sudah terlihat sebagian. Pastikan datanya lengkap dan mudah dibaca.',
    'Alergen':
        'Peringatan alergi sudah terlihat sebagian. Pastikan informasinya jelas bagi pembeli.',
  };

  /// Rekomendasi untuk parameter berstatus tidak ada.
  static List<({String name, String advice})> forMissing(
    List<LabelParameter> parameters,
  ) {
    return parameters
        .where((p) => p.status == LabelStatus.belumTerdeteksi)
        .map(
          (p) => (
            name: p.name,
            advice: _missingAdvice[p.name] ??
                'Lengkapi informasi ${p.name} pada kemasan.',
          ),
        )
        .toList(growable: false);
  }

  /// Rekomendasi untuk parameter yang perlu dicek lagi.
  static List<({String name, String advice})> forNeedsVerification(
    List<LabelParameter> parameters,
  ) {
    return parameters
        .where((p) => p.status == LabelStatus.perluVerifikasi)
        .map(
          (p) => (
            name: p.name,
            advice: _verifyAdvice[p.name] ??
                'Informasi ${p.name} sudah terlihat, tetapi belum jelas. Periksa lagi pada kemasan.',
          ),
        )
        .toList(growable: false);
  }

  /// Parameter yang perlu dicek ulang di aplikasi (Halal / BPOM).
  static List<LabelParameter> forVerification(
    List<LabelParameter> parameters,
  ) {
    return parameters
        .where((p) => p.status == LabelStatus.perluVerifikasi)
        .toList(growable: false);
  }

  /// Cek lokal bukti Halal tanpa API eksternal.
  static LocalCheckResult checkHalal(String? evidence) {
    final text = (evidence ?? '').toLowerCase();
    final checks = <LocalCheckItem>[
      LocalCheckItem(
        label: 'Kata "halal" terbaca',
        passed: text.contains('halal'),
      ),
      LocalCheckItem(
        label: 'Logo / frasa Halal Indonesia',
        passed: text.contains('indonesia') || text.contains('logo'),
      ),
      LocalCheckItem(
        label: 'Lembaga (MUI / LPPOM / BPJPH)',
        passed: text.contains('mui') ||
            text.contains('lppom') ||
            text.contains('bpjph'),
      ),
      LocalCheckItem(
        label: 'Nomor registrasi / ID Halal',
        passed: RegExp(r'halal[\s\-:]*id|\d{8,}').hasMatch(text) ||
            text.contains('sertifikat') ||
            text.contains('reg'),
      ),
    ];
    return LocalCheckResult(
      title: 'Cek Halal',
      summary: checks.where((c) => c.passed).length >= 2
          ? 'Tanda halal sudah terlihat. Periksa lagi apakah logo atau nomornya lengkap.'
          : 'Tanda halal belum lengkap. Periksa lagi bagian halal pada kemasan.',
      items: checks,
    );
  }

  /// Cek lokal bukti BPOM / P-IRT tanpa API eksternal.
  static LocalCheckResult checkBpom(String? evidence) {
    final text = (evidence ?? '').toLowerCase();
    final checks = <LocalCheckItem>[
      LocalCheckItem(
        label: 'Kata kunci BPOM / izin edar / P-IRT',
        passed: text.contains('bpom') ||
            text.contains('pirt') ||
            text.contains('p-irt') ||
            text.contains('izin edar'),
      ),
      LocalCheckItem(
        label: 'Kode MD atau ML',
        passed: RegExp(r'\bmd\b|\bml\b').hasMatch(text),
      ),
      LocalCheckItem(
        label: 'Nomor registrasi ≥ 10 digit',
        passed: RegExp(r'\d{10,}').hasMatch(text),
      ),
    ];
    return LocalCheckResult(
      title: 'Cek BPOM / Izin Edar',
      summary: checks.where((c) => c.passed).length >= 2
          ? 'Nomor izin edar sudah terlihat. Pastikan angkanya tercetak lengkap.'
          : 'Nomor izin edar belum lengkap. Pastikan nomornya tercetak jelas pada kemasan.',
      items: checks,
    );
  }

  static LocalCheckResult? checkFor(LabelParameter parameter) {
    if (parameter.name == 'Halal') {
      return checkHalal(parameter.detectedText ?? parameter.description);
    }
    if (parameter.name == 'BPOM / Nomor Izin Edar') {
      return checkBpom(parameter.detectedText ?? parameter.description);
    }
    return LocalCheckResult(
      title: 'Cek ${parameter.name}',
      summary:
          'Informasi ${parameter.name} sudah terlihat, tetapi belum jelas. Periksa lagi pada kemasan.',
      items: [
        LocalCheckItem(
          label: 'Ada bukti teks',
          passed: (parameter.detectedText ?? '').isNotEmpty,
        ),
      ],
    );
  }
}

class LocalCheckItem {
  const LocalCheckItem({required this.label, required this.passed});

  final String label;
  final bool passed;
}

class LocalCheckResult {
  const LocalCheckResult({
    required this.title,
    required this.summary,
    required this.items,
  });

  final String title;
  final String summary;
  final List<LocalCheckItem> items;
}
