import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/status_style.dart';
import '../../data/content/additive_library.dart';
import '../../data/models/halal_status.dart';
import '../../shared/widgets/product_widgets.dart';
import '../../shared/widgets/status_widgets.dart';
import '../../shared/widgets/surface_widgets.dart';
import '../../state/providers.dart';

/// S08 - Additive / ingredient detail.
///
/// Progressive disclosure: status and a one-line reason first, then origin,
/// which products carry it, and what to look for on the label.
class AdditiveDetailScreen extends ConsumerWidget {
  const AdditiveDetailScreen({super.key, required this.code, this.additive});

  final String code;
  final Additive? additive;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final item = additive;
    final products = ref.watch(additiveProductsProvider(code));

    return Scaffold(
      appBar: AppBar(
        title: Text(item?.name ?? code),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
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
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: (item?.status ?? HalalStatus.unknown).softColor(
                          c,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        code,
                        style: text.titleMedium?.copyWith(
                          color: (item?.status ?? HalalStatus.unknown).color(c),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    if (item != null)
                      StatusBadge(status: item.status)
                    else
                      Text(
                        'Not in the offline library',
                        style: text.labelMedium?.copyWith(color: c.muted),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(item?.name ?? code, style: text.titleLarge),
                if (item != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.category,
                    style: text.labelMedium?.copyWith(color: c.muted),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          if (item != null) ...[
            SectionHeading(title: 'What it means'),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.note, style: text.bodyLarge?.copyWith(height: 1.5)),
                  if (item.origin != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    DetailRow(label: 'Typical origin', value: item.origin!),
                  ],
                  DetailRow(label: 'Status', value: item.status.labelMeaning),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            if (item.aliases.isNotEmpty) ...[
              SectionHeading(title: 'Also written as'),
              SectionCard(
                child: Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    for (final alias in item.aliases) Chip(label: Text(alias)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            _RelatedAdditives(current: item),
            const SizedBox(height: AppSpacing.lg),
          ],
          SectionHeading(
            title: 'Products in the database that list it',
            trailing: TextButton(
              onPressed: () => context.push('${Routes.search}?q=$code'),
              child: const Text('Search'),
            ),
          ),
          products.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: LinearProgressIndicator(minHeight: 3),
            ),
            error: (_, _) => Text(
              'Could not load products for this additive.',
              style: text.bodyMedium?.copyWith(color: c.muted),
            ),
            data: (list) {
              if (list.isEmpty) {
                return Text(
                  'No products on record list this additive.',
                  style: text.bodyMedium?.copyWith(color: c.muted),
                );
              }
              return Column(
                children: [
                  for (final product in list.take(6))
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ProductRow(
                        product: product,
                        onTap: () =>
                            context.push(Routes.productFor(product.barcode)),
                      ),
                    ),
                ],
              );
            },
          ),
          const SizedBox(height: AppSpacing.xl),
          const DisclaimerNote(),
        ],
      ),
    );
  }
}

class _RelatedAdditives extends StatelessWidget {
  const _RelatedAdditives({required this.current});

  final Additive current;

  @override
  Widget build(BuildContext context) {
    final related = AdditiveLibrary.all
        .where(
          (a) =>
              a.code != current.code &&
              (a.category == current.category || a.status == current.status),
        )
        .take(4)
        .toList();
    if (related.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionHeading(title: 'Related'),
        SectionCard(
          child: Column(
            children: [
              for (var i = 0; i < related.length; i++) ...[
                if (i > 0) const Divider(height: AppSpacing.lg),
                InkWell(
                  onTap: () =>
                      context.push(Routes.additiveFor(related[i].code)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.xs,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${related[i].code} · ${related[i].name}',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        StatusBadge(status: related[i].status, dense: true),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
