import 'package:flutter/widgets.dart';

import '../constants/app_data.dart';
import 'scan_notice.dart';

/// Teks antarmuka dalam bahasa Indonesia dan Inggris.
class AppText {
  const AppText(this.locale);

  final Locale locale;

  static const supportedLocales = <Locale>[
    Locale('id'),
    Locale('en'),
  ];

  static const LocalizationsDelegate<AppText> delegate = _AppTextDelegate();

  static AppText of(BuildContext context) {
    return Localizations.of<AppText>(context, AppText)!;
  }

  bool get en => locale.languageCode == 'en';

  String _s(String id, String english) => en ? english : id;

  String get appName => 'SmartLabel';

  String get appTagline => _s(
        'Evaluasi kelengkapan label kemasan UMKM secara cepat dan mudah.',
        'Check whether an MSME product label is complete, quickly and easily.',
      );

  String get appPurpose => _s(
        'Aplikasi ini membantu pelaku UMKM dan pendamping usaha menilai '
            'kelengkapan informasi pada label kemasan produk, agar sesuai dengan '
            'standar informasi konsumen yang diharapkan.',
        'This app helps small businesses and their advisors check whether a '
            'product label includes the information buyers expect.',
      );

  String get appSubtitle =>
      _s('Evaluasi Label Kemasan UMKM', 'MSME Packaging Label Check');

  String get mulaiScan => _s('Mulai Scan', 'Start Scan');
  String get panduan => _s('Panduan', 'Guide');
  String get tentang => _s('Tentang', 'About');
  String get hasil => _s('Hasil', 'Results');
  String get riwayatScan => _s('Riwayat Scan', 'Scan History');
  String get simpanHasil => _s('Simpan', 'Save');
  String get tersimpan => _s('Tersimpan', 'Saved');
  String get scan => _s('Scan', 'Scan');
  String get beranda => _s('Beranda', 'Home');
  String get riwayat => _s('Riwayat', 'History');
  String get lihatRekomendasi => _s('Lihat Rekomendasi', 'See Suggestions');
  String get scannerInactive =>
      _s('Scanner belum diaktifkan', 'Scanner is not on yet');
  String get kelengkapanLabel => _s('Kelengkapan Label', 'Label Completeness');
  String get deteksiKemasan => _s('Deteksi Kemasan', 'Check Packaging');
  String get bukaPengaturan => _s('Buka Pengaturan', 'Open Settings');
  String get cobaLagiKamera => _s('Coba Lagi', 'Try Again');
  String get namaProduk => _s('Nama Produk', 'Product Name');
  String get produsen => _s('Produsen', 'Producer');
  String get geserUntukMemutar => _s('Geser untuk memutar', 'Drag to rotate');
  String get hasilDisimpan => _s(
        'Hasil scan disimpan di Riwayat.',
        'The scan result is saved in History.',
      );
  String get disclaimerOcr => _s(
        'Hasil pemindaian bersifat bantuan. Ini bukan sertifikasi resmi Halal atau izin edar.',
        'Scan results are only a guide. This is not an official halal certificate or distribution permit.',
      );
  String get kebijakanPrivasi => _s('Kebijakan privasi', 'Privacy');
  String get kebijakanPrivasiIsi => _s(
        'Kamera dipakai hanya untuk membaca teks label di perangkat Anda. '
            'Foto tidak diunggah ke server. Riwayat scan tersimpan di HP. '
            'Tombol Cek Halal / Cek P-IRT membuka situs resmi di browser.',
        'The camera is only used to read the label on your phone. '
            'Photos are not uploaded. Scan history stays on this phone. '
            'Check Halal / Check P-IRT opens the official site in the browser.',
      );
  String get loadingApp => _s('Memuat aplikasi...', 'Loading...');
  String get close => _s('Tutup', 'Close');

