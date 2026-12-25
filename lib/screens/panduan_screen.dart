import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../core/l10n/app_text.dart';
import '../widgets/step_card.dart';

class PanduanScreen extends StatelessWidget {
  const PanduanScreen({super.key, this.showAppBar = true});

  final bool showAppBar;

  static const _icons = <IconData>[
    Icons.home_outlined,
    Icons.document_scanner_outlined,
    Icons.center_focus_strong_outlined,
    Icons.checklist_rtl_rounded,
    Icons.tips_and_updates_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = AppText.of(context);
    final steps = text.guideSteps;

    return Scaffold(
      appBar: showAppBar ? AppBar(title: Text(text.panduan)) : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!showAppBar) ...[
                Text(text.panduan, style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
              ],
              Text(
                text.guideIntro,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.lg),
              ...List.generate(steps.length, (index) {
                final step = steps[index];
                return StepCard(
                  stepNumber: index + 1,
                  title: step.title,
                  description: step.description,
                  icon: _icons[index],
                  isLast: index == steps.length - 1,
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
