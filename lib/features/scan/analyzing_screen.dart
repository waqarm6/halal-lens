import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/api/halal_api_client.dart';
import '../../data/models/search_page.dart';
import '../../state/providers.dart';

/// S04 - Analysing.
///
/// A single indeterminate line while the record is fetched. The screen never
/// shows invented percentages or a fake "thinking" animation.
class AnalyzingScreen extends ConsumerStatefulWidget {
  const AnalyzingScreen({super.key, required this.barcode});

  final String barcode;

  @override
  ConsumerState<AnalyzingScreen> createState() => _AnalyzingScreenState();
}

class _AnalyzingScreenState extends ConsumerState<AnalyzingScreen> {
  bool _navigated = false;

  Future<void> _finish() async {
    if (_navigated || !mounted) return;
    _navigated = true;
    context.pushReplacement(Routes.productFor(widget.barcode));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final lookup = ref.watch(barcodeLookupProvider(widget.barcode));

    ref.listen<AsyncValue<LookupResult>>(
      barcodeLookupProvider(widget.barcode),
      (previous, next) {
        next.whenData((result) async {
          if (result is LookupFound) {
            // Keep the scan history warm even before the result is read.
            await ref.read(historyProvider.notifier).record(result.product);
          }
          WidgetsBinding.instance.addPostFrameCallback((_) => _finish());
        });
      },
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          tooltip: 'Cancel',
          onPressed: () => context.pop(),
        ),
      ),
      body: switch (lookup) {
        AsyncError(:final error) => _LookupError(
          message: error is ApiException
              ? error.message
              : 'The record could not be read.',
          onRetry: () {
            _navigated = false;
            ref.invalidate(barcodeLookupProvider(widget.barcode));
          },
        ),
        _ => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: AppColors.onyx,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                  ),
                  child: const Icon(
                    Icons.qr_code_2_rounded,
                    size: 48,
                    color: AppColors.citron,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Checking product', style: text.headlineSmall),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  widget.barcode,
                  style: text.bodyMedium?.copyWith(color: c.muted),
                ),
                const SizedBox(height: AppSpacing.xl),
                SizedBox(
                  width: 180,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                    child: const LinearProgressIndicator(
                      minHeight: 4,
                      backgroundColor: Color(0xFFE4E4E1),
                      color: AppColors.citron,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      },
    );
  }
}

class _LookupError extends StatelessWidget {
  const _LookupError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_off_outlined, size: 40, color: c.muted),
            const SizedBox(height: AppSpacing.lg),
            Text('You are offline', style: text.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: c.muted),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton(
              onPressed: () =>
                  context.pushReplacement(Routes.ingredientCapture),
              child: const Text('Scan the label instead'),
            ),
          ],
        ),
      ),
    );
  }
}