  String get featureCheckTitle =>
      _s('Cek kelengkapan label', 'Check the label');
  String get featureCheckSubtitle => _s(
        'Delapan parameter informasi kemasan',
        'Eight pieces of packaging information',
      );
  String get featureAdviceTitle =>
      _s('Rekomendasi perbaikan', 'Suggestions to improve');
  String get featureAdviceSubtitle => _s(
        'Panduan singkat untuk label yang lebih baik',
        'Short tips for a clearer label',
      );

  String get guideIntro => _s(
        'Ikuti langkah berikut agar evaluasi label berjalan lancar.',
        'Follow these steps so the label check goes smoothly.',
      );

  List<({String title, String description})> get guideSteps => [
        (
          title: _s('Buka halaman utama', 'Open the home page'),
          description: _s(
            'Pastikan Anda berada di beranda aplikasi. Baca deskripsi singkat '
                'agar memahami tujuan evaluasi label.',
            'Stay on the home page. Read the short description so you know '
                'what the label check is for.',
          ),
        ),
        (
          title: _s('Mulai pemindaian', 'Start scanning'),
          description: _s(
            'Ketuk tombol Mulai Scan. Arahkan kamera ke label, lalu tekan '
                'Deteksi Kemasan untuk melihat hasil evaluasi.',
            'Tap Start Scan. Point the camera at the label, then tap '
                'Check Packaging to see the result.',
          ),
        ),
        (
          title: _s('Arahkan ke label kemasan', 'Point at the packaging label'),
          description: _s(
            'Posisikan label produk agar seluruh informasi terlihat jelas, '
                'dengan pencahayaan yang cukup dan tanpa bayangan.',
            'Hold the label so all the text is clear, with enough light '
                'and no shadow.',
          ),
        ),
        (
          title: _s('Tinjau hasil evaluasi', 'Review the result'),
          description: _s(
            'Periksa delapan parameter label beserta statusnya: Ditemukan, '
                'Tidak Ada, atau Perlu Verifikasi.',
            'Check the eight label items and their status: Found, '
                'Missing, or Needs a Check.',
          ),
        ),
        (
          title: _s('Ikuti rekomendasi', 'Follow the suggestions'),
          description: _s(
            'Gunakan saran perbaikan untuk melengkapi informasi yang masih '
                'kurang pada label kemasan UMKM Anda.',
            'Use the suggestions to fill in anything still missing '
                'on your product label.',
          ),
        ),
      ];

  String get purposeTitle => _s('Tujuan Aplikasi', 'What this app is for');
  String get researchTitle => _s('Fokus Penelitian', 'Research focus');
  String get umkmTitle => _s('Pelaku UMKM', 'Small businesses');
  String get umkmSubtitle => _s(
        'Membantu memeriksa kelengkapan label produk',
        'Helps them check whether a product label is complete',
      );
  String get consumerTitle => _s('Informasi konsumen', 'Buyer information');
  String get consumerSubtitle => _s(
        'Mendorong label yang lebih jelas dan akurat',
        'Encourages labels that are clearer and more accurate',
      );
  String get academicTitle => _s('Penelitian akademik', 'Academic research');
  String get academicSubtitle => _s(
        'Dikembangkan sebagai bagian dari skripsi',
        'Developed as part of a thesis',
      );
  String get versionLabel => _s('Versi 1.0.0', 'Version 1.0.0');

  String get historyIntro => _s(
        'Daftar hasil scan yang pernah Anda simpan.',
        'Results you have saved.',
      );
  String get historyEmptyTitle => _s('Belum ada riwayat', 'No history yet');
  String get historyEmptyBody => _s(
        'Setelah scan, buka halaman Hasil lalu tekan Simpan. '
            'Hasilnya akan muncul di sini.',
        'After a scan, open Results and tap Save. '
            'It will show up here.',
      );

  String historyMeta({
    required int level,
    required int found,
    required int total,
    required String when,
  }) =>
      _s(
        'Level $level · $found/$total info · $when',
        'Level $level · $found/$total items · $when',
      );

