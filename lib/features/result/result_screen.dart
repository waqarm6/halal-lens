import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/status_style.dart';
import '../../core/utils/haptics.dart';
import '../../core/utils/tag_format.dart';
import '../../data/models/halal_info.dart';
import '../../data/models/halal_status.dart';
import '../../data/models/product.dart';
import '../../data/models/rule_set.dart';
import '../../shared/widgets/product_widgets.dart';
import '../../shared/widgets/status_widgets.dart';
import '../../shared/widgets/surface_widgets.dart';
import '../../state/providers.dart';

/// S05 / S06 / S07 - Result.
///
/// One screen covers Halal, Mushbooh and Haram because the structure is
/// identical: status, reason, guidance, evidence, then actions. Only the
/// emphasis and the flagged ingredients change.
class ResultScreen extends ConsumerWidget {
  const ResultScreen({super.key, required this.barcode, this.initialProduct});

  final String barcode;
  final Product? initialProduct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProduct = ref.watch(productProvider(barcode));
    final product = asyncProduct.valueOrNull ?? initialProduct;

    if (product == null) {
      if (asyncProduct.isLoading || asyncProduct.isRefreshing) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      if (asyncProduct.hasError) {
        return _LoadError(
          message: asyncProduct.error.toString(),
          onRetry: () => ref.invalidate(productProvider(barcode)),
          barcode: barcode,
        );
      }
      return _NotFoundView(barcode: barcode);
    }

    return _ResultBody(product: product);
  }
}

