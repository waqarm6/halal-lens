import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/barcode_graphic.dart';
import '../../state/providers.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;

    void continueTo(String route) {
      ref.read(preferencesProvider.notifier).completeOnboarding();
      context.go(route);
    }

    return Scaffold(
      backgroundColor: AppColors.onyx,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: const BoxDecoration(
                              color: AppColors.citron,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            'HALAL LENS',
                            style: text.labelMedium?.copyWith(
                              color: Colors.white,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(flex: 3),
                      Text(
                        'Know what’s\ninside.',
                        style: text.displaySmall?.copyWith(
                          color: Colors.white,
                          fontSize: 48,
                          height: .98,
                          letterSpacing: -2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        'Scan food. Understand the ingredients. Make a choice with confidence.',
                        style: text.bodyLarge?.copyWith(
                          color: Colors.white.withValues(alpha: .72),
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xxxl),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.citron,
                          borderRadius: BorderRadius.circular(AppRadius.xl),
                        ),
                        child: const BarcodeGraphic(height: 82),
                      ),
                      const Spacer(flex: 4),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => continueTo(Routes.scan),
                          label: const Text('Get started'),
                          icon: const Icon(Icons.north_east, size: 18),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => continueTo(Routes.search),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Search for a product'),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Decision support based on open product data. Not a religious ruling.',
                        textAlign: TextAlign.center,
                        style: text.labelSmall?.copyWith(
                          color: Colors.white.withValues(alpha: .46),
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