  String get resultEmpty => _s(
        'Belum ada hasil. Pindai label dari menu Scan, lalu tekan Deteksi Kemasan.',
        'No result yet. Scan a label, then tap Check Packaging.',
      );
  String get resultSummary => _s(
        'Ringkasan evaluasi parameter label kemasan.',
        'A summary of the packaging label check.',
      );
  String get resultEmptyCard => _s(
        'Pindai label dari menu Scan, lalu tekan Deteksi Kemasan.',
        'Scan a label, then tap Check Packaging.',
      );
  String get parameterLabel => _s('Parameter Label', 'Label Items');
  String get rekomendasi => _s('Rekomendasi', 'Suggestions');
  String get rekomendasiLengkap => _s(
        'Informasi pada kemasan sudah lengkap.',
        'The packaging information is complete.',
      );
  String get yangBelumAda => _s('Yang belum ada', 'Still missing');
  String get perluDicek => _s('Perlu dicek lagi', 'Needs another look');
  String get mengerti => _s('Mengerti', 'Got it');

  String get statusFound => _s('Ditemukan', 'Found');
  String get statusMissing => _s('Tidak Ada', 'Missing');
  String get statusVerify => _s('Perlu Verifikasi', 'Needs a Check');

  String statusLabel(LabelStatus status) => switch (status) {
        LabelStatus.ditemukan => statusFound,
        LabelStatus.belumTerdeteksi => statusMissing,
        LabelStatus.perluVerifikasi => statusVerify,
      };

  String parameterName(String name) => switch (name) {
        'Halal' => 'Halal',
        'BPOM / Nomor Izin Edar' =>
          _s('BPOM / Nomor Izin Edar', 'BPOM / Distribution Permit'),
        'Komposisi' => _s('Komposisi', 'Ingredients'),
        'Kedaluwarsa' => _s('Kedaluwarsa', 'Expiry Date'),
        'Produsen' => _s('Produsen', 'Producer'),
        'Berat Bersih / Netto' => _s('Berat Bersih / Netto', 'Net Weight'),
        'Nilai Gizi' => _s('Nilai Gizi', 'Nutrition'),
        'Alergen' => _s('Alergen', 'Allergen'),
        _ => name,
      };

  String checkButton(String parameterName) {
    if (parameterName == 'Halal') return _s('Cek Halal', 'Check Halal');
    if (parameterName == 'BPOM / Nomor Izin Edar') {
      return _s('Cek P-IRT', 'Check P-IRT');
    }
    return _s('Cek resmi', 'Official check');
  }

  String cannotOpen(String label) => _s(
        'Tidak dapat membuka $label.',
        'Could not open $label.',
      );

  String missingAdvice(String name) => switch (name) {
        'Halal' => _s(
            'Tambahkan tanda halal yang resmi pada kemasan, agar pembeli yakin produk ini halal.',
            'Add an official halal mark so buyers can trust the product.',
          ),
        'BPOM / Nomor Izin Edar' => _s(
            'Tambahkan nomor izin edar pada kemasan, agar produk jelas sudah terdaftar.',
            'Add the distribution permit number so the product is clearly registered.',
          ),
        'Komposisi' => _s(
            'Tuliskan bahan-bahan yang dipakai, agar pembeli tahu isi produknya.',
            'List the ingredients so buyers know what is inside.',
          ),
        'Kedaluwarsa' => _s(
            'Tuliskan sampai kapan produk aman dikonsumsi.',
            'Write the date until which the product is safe to use.',
          ),
        'Produsen' => _s(
            'Tuliskan siapa yang membuat produk ini dan di mana dibuatnya.',
            'Write who made the product and where it was made.',
          ),
        'Berat Bersih / Netto' => _s(
            'Tuliskan berapa isi atau berat produk di dalam kemasan.',
            'Write how much product is inside the package.',
          ),
        'Nilai Gizi' => _s(
            'Tuliskan kandungan gizi produk, agar pembeli tahu nilai nutrisinya.',
            'Write the nutrition information so buyers know what they get.',
          ),
        'Alergen' => _s(
            'Beritahu jika produk mengandung bahan yang bisa menimbulkan alergi.',
            'Say if the product contains anything that can cause an allergy.',
          ),
        _ => _s(
            'Lengkapi informasi $name pada kemasan.',
            'Add the $name information on the package.',
          ),
      };

