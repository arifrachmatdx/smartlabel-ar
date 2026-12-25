import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_data.dart';
import '../core/constants/app_strings.dart';
import '../core/l10n/app_text.dart';
import '../core/services/official_lookup_service.dart';

/// Badge status parameter label dengan warna konsisten.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final LabelStatus status;

  @override
  Widget build(BuildContext context) {
    final text = AppText.of(context);
    final (label, fg, bg) = switch (status) {
      LabelStatus.ditemukan => (
          text.statusFound,
          AppColors.statusFound,
          AppColors.statusFoundBg,
        ),
      LabelStatus.belumTerdeteksi => (
          text.statusMissing,
          AppColors.statusMissing,
          AppColors.statusMissingBg,
        ),
      LabelStatus.perluVerifikasi => (
          text.statusVerify,
          AppColors.statusVerify,
          AppColors.statusVerifyBg,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}

/// Baris item parameter pada halaman Hasil.
class ParameterListTile extends StatelessWidget {
  const ParameterListTile({
    super.key,
    required this.parameter,
    this.showDivider = true,
  });

  final LabelParameter parameter;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm + 2),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppText.of(context).parameterName(parameter.name),
                      style: theme.textTheme.titleSmall,
                    ),
                    if (OfficialLookupService.hasOfficialCheck(parameter.name))
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: TextButton.icon(
                          onPressed: () => _openOfficialSite(context),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 32),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          icon: const Icon(Icons.open_in_new_rounded, size: 16),
                          label: Text(
                            AppText.of(context).checkButton(parameter.name),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              StatusBadge(status: parameter.status),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }

  Future<void> _openOfficialSite(BuildContext context) async {
    final opened = await OfficialLookupService.openOfficialSite(parameter.name);
    if (!context.mounted || opened) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppText.of(context).cannotOpen(
            AppText.of(context).checkButton(parameter.name),
          ),
        ),
      ),
    );
  }
}

/// Indikator kelengkapan label dengan persentase.
class CompletenessIndicator extends StatelessWidget {
  const CompletenessIndicator({
    super.key,
    required this.percentage,
    this.label,
  });

  final double percentage;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = percentage.clamp(0.0, 100.0);
    final progress = clamped / 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label ?? AppText.of(context).kelengkapanLabel,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              '${clamped.toInt()}%',
              style: theme.textTheme.titleMedium?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: AppColors.surfaceMuted,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
