import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../state/providers.dart';

class PremiumScreen extends ConsumerWidget {
  const PremiumScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscription = ref.watch(subscriptionProvider);
    final premium = ref.watch(
      preferencesProvider.select((value) => value.premiumUnlocked),
    );
    final text = Theme.of(context).textTheme;
    final selectedPlan = subscription.selectedProductId;
    final price =
        subscription.product?.price ?? premiumFallbackPrices[selectedPlan]!;
    final period = premiumPeriodLabel(selectedPlan);
    // Dismissal returns to the shell, but protected actions still redirect to
    // this paywall until the store reports an active entitlement.
    void close() => context.go('${Routes.scan}?paywallDismissed=1');

    return Scaffold(
      backgroundColor: AppColors.onyx,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: close,
                tooltip: 'Maybe later',
                icon: const Icon(Icons.close_rounded, color: Colors.white70),
              ),
            ),
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(28),
                child: Image.asset(
                  'assets/brand/app_icon_premium.png',
                  width: 112,
                  height: 112,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              premium ? 'Premium is active.' : 'Shop with confidence.',
              textAlign: TextAlign.center,
              style: text.displaySmall?.copyWith(
                color: Colors.white,
                fontSize: 38,
                letterSpacing: -1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              premium
                  ? 'Your membership is ready on this device.'
                  : 'Try every Halal Lens feature free for 3 days.',
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(
                color: Colors.white60,
                height: 1.45,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: _PlanOption(
                    label: 'Weekly',
                    price:
                        subscription.products[premiumWeeklyProductId]?.price ??
                        premiumFallbackPrices[premiumWeeklyProductId]!,
                    period: '/week',
                    selected: selectedPlan == premiumWeeklyProductId,
                    onTap: () => ref
                        .read(subscriptionProvider.notifier)
                        .selectProduct(premiumWeeklyProductId),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _PlanOption(
                    label: 'Monthly',
                    price:
                        subscription.products[premiumMonthlyProductId]?.price ??
                        premiumFallbackPrices[premiumMonthlyProductId]!,
                    period: '/month',
                    selected: selectedPlan == premiumMonthlyProductId,
                    onTap: () => ref
                        .read(subscriptionProvider.notifier)
                        .selectProduct(premiumMonthlyProductId),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _PlanOption(
                    label: 'Yearly',
                    price:
                        subscription.products[premiumYearlyProductId]?.price ??
                        premiumFallbackPrices[premiumYearlyProductId]!,
                    period: '/year',
                    selected: selectedPlan == premiumYearlyProductId,
                    onTap: () => ref
                        .read(subscriptionProvider.notifier)
                        .selectProduct(premiumYearlyProductId),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            const _PremiumFeature(
              icon: Icons.qr_code_scanner_rounded,
              title: 'Unlimited product scans',
              body: 'Scan barcodes and ingredient labels whenever you shop.',
            ),
            const _PremiumFeature(
              icon: Icons.fact_check_outlined,
              title: 'Clear ingredient evidence',
              body: 'See what was found and why the result was assigned.',
            ),
            const _PremiumFeature(
              icon: Icons.bookmark_border_rounded,
              title: 'History and favorites',
              body: 'Keep useful products close without cloud tracking.',
            ),
            const SizedBox(height: AppSpacing.xl),
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .06),
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: Colors.white10),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.event_available_outlined,
                    color: AppColors.citron,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      premium
                          ? 'Membership unlocked'
                          : 'Today: free · Day 3: $price/$period',
                      style: text.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ),
            if (subscription.error != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(
                subscription.error!,
                textAlign: TextAlign.center,
                style: text.bodySmall?.copyWith(color: const Color(0xFFE9A39D)),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: premium
                    ? close
                    : subscription.product == null ||
                          subscription.purchasePending
                    ? null
                    : () =>
                          ref.read(subscriptionProvider.notifier).startTrial(),
                child: subscription.purchasePending
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(premium ? 'Continue' : 'Start 3-day free trial'),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextButton(
              onPressed: subscription.purchasePending
                  ? null
                  : () => ref
                        .read(subscriptionProvider.notifier)
                        .restorePurchases(),
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
              child: const Text('Restore purchases'),
            ),
            TextButton(
              onPressed: subscription.purchasePending
                  ? null
                  : () => launchUrl(
                      Uri.parse('https://apps.apple.com/account/subscriptions'),
                      mode: LaunchMode.externalApplication,
                    ),
              style: TextButton.styleFrom(foregroundColor: Colors.white70),
              child: const Text('Manage subscription'),
            ),
            TextButton(
              onPressed: close,
              style: TextButton.styleFrom(foregroundColor: Colors.white54),
              child: const Text('Maybe later'),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'After the 3-day trial, your subscription renews automatically at $price per $period unless canceled at least 24 hours before renewal.',
              textAlign: TextAlign.center,
              style: text.labelSmall?.copyWith(
                color: Colors.white38,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () => _showLegal(context, privacy: false),
                  style: TextButton.styleFrom(foregroundColor: Colors.white54),
                  child: const Text('Terms'),
                ),
                TextButton(
                  onPressed: () => _showLegal(context, privacy: true),
                  style: TextButton.styleFrom(foregroundColor: Colors.white54),
                  child: const Text('Privacy'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumFeature extends StatelessWidget {
  const _PremiumFeature({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.citron.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(icon, color: AppColors.citron, size: 22),
        ),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                body,
                style: const TextStyle(color: Colors.white54, height: 1.35),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _PlanOption extends StatelessWidget {
  const _PlanOption({
    required this.label,
    required this.price,
    required this.period,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String price;
  final String period;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final border = selected ? AppColors.citron : Colors.white12;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.citron.withValues(alpha: .14)
              : Colors.white.withValues(alpha: .04),
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: border, width: selected ? 1.5 : 1),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              price,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              period,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

void _showLegal(BuildContext context, {required bool privacy}) {
  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              privacy ? 'Privacy summary' : 'Subscription terms',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              privacy
                  ? 'Halal Lens stores scan history, favorites, and preferences on this device. Store purchases are processed by Google Play or Apple. Product lookups are sent to Open Food Facts.'
                  : 'The 3-day introductory trial is available to eligible new subscribers when configured by the store. The monthly subscription renews automatically unless canceled in your store account at least 24 hours before renewal. You can restore an existing purchase at any time.',
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    ),
  );
}