  String verifyAdvice(String name) => switch (name) {
        'Halal' => _s(
            'Tanda halal sudah terlihat, tetapi belum lengkap. Periksa lagi logo atau nomor halalnya.',
            'A halal mark is visible, but it is not complete. Check the logo or number again.',
          ),
        'BPOM / Nomor Izin Edar' => _s(
            'Izin edar sudah terlihat sebagian. Pastikan nomornya tercetak lengkap dan mudah dibaca.',
            'Part of the permit number is visible. Make sure the full number is easy to read.',
          ),
        'Komposisi' => _s(
            'Daftar bahan sudah terlihat sebagian. Pastikan penulisannya lengkap dan jelas.',
            'Part of the ingredient list is visible. Make sure it is complete and clear.',
          ),
        'Kedaluwarsa' => _s(
            'Tanggal kedaluwarsa sudah terlihat sebagian. Pastikan tanggalnya tercetak jelas.',
            'Part of the expiry date is visible. Make sure the date is printed clearly.',
          ),
        'Produsen' => _s(
            'Nama pembuat sudah terlihat sebagian. Pastikan nama dan alamatnya lengkap.',
            'Part of the producer name is visible. Make sure the name and address are complete.',
          ),
        'Berat Bersih / Netto' => _s(
            'Isi atau berat produk sudah terlihat sebagian. Pastikan angkanya tercetak jelas.',
            'Part of the net weight is visible. Make sure the number is printed clearly.',
          ),
        'Nilai Gizi' => _s(
            'Informasi gizi sudah terlihat sebagian. Pastikan datanya lengkap dan mudah dibaca.',
            'Part of the nutrition information is visible. Make sure it is complete and easy to read.',
          ),
        'Alergen' => _s(
            'Peringatan alergi sudah terlihat sebagian. Pastikan informasinya jelas bagi pembeli.',
            'Part of the allergy warning is visible. Make sure buyers can read it clearly.',
          ),
        _ => _s(
            'Informasi $name sudah terlihat, tetapi belum jelas. Periksa lagi pada kemasan.',
            '$name is partly visible, but not clear yet. Check it again on the package.',
          ),
      };

  ({String title, String message}) packagingCopy(int level) => switch (level) {
        5 => (
            title: _s('Sangat Lengkap', 'Very Complete'),
            message: _s(
              'Informasi label sudah lengkap. Kemasan siap dilihat profesional.',
              'The label information is complete. The package looks ready.',
            ),
          ),
        4 => (
            title: _s('Hampir Lengkap', 'Almost Complete'),
            message: _s(
              'Hampir sempurna! Tinggal sedikit informasi lagi.',
              'Almost there. Only a little information is left.',
            ),
          ),
        3 => (
            title: _s('Cukup Baik', 'Fairly Good'),
            message: _s(
              'Sebagian besar informasi sudah ada, masih bisa ditingkatkan.',
              'Most of the information is there. It can still be improved.',
            ),
          ),
        2 => (
            title: _s('Berkembang', 'Getting Better'),
            message: _s(
              'Beberapa informasi sudah terdeteksi, masih perlu dilengkapi.',
              'Some information was found. More still needs to be added.',
            ),
          ),
        _ => (
            title: _s('Perlu Perbaikan', 'Needs Improvement'),
            message: _s(
              'Masih banyak informasi penting yang belum ada pada label.',
              'A lot of important information is still missing from the label.',
            ),
          ),
      };

  String levelLabel(int level) => 'Level $level';

  String starRating(double rating) {
    final rounded = (rating * 10).round() / 10;
    return _s('$rounded / 5 bintang', '$rounded / 5 stars');
  }

  String foundInfo(int found, int total) => _s(
        '$found dari $total informasi ditemukan',
        '$found of $total details found',
      );

  String foundParameters(int found, int total) => _s(
        '$found dari $total parameter ditemukan',
        '$found of $total items found',
      );

