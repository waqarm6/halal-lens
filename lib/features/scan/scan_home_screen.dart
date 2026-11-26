import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import '../../shared/widgets/barcode_graphic.dart';
import '../../shared/widgets/product_widgets.dart';
import '../../shared/widgets/status_widgets.dart';
import '../../shared/widgets/surface_widgets.dart';
import '../../state/providers.dart';

class ScanHomeScreen extends ConsumerWidget {
  const ScanHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    final history = ref.watch(historyProvider);
    final products = history.map((entry) => entry.product).take(6).toList();

    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _confirmExit(context);
      },
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
            children: [
              const SizedBox(height: AppSpacing.lg),
              Text(
                'What’s\ninside?',
                style: text.displaySmall?.copyWith(
                  fontSize: 44,
                  height: .96,
                  letterSpacing: -1.8,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Scan a product to understand its halal status in simple terms.',
                style: text.bodyLarge?.copyWith(
                  color: colors.inkSoft,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              _ScanBarcodeCard(onTap: () => context.push(Routes.scanner)),
              const SizedBox(height: AppSpacing.lg),
              _SearchField(onTap: () => context.push(Routes.search)),
              const SizedBox(height: AppSpacing.xl),
              if (history.isNotEmpty) ...[
                Row(
                  children: [
                    Expanded(
                      child: Text('Recent scans', style: text.titleMedium),
                    ),
                    TextButton(
                      onPressed: () => context.go(Routes.history),
                      child: const Text('See all  ›'),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 194,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: products.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(width: AppSpacing.md),
                    itemBuilder: (context, index) => _RecentProductCard(
                      product: products[index],
                      onTap: () => context.push(
                        Routes.productFor(products[index].barcode),
                      ),
                    ),
                  ),
                ),
              ] else
                _EmptyRecent(
                  onTap: () => context.push(Routes.ingredientCapture),
                ),
              const SizedBox(height: AppSpacing.xl),
              const DisclaimerNote(compact: true),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> _confirmExit(BuildContext context) async {
  final shouldExit = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Exit Halal Lens?'),
      content: const Text('Are you sure you want to close the app?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Exit'),
        ),
      ],
    ),
  );

  if (shouldExit == true && context.mounted) {
    await SystemNavigator.pop();
  }
}

class _ScanBarcodeCard extends StatelessWidget {
  const _ScanBarcodeCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.citron,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
          child: Column(
            children: [
              const BarcodeGraphic(height: 66),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Scan product',
                    style: text.labelLarge?.copyWith(
                      color: AppColors.onyx,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(Icons.north_east, size: 18, color: AppColors.onyx),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      elevation: 3,
      shadowColor: AppColors.onyx.withValues(alpha: .12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: SizedBox(
          height: 54,
          child: Row(
            children: [
              const SizedBox(width: AppSpacing.lg),
              Icon(Icons.search, color: colors.ink, size: 22),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Search for a product…',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: colors.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentProductCard extends StatelessWidget {
  const _RecentProductCard({required this.product, required this.onTap});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 146,
      child: TapScale(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 140,
              width: 146,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Stack(
                children: [
                  Center(
                    child: ProductThumb(
                      imageUrl: product.imageSmallUrl,
                      size: 112,
                      radius: AppRadius.sm,
                    ),
                  ),
                  Align(
                    alignment: Alignment.topRight,
                    child: StatusBadge(status: product.status, dense: true),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (product.brand != null)
              Text(
                product.brand!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.labelSmall?.copyWith(color: colors.muted),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: AppColors.lavender,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              const Icon(
                Icons.document_scanner_outlined,
                color: AppColors.onyx,
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'No barcode? Read the label',
                      style: text.bodyLarge?.copyWith(
                        color: AppColors.onyx,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Photograph the ingredient list instead.',
                      style: text.bodyMedium?.copyWith(
                        color: AppColors.onyx.withValues(alpha: .7),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.onyx),
            ],
          ),
        ),
      ),
    );
  }
}
