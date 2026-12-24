import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../widgets/step_card.dart';

class PanduanScreen extends StatelessWidget {
  const PanduanScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  static const _steps = <({IconData icon, String title, String description})>[
    (
      icon: Icons.home_outlined,
      title: 'Buka halaman utama',
      description:
          'Pastikan Anda berada di beranda aplikasi. Baca deskripsi singkat '
          'agar memahami tujuan evaluasi label.',
    ),
    (
      icon: Icons.document_scanner_outlined,
      title: 'Mulai pemindaian',
      description:
          'Ketuk tombol Mulai Scan. Arahkan kamera ke label, lalu tekan '
          'Deteksi Kemasan untuk melihat hasil evaluasi.',
    ),
    (
      icon: Icons.center_focus_strong_outlined,
      title: 'Arahkan ke label kemasan',
      description:
          'Posisikan label produk agar seluruh informasi terlihat jelas, '
          'dengan pencahayaan yang cukup dan tanpa bayangan.',
    ),
    (
      icon: Icons.checklist_rtl_rounded,
      title: 'Tinjau hasil evaluasi',
      description:
          'Periksa delapan parameter label beserta statusnya: Ditemukan, '
          'Tidak Ada, atau Perlu Verifikasi.',
    ),
    (
      icon: Icons.tips_and_updates_outlined,
      title: 'Ikuti rekomendasi',
      description:
          'Gunakan saran perbaikan untuk melengkapi informasi yang masih '
          'kurang pada label kemasan UMKM Anda.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: showAppBar
          ? AppBar(title: const Text(AppStrings.panduan))
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!showAppBar) ...[
                Text(AppStrings.panduan, style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
              ],
              Text(
                'Ikuti langkah berikut agar evaluasi label berjalan lancar.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              ...List.generate(_steps.length, (index) {
                final step = _steps[index];
                return StepCard(
                  stepNumber: index + 1,
                  title: step.title,
                  description: step.description,
                  icon: step.icon,
                  isLast: index == _steps.length - 1,
                );
              }),
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }
}