  String focusLabel(String name) => _s('Fokus: $name', 'Focus: $name');

  String get parametersFoundTitle =>
      _s('Parameter ditemukan', 'Items found');

  String get modelUnavailable => _s(
        'Model 3D belum bisa dimuat.',
        'The 3D model could not be loaded.',
      );

  String scanNotice(ScanNotice notice) => switch (notice.kind) {
        ScanNoticeKind.openScan => _s(
            'Buka menu Scan untuk mengaktifkan kamera.',
            'Open Scan to turn the camera on.',
          ),
        ScanNoticeKind.preparingCamera =>
          _s('Menyiapkan kamera...', 'Starting the camera...'),
        ScanNoticeKind.cameraReady => _s('Kamera siap.', 'Camera is ready.'),
        ScanNoticeKind.scanning =>
          _s('Memindai otomatis...', 'Scanning...'),
        ScanNoticeKind.processingText =>
          _s('Teks sedang diproses...', 'Reading the text...'),
        ScanNoticeKind.newPackage => _s(
            'Kemasan baru: ${notice.detail}. Memindai ulang...',
            'New package: ${notice.detail}. Scanning again...',
          ),
        ScanNoticeKind.focusPackage => _s(
            'Fokus: ${notice.detail}. Arahkan kamera ke kemasan itu.',
            'Focus: ${notice.detail}. Point the camera at that package.',
          ),
        ScanNoticeKind.newParameter =>
          _s('Parameter baru ditemukan.', 'A new item was found.'),
        ScanNoticeKind.foundNamed => _s(
            'Ditemukan: ${parameterName(notice.detail ?? '')}',
            'Found: ${parameterName(notice.detail ?? '')}',
          ),
        ScanNoticeKind.scanningCount => _s(
            'Memindai otomatis... (${notice.found} dari ${notice.total} ditemukan)',
            'Scanning... (${notice.found} of ${notice.total} found)',
          ),
        ScanNoticeKind.paused => _s('Scan dijeda.', 'Scan paused.'),
        ScanNoticeKind.finished => _s('Scan selesai.', 'Scan finished.'),
        ScanNoticeKind.startFailed => _s(
            'Gagal memulai pemindaian.',
            'Could not start the scan.',
          ),
        ScanNoticeKind.openFailed =>
          _s('Gagal membuka kamera.', 'Could not open the camera.'),
        ScanNoticeKind.permissionDenied => _s(
            'Izin kamera ditolak. Aktifkan izin kamera di pengaturan perangkat.',
            'Camera permission was denied. Turn it on in your phone settings.',
          ),
        ScanNoticeKind.noCamera => _s(
            'Kamera tidak tersedia pada perangkat ini.',
            'This device does not have a camera.',
          ),
        ScanNoticeKind.cameraNotReady =>
          _s('Kamera belum siap.', 'The camera is not ready yet.'),
        ScanNoticeKind.missingPlugin => _s(
            'Plugin kamera belum terpasang di build ini. '
                'Stop aplikasi, lalu Run ulang (bukan Hot Reload).',
            'The camera plugin is not in this build. '
                'Stop the app, then run it again (not a hot reload).',
          ),
        ScanNoticeKind.cameraFailed => _s(
            'Gagal mengakses kamera (${notice.detail}).',
            'Could not access the camera (${notice.detail}).',
          ),
        ScanNoticeKind.previewUnavailable => _s(
            'Preview kamera belum tersedia.',
            'The camera preview is not ready yet.',
          ),
        ScanNoticeKind.pluginError =>
          notice.detail?.isNotEmpty == true
              ? notice.detail!
              : _s('Gagal mengakses kamera.', 'Could not access the camera.'),
      };
}

class _AppTextDelegate extends LocalizationsDelegate<AppText> {
  const _AppTextDelegate();

  @override
  bool isSupported(Locale locale) =>
      locale.languageCode == 'id' || locale.languageCode == 'en';

  @override
  Future<AppText> load(Locale locale) async => AppText(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppText> old) => false;
}