class _ResultBody extends ConsumerWidget {
  const _ResultBody({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final prefs = ref.watch(preferencesProvider);
    final saved = ref.watch(isSavedProvider(product.barcode));
    final confidence = ResultConfidence.forProduct(product);
    final guidance = RuleGuidance.forStatus(product.status, prefs.ruleSet);
    final reasons = _reasonsFor(product);

    Future<void> toggleSave() async {
      final notifier = ref.read(historyProvider.notifier);
      final exists = ref
          .read(historyProvider)
          .any((e) => e.product.barcode == product.barcode);
      if (!exists) await notifier.record(product);
      await notifier.toggleSaved(product.barcode);
      await Haptics.light();
    }

    Future<void> share() async {
      await Clipboard.setData(ClipboardData(text: _shareText(product)));
      await Haptics.selection();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Result copied to the clipboard')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Product details'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(Routes.scan);
            }
          },
        ),
        actions: [
          IconButton(
            onPressed: share,
            tooltip: 'Share result',
            icon: const Icon(Icons.share_outlined),
          ),
          IconButton(
            onPressed: toggleSave,
            tooltip: saved ? 'Remove from saved' : 'Save product',
            icon: Icon(
              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          color: c.background,
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.sm,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          child: FilledButton(
            onPressed: () => context.go(Routes.scanner),
            child: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Scan another product'),
                  SizedBox(width: AppSpacing.sm),
                  Icon(Icons.north_east_rounded, size: 18),
                ],
              ),
            ),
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
          _ProductHero(product: product),
          const SizedBox(height: AppSpacing.xl),
          Text(product.name, style: text.headlineSmall?.copyWith(fontSize: 30)),
          if (product.brand != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              product.brand!,
              style: text.bodyLarge?.copyWith(color: c.muted),
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              if (product.quantity != null) _MetaChip(label: product.quantity!),
              _MetaChip(label: product.barcode),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          StatusHeadline(
            status: product.status,
            reason: reasons.headline,
            confidence: confidence,
          ),
          const SizedBox(height: AppSpacing.xl),

          // Plain-language guidance, without exposing internal rule metadata.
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
                    color: AppColors.onyx.withValues(alpha: 0.62),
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
                    color: AppColors.onyx.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),

          // Why this result
          if (reasons.evidence.isNotEmpty) ...[
            const SectionHeading(title: 'Why this result'),
            SectionCard(
              child: Column(
                children: [
                  for (var i = 0; i < reasons.evidence.length; i++) ...[
                    if (i > 0) const Divider(height: AppSpacing.xl),
                    _ReasonRow(reason: reasons.evidence[i]),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Flagged ingredients for ambiguous results
          if (product.flaggedIngredients.isNotEmpty) ...[
            const SectionHeading(title: 'Ingredients to check'),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'These parts of the label have no confirmed halal source:',
                    style: text.bodyMedium?.copyWith(color: c.inkSoft),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final ingredient in product.flaggedIngredients)
                        _IngredientChip(label: ingredient),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Additives
          if (product.additiveLabels.isNotEmpty) ...[
            const SectionHeading(title: 'Additives'),
            SectionCard(
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final additive in product.additivesTags)
                    ActionChip(
                      label: Text(TagFormat.humanize(additive)),
                      avatar: Icon(
                        Icons.science_outlined,
                        size: 15,
                        color: c.action,
                      ),
                      onPressed: () => context.push(
                        Routes.additiveFor(TagFormat.humanize(additive)),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          if (product.imageIngredientsUrl != null &&
              product.imageIngredientsUrl!.isNotEmpty) ...[
            const SectionHeading(title: 'Ingredient label'),
            _IngredientImage(url: product.imageIngredientsUrl!),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Ingredients
          if (product.ingredientsText != null &&
              product.ingredientsText!.isNotEmpty) ...[
            const SectionHeading(title: 'Ingredients'),
            SectionCard(
              child: Text(
                product.ingredientsText!,
                style: text.bodyMedium?.copyWith(color: c.inkSoft, height: 1.6),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ] else ...[
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: c.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: c.border),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.translate_rounded, size: 19, color: c.muted),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      'An English ingredient list is not available for this '
                      'product. Scan the package label for a clearer result.',
                      style: text.bodyMedium?.copyWith(color: c.inkSoft),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          // Allergens
          if (product.allergensTags.isNotEmpty) ...[
            const SectionHeading(title: 'Allergens declared'),
            SectionCard(
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final allergen in product.allergensTags)
                    _MetaChip(label: TagFormat.humanize(allergen)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],

          Row(
            children: [
              Icon(Icons.storage_outlined, size: 16, color: c.muted),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  'Product data from Halal Open Food Facts',
                  style: text.labelMedium?.copyWith(color: c.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const DisclaimerNote(),
        ],
      ),
    );
  }
}

class _IngredientImage extends StatelessWidget {
  const _IngredientImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      label: 'English ingredient label image',
      image: true,
      child: Container(
        height: 240,
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.sm),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.xl),
          border: Border.all(color: colors.border),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.contain,
            placeholder: (_, _) =>
                const Center(child: CircularProgressIndicator(strokeWidth: 2)),
            errorWidget: (_, _, _) => Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: colors.muted,
                size: 32,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProductHero extends StatelessWidget {
  const _ProductHero({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 254,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      alignment: Alignment.center,
      child: ProductThumb(
        imageUrl: product.imageUrl,
        size: 210,
        radius: AppRadius.lg,
        status: product.status,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: c.background,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: c.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: c.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _IngredientChip extends StatelessWidget {
  const _IngredientChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: c.softReview,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: c.review.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 14, color: c.review),
          const SizedBox(width: AppSpacing.xs),
          Text(
            _capitalise(label),
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: c.review),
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
    final c = context.colors;
    final color = reason.isCaution ? c.review : c.action;
    final icon = switch (reason.type) {
      'ingredients-ok' => Icons.check_circle_outline,
      'halal-label' => Icons.workspace_premium_outlined,
      'alcohol' || 'pork' => Icons.block_outlined,
      'uncertain-ingredient' => Icons.error_outline,
      'label-needed' => Icons.visibility_outlined,
      'conflicting-labels' => Icons.compare_arrows_outlined,
      _ => Icons.info_outline,
    };

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            reason.text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Not found - a valid, first-class state
// ---------------------------------------------------------------------------

class _NotFoundView extends ConsumerWidget {
  const _NotFoundView({required this.barcode});

  final String barcode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Not in the database'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(Routes.scan);
            }
          },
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
            status: HalalStatus.unknown,
            reason:
                'We could not match this barcode yet. An unknown product is not '
                'the same as a halal one.',
            confidence: ResultConfidence.unavailable,
          ),
          const SizedBox(height: AppSpacing.lg),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Barcode $barcode', style: text.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'This barcode has no record, or the record has no ingredient '
                  'list. You can read the label yourself, search by name, or '
                  'submit the product so the community can review it.',
                  style: text.bodyMedium?.copyWith(color: c.inkSoft),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          FilledButton.icon(
            onPressed: () => context.pushReplacement(Routes.ingredientCapture),
            icon: const Icon(Icons.photo_camera_outlined),
            label: const Text('Scan the ingredient panel'),
          ),
          const SizedBox(height: AppSpacing.md),
          OutlinedButton.icon(
            onPressed: () =>
                context.pushReplacement('${Routes.search}?q=$barcode'),
            icon: const Icon(Icons.search),
            label: const Text('Search by name'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Center(
            child: TextButton.icon(
              onPressed: () => context.go(Routes.scan),
              icon: const Icon(Icons.qr_code_scanner_outlined, size: 18),
              label: const Text('Scan another product'),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const DisclaimerNote(),
        ],
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({
    required this.message,
    required this.onRetry,
    required this.barcode,
  });

  final String message;
  final VoidCallback onRetry;
  final String barcode;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(leading: BackButton(onPressed: () => context.pop())),
      body: EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'The record could not be loaded',
        message: message,
        action: FilledButton(
          onPressed: onRetry,
          child: const Text('Try again'),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Deriving readable evidence
// ---------------------------------------------------------------------------

class _Reasons {
  const _Reasons({required this.headline, required this.evidence});

  final String headline;
  final List<HalalReason> evidence;
}

_Reasons _reasonsFor(Product product) {
  final headline = switch (product.status) {
    HalalStatus.halal =>
      'No pork or alcohol was found in the ingredient list on record.',
    HalalStatus.doubtful =>
      'Some ingredients have no confirmed source on the label.',
    HalalStatus.haram =>
      'Pork or alcohol appears in the ingredient list on record.',
    HalalStatus.unknown =>
      'There is no English ingredient list on record for this product.',
  };

  final evidence = <HalalReason>[];
  final reasonTypes = (product.halal?.reasons ?? const <HalalReason>[])
      .map((reason) => reason.type)
      .toSet();

  for (final type in reasonTypes) {
    final englishText = switch (type) {
      'ingredients-ok' =>
        'No pork or alcohol was identified in the recorded ingredients.',
      'halal-label' => 'A halal declaration is recorded for this product.',
      'alcohol' => 'Alcohol is listed in the recorded ingredients.',
      'pork' => 'A pork-derived ingredient is listed in the record.',
      'uncertain-ingredient' =>
        'One or more ingredient sources could not be confirmed.',
      'conflicting-labels' =>
        'The product record contains conflicting label information.',
      'label-needed' ||
      'no-ingredients' => 'Check the package label before making a decision.',
      _ => null,
    };
    if (englishText != null) {
      evidence.add(HalalReason(type: type, text: englishText));
    }
  }

  if (evidence.isEmpty) {
    evidence.add(HalalReason(type: 'info', text: headline));
  }
  evidence.add(
    const HalalReason(
      type: 'label-needed',
      text:
          'Always check the packaging before you decide: the recipe on the shelf can '
          'differ from the record in the database.',
    ),
  );

  return _Reasons(headline: headline, evidence: evidence);
}

String _shareText(Product product) {
  final buffer = StringBuffer()
    ..writeln(
      '${product.name}${product.brand == null ? '' : ' - ${product.brand}'}',
    )
    ..writeln('Halal Lens status: ${product.status.displayLabel}')
    ..writeln('Barcode: ${product.barcode}');
  buffer.writeln('Check the packaging. Data: Halal Open Food Facts (ODbL).');
  return buffer.toString();
}

String _capitalise(String value) =>
    value.isEmpty ? value : value[0].toUpperCase() + value.substring(1);
