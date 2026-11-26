import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/product_widgets.dart';
import '../../shared/widgets/surface_widgets.dart';
import '../../state/providers.dart';

class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final saved = ref.watch(
      historyProvider.select(
        (entries) => entries.where((entry) => entry.saved).toList(),
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        automaticallyImplyLeading: false,
      ),
      body: saved.isEmpty
          ? EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No favorites yet',
              message: 'Tap the heart on a product to keep it here.',
              action: FilledButton.icon(
                onPressed: () => context.go(Routes.scan),
                icon: const Icon(Icons.qr_code_scanner_rounded),
                label: const Text('Scan a product'),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.sm,
                AppSpacing.xl,
                AppSpacing.xxxl,
              ),
              itemCount: saved.length,
              separatorBuilder: (_, _) => Divider(color: colors.border),
              itemBuilder: (context, index) {
                final entry = saved[index];
                return ProductRow(
                  product: entry.product,
                  onTap: () => context.push(
                    Routes.productFor(entry.product.barcode),
                    extra: entry.product,
                  ),
                  trailing: IconButton(
                    onPressed: () => ref
                        .read(historyProvider.notifier)
                        .toggleSaved(entry.product.barcode),
                    tooltip: 'Remove from favorites',
                    icon: const Icon(Icons.favorite_rounded),
                  ),
                );
              },
            ),
    );
  }
}
