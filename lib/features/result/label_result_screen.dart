import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/status_style.dart';
import '../../data/analysis/ingredient_analyzer.dart';
import '../../data/models/halal_info.dart';
import '../../data/models/halal_status.dart';
import '../../data/models/rule_set.dart';
import '../../shared/widgets/status_widgets.dart';
import '../../shared/widgets/surface_widgets.dart';
import '../../state/providers.dart';

/// Focused result for an ingredient-label scan.
class LabelResultScreen extends ConsumerWidget {
  const LabelResultScreen({super.key, required this.analysis});

  final LabelAnalysis analysis;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final ruleSet = ref.watch(preferencesProvider).ruleSet;
    final guidance = RuleGuidance.forStatus(analysis.status, ruleSet);
    final confidence = analysis.status == HalalStatus.doubtful
        ? ResultConfidence.needsReview
        : ResultConfidence.labelOnly;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Ingredient result'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: colors.background,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          child: FilledButton.icon(
            onPressed: () => context.pushReplacement(Routes.ingredientCapture),
            icon: const Icon(Icons.document_scanner_outlined),
            label: const Text('Scan another label'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        children: [
          StatusHeadline(
            status: analysis.status,
            reason: analysis.summary,
            confidence: confidence,
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            padding: const EdgeInsets.all(AppSpacing.xl),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(AppRadius.xl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WHAT TO DO',
                  style: text.labelSmall?.copyWith(
                    color: AppColors.onyx.withValues(alpha: .62),
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  guidance.headline,
                  style: text.titleLarge?.copyWith(
                    color: AppColors.onyx,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  guidance.detail,
                  style: text.bodyMedium?.copyWith(
                    color: AppColors.onyx.withValues(alpha: .72),
                  ),
                ),
              ],
            ),
          ),
          if (analysis.reasons.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xl),
            const SectionHeading(title: 'Why this result'),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: colors.border),
              ),
              child: Column(
                children: [
                  for (var i = 0; i < analysis.reasons.length; i++) ...[
                    if (i > 0) const Divider(height: AppSpacing.xl),
                    _ReasonRow(reason: analysis.reasons[i]),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          OutlinedButton.icon(
            onPressed: () => context.pushReplacement(Routes.scanner),
            icon: const Icon(Icons.qr_code_scanner_rounded),
            label: const Text('Scan a barcode instead'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'This result is based only on the English text recognized from '
            'your image. Always check the package.',
            style: text.labelMedium?.copyWith(
              color: colors.muted,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonRow extends StatelessWidget {
  const _ReasonRow({required this.reason});

  final HalalReason reason;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final caution = reason.isCaution;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          caution ? Icons.error_outline_rounded : Icons.check_circle_outline,
          color: caution ? colors.review : colors.action,
          size: 19,
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(reason.text)),
      ],
    );
  }
}
