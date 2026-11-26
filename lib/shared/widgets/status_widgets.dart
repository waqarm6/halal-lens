import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/status_style.dart';
import '../../data/models/halal_status.dart';

/// Compact status chip used in lists and headers.
///
/// Always renders an icon *and* a text label next to the colour, per the
/// accessibility rule in the blueprint.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status, this.dense = false});

  final HalalStatus status;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = status.color(c);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? AppSpacing.sm : AppSpacing.md,
        vertical: dense ? 3 : 6,
      ),
      decoration: BoxDecoration(
        color: status.softColor(c),
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: dense ? 13 : 15, color: color),
          const SizedBox(width: AppSpacing.xs),
          Text(
            status.displayLabel,
            style:
                (dense
                        ? Theme.of(context).textTheme.labelSmall
                        : Theme.of(context).textTheme.labelMedium)
                    ?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// The large, above-the-fold status block at the top of a result screen.
class StatusHeadline extends StatelessWidget {
  const StatusHeadline({
    super.key,
    required this.status,
    required this.reason,
    required this.confidence,
  });

  final HalalStatus status;
  final String reason;
  final ResultConfidence confidence;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final color = status.color(c);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.onyx,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(status.icon, color: color, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'PRODUCT READING',
                style: text.labelSmall?.copyWith(
                  color: AppColors.citron,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            status.displayLabel,
            style: text.displaySmall?.copyWith(
              fontSize: 40,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            status.qualifier,
            style: text.titleMedium?.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            reason,
            style: text.bodyMedium?.copyWith(
              color: Colors.white70,
              height: 1.5,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ConfidenceChip(confidence: confidence, onDark: true),
        ],
      ),
    );
  }
}

/// Human-language confidence indicator.
class ConfidenceChip extends StatelessWidget {
  const ConfidenceChip({
    super.key,
    required this.confidence,
    this.onDark = false,
  });

  final ResultConfidence confidence;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final icon = switch (confidence) {
      ResultConfidence.verified => Icons.check_circle_outline,
      ResultConfidence.labelOnly => Icons.receipt_long_outlined,
      ResultConfidence.needsReview => Icons.error_outline,
      ResultConfidence.unavailable => Icons.help_outline,
    };
    return Row(
      children: [
        Icon(icon, size: 16, color: onDark ? Colors.white60 : c.muted),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            'Confidence: ${confidence.label}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: onDark ? Colors.white60 : c.muted,
            ),
          ),
        ),
      ],
    );
  }
}
