import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_data.dart';
import '../core/constants/app_strings.dart';
import '../core/l10n/app_text.dart';
import '../core/models/scan_result.dart';
import '../core/services/official_lookup_service.dart';
import '../core/services/recommendation_service.dart';
import '../core/services/scan_history_service.dart';
import '../widgets/app_card.dart';
import '../widgets/packaging_level_card.dart';
import '../widgets/packaging_model_viewer.dart';
import '../widgets/status_badge.dart';

class HasilScreen extends StatefulWidget {
  const HasilScreen({
    super.key,
    this.scanResult,
    this.showAppBar = true,
  });

  /// Hasil evaluasi dari OCR / EvaluationEngine.
  final ScanResult? scanResult;
  final bool showAppBar;

  @override
  State<HasilScreen> createState() => _HasilScreenState();
}

class _HasilScreenState extends State<HasilScreen> {
  bool _saved = false;

  List<LabelParameter> get _parameters =>
      widget.scanResult?.parameters ?? const <LabelParameter>[];

  int get _foundCount =>
      _parameters.where((p) => p.status == LabelStatus.ditemukan).length;

  Future<void> _saveResult() async {
    final result = widget.scanResult;
    if (result == null || _saved) return;
    await ScanHistoryService.instance.save(result);
    if (!mounted) return;
    setState(() => _saved = true);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppText.of(context).hasilDisimpan)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = AppText.of(context);
    final parameters = _parameters;
    final scanResult = widget.scanResult;

    return Scaffold(
      appBar: widget.showAppBar
          ? AppBar(
              title: Text(text.hasil),
              actions: [
                if (scanResult != null && parameters.isNotEmpty)
                  TextButton.icon(
                    onPressed: _saved ? null : _saveResult,
                    icon: Icon(
                      _saved
                          ? Icons.bookmark_rounded
                          : Icons.bookmark_add_outlined,
                    ),
                    label: Text(
                      _saved ? text.tersimpan : text.simpanHasil,
                    ),
                  ),
              ],
            )
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!widget.showAppBar) ...[
                Text(text.hasil, style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  parameters.isEmpty ? text.resultEmpty : text.resultSummary,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
              if (parameters.isEmpty)
                AppCard(
                  child: Text(
                    text.resultEmptyCard,
                    style: theme.textTheme.bodyMedium,
                  ),
                )
              else ...[
                if (scanResult?.catalogProduct case final catalog?) ...[
                  PackagingModelViewer(
                    assetPath: catalog.modelAssetPath,
                    alt: catalog.name,
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (scanResult?.displayProductName case final productName?
                    when productName.isNotEmpty) ...[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          text.namaProduk,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          productName,
                          style: theme.textTheme.titleLarge,
                        ),
                        if (scanResult?.catalogProduct?.producer
                            case final producer?
                            when producer.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            text.produsen,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            producer,
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                PackagingLevelCard(foundCount: _foundCount),
                const SizedBox(height: AppSpacing.md),
                const Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    StatusBadge(status: LabelStatus.ditemukan),
                    StatusBadge(status: LabelStatus.belumTerdeteksi),
                    StatusBadge(status: LabelStatus.perluVerifikasi),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text.parameterLabel,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...List.generate(parameters.length, (index) {
                        return ParameterListTile(
                          parameter: parameters[index],
                          showDivider: index < parameters.length - 1,
                        );
                      }),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  text.disclaimerOcr,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _recommendationButton(parameters),
              ],
              const SizedBox(height: AppSpacing.md),
            ],
          ),
        ),
      ),
    );
  }

  Widget _recommendationButton(List<LabelParameter> parameters) {
    return FilledButton.icon(
      onPressed: () {
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppSpacing.radiusXl),
            ),
          ),
          builder: (context) => _RecommendationSheet(
            parameters: parameters,
          ),
        );
      },
      icon: const Icon(Icons.tips_and_updates_outlined),
      label: Text(AppText.of(context).lihatRekomendasi),
    );
  }
}

class _RecommendationSheet extends StatelessWidget {
  const _RecommendationSheet({required this.parameters});

  final List<LabelParameter> parameters;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = AppText.of(context);
    final missing = RecommendationService.forMissing(parameters);
    final toVerify = RecommendationService.forNeedsVerification(parameters);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xl + bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text.rekomendasi, style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.md),
            if (missing.isEmpty && toVerify.isEmpty)
              Text(
                text.rekomendasiLengkap,
                style: theme.textTheme.bodyMedium,
              )
            else ...[
              if (missing.isNotEmpty) ...[
                Text(
                  text.yangBelumAda,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                ...missing.map(
                  (item) => _AdviceBlock(
                    name: text.parameterName(item.name),
                    advice: text.missingAdvice(item.name),
                    parameterKey: item.name,
                  ),
                ),
              ],
              if (toVerify.isNotEmpty) ...[
                Text(
                  text.perluDicek,
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                ...toVerify.map(
                  (item) => _AdviceBlock(
                    name: text.parameterName(item.name),
                    advice: text.verifyAdvice(item.name),
                    parameterKey: item.name,
                  ),
                ),
              ],
            ],
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: Text(text.mengerti),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdviceBlock extends StatelessWidget {
  const _AdviceBlock({
    required this.name,
    required this.advice,
    required this.parameterKey,
  });

  final String name;
  final String advice;
  final String parameterKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: theme.textTheme.titleSmall?.copyWith(
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(advice, style: theme.textTheme.bodyMedium),
          if (OfficialLookupService.hasOfficialCheck(parameterKey))
            TextButton.icon(
              onPressed: () =>
                  OfficialLookupService.openOfficialSite(parameterKey),
              icon: const Icon(Icons.open_in_new_rounded, size: 16),
              label: Text(AppText.of(context).checkButton(parameterKey)),
            ),
        ],
      ),
    );
  }
}
