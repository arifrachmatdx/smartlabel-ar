import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_data.dart';
import '../core/constants/app_strings.dart';
import '../core/l10n/app_text.dart';
import '../core/models/packaging_level.dart';
import '../core/models/scan_history_entry.dart';
import '../core/services/scan_history_service.dart';
import '../widgets/app_card.dart';
import 'hasil_screen.dart';

/// Daftar riwayat scan yang pernah disimpan.
class RiwayatScanScreen extends StatefulWidget {
  const RiwayatScanScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<RiwayatScanScreen> createState() => _RiwayatScanScreenState();
}

class _RiwayatScanScreenState extends State<RiwayatScanScreen> {
  final _history = ScanHistoryService.instance;

  @override
  void initState() {
    super.initState();
    _history.loadIfNeeded();
    _history.addListener(_onHistoryChanged);
  }

  @override
  void dispose() {
    _history.removeListener(_onHistoryChanged);
    super.dispose();
  }

  void _onHistoryChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = AppText.of(context);
    final entries = _history.entries;

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(title: Text(text.riwayatScan))
          : null,
      body: SafeArea(
        child: entries.isEmpty
            ? _EmptyHistory(showAppBar: widget.showAppBar)
            : ListView(
                padding: AppSpacing.pagePadding,
                children: [
                  if (!widget.showAppBar) ...[
                    Text(
                      text.riwayatScan,
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      text.historyIntro,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                  ],
                  for (var i = 0; i < entries.length; i++) ...[
                    if (i > 0) const SizedBox(height: AppSpacing.sm),
                    _HistoryListTile(
                      entry: entries[i],
                      onTap: () => _openDetail(entries[i]),
                    ),
                  ],
                ],
              ),
      ),
    );
  }

  void _openDetail(ScanHistoryEntry entry) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => HasilScreen(
          scanResult: entry.result,
          showAppBar: true,
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.showAppBar});

  final bool showAppBar;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = AppText.of(context);

    return Padding(
      padding: AppSpacing.pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!showAppBar) ...[
            Text(text.riwayatScan, style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
          ],
          const Spacer(),
          AppCard(
            child: Column(
              children: [
                Icon(
                  Icons.history_rounded,
                  size: 56,
                  color: AppColors.primary.withValues(alpha: 0.7),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  text.historyEmptyTitle,
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  text.historyEmptyBody,
                  style: theme.textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}

class _HistoryListTile extends StatelessWidget {
  const _HistoryListTile({
    required this.entry,
    required this.onTap,
  });

  final ScanHistoryEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = AppText.of(context);
    final foundCount = entry.result.parameters
        .where((p) => p.status == LabelStatus.ditemukan)
        .length;
    final level = PackagingLevel.fromCounts(
      foundCount: foundCount,
      totalCount: entry.result.parameters.length,
    );
    final savedLabel = _formatSavedAt(entry.savedAt);

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.title,
                  style: theme.textTheme.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  text.historyMeta(
                    level: level.level,
                    found: level.foundCount,
                    total: level.totalCount,
                    when: savedLabel,
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  static String _formatSavedAt(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} · $hour:$minute';
  }
}
