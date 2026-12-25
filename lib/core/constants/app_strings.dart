import 'package:flutter/painting.dart';

/// Konstanta teks & aset aplikasi.
abstract final class AppStrings {
  static const String appName = 'SmartLabel';
  static const String appTagline =
      'Evaluasi kelengkapan label kemasan UMKM secara cepat dan mudah.';
  static const String appPurpose =
      'Aplikasi ini membantu pelaku UMKM dan pendamping usaha menilai '
      'kelengkapan informasi pada label kemasan produk, agar sesuai dengan '
      'standar informasi konsumen yang diharapkan.';

  static const String mulaiScan = 'Mulai Scan';
  static const String panduan = 'Panduan';
  static const String tentang = 'Tentang';
  static const String hasil = 'Hasil';
  static const String riwayatScan = 'Riwayat Scan';
  static const String simpanHasil = 'Simpan';
  static const String scan = 'Scan';
  static const String lihatRekomendasi = 'Lihat Rekomendasi';
  static const String simulasiScan = 'Simulasi Scan';
  static const String scannerInactive = 'Scanner belum diaktifkan';
  static const String kelengkapanLabel = 'Kelengkapan Label';
  static const String deteksiKemasan = 'Deteksi Kemasan';
  static const String bukaPengaturan = 'Buka Pengaturan';
  static const String cobaLagiKamera = 'Coba Lagi';
  static const String namaProduk = 'Nama Produk';
  static const String produsen = 'Produsen';
  static const String geserUntukMemutar = 'Geser untuk memutar';
  static const String hasilDisimpan = 'Hasil scan disimpan di Riwayat.';
  static const String disclaimerOcr =
      'Hasil pemindaian bersifat bantuan. Ini bukan sertifikasi resmi Halal atau izin edar.';
  static const String kebijakanPrivasi = 'Kebijakan privasi';
  static const String kebijakanPrivasiIsi =
      'Kamera dipakai hanya untuk membaca teks label di perangkat Anda. '
      'Foto tidak diunggah ke server. Riwayat scan tersimpan di HP. '
      'Tombol Cek Halal / Cek P-IRT membuka situs resmi di browser.';
}

/// Path aset gambar — ganti file di folder assets tanpa mengubah layout.
abstract final class AppAssets {
  static const String logoIwu = 'assets/images/logos/logo_iwu.png';
  static const String logoUnikom = 'assets/images/logos/logo_unikom.png';
  static const String logoDp3akb = 'assets/images/logos/logo_dp3akb.png';
}

/// Spacing & radius konsisten di seluruh aplikasi.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;

  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: md,
    vertical: md,
  );
}
