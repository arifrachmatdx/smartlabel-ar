import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';

/// Logo tunggal — ganti [assetPath] ke AssetImage tanpa mengubah layout.
/// Jika [assetPath] null, menampilkan placeholder teks.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    required this.label,
    this.assetPath,
    this.size = 64,
  });

  final String label;
  final String? assetPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      child: SizedBox(
        width: size,
        height: size,
        child: assetPath != null
            ? Image.asset(
                assetPath!,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) =>
                    _Placeholder(label: label),
              )
            : _Placeholder(label: label),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
        border: Border.all(color: AppColors.outline),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.onSurfaceVariant,
              fontSize: 9,
              height: 1.2,
            ),
      ),
    );
  }
}

/// Baris tiga logo institusi (dipakai di splash screen).
class PartnerLogoRow extends StatelessWidget {
  const PartnerLogoRow({
    super.key,
    this.logoSize = 72,
    this.showBackground = true,
  });

  final double logoSize;
  final bool showBackground;

  @override
  Widget build(BuildContext context) {
    final logos = Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: AppLogo(
            label: 'Logo IWU',
            assetPath: AppAssets.logoIwu,
            size: logoSize,
          ),
        ),
        Expanded(
          child: AppLogo(
            label: 'Logo UNIKOM',
            assetPath: AppAssets.logoUnikom,
            size: logoSize,
          ),
        ),
        Expanded(
          child: AppLogo(
            label: 'Logo DP3AKB',
            assetPath: AppAssets.logoDp3akb,
            size: logoSize,
          ),
        ),
      ],
    );

    if (!showBackground) return logos;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.logoBar,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: logos,
    );
  }
}
