import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../state/providers.dart';

class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  final _pages = PageController();
  var _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_page < 2) {
      await _pages.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
      return;
    }
    await ref.read(preferencesProvider.notifier).completeOnboarding();
    if (mounted) context.go(Routes.premium);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final compact = MediaQuery.sizeOf(context).height < 700;

    return Scaffold(
      backgroundColor: AppColors.onyx,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
          child: Column(
            children: [
              Row(
                children: [
                  const _BrandDot(),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'HALAL LENS',
                    style: text.labelMedium?.copyWith(
                      color: Colors.white,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_page + 1} / 3',
                    style: text.labelMedium?.copyWith(color: Colors.white54),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (value) => setState(() => _page = value),
                  children: [
                    _WelcomePage(
                      eyebrow: 'SHOP WITH CLARITY',
                      title: 'Know what’s\ninside.',
                      body:
                          'Scan packaged food and understand the ingredient list before it reaches your basket.',
                      visual: _IconVisual(compact: compact),
                    ),
                    const _WelcomePage(
                      eyebrow: 'ONE CLEAR ANSWER',
                      title: 'Evidence, not\nguesswork.',
                      body:
                          'See the product, English ingredients, and the exact reason behind every result.',
                      visual: _ResultPreview(),
                    ),
                    const _WelcomePage(
                      eyebrow: 'YOUR SHOPPING COMPANION',
                      title: 'Built for the\nreal aisle.',
                      body:
                          'Save products, keep scan history private, and check labels when database information is incomplete.',
                      visual: _BenefitList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: List.generate(
                  3,
                  (index) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: index == _page ? 28 : 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 7),
                    decoration: BoxDecoration(
                      color: index == _page ? AppColors.citron : Colors.white24,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _next,
                  child: Text(switch (_page) {
                    0 => 'Get started',
                    1 => 'Continue',
                    _ => 'See membership',
                  }),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Ingredient guidance only — always confirm the package and certification.',
                textAlign: TextAlign.center,
                style: text.labelSmall?.copyWith(
                  color: Colors.white38,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.visual,
  });

  final String eyebrow;
  final String title;
  final String body;
  final Widget visual;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.md),
          visual,
          const SizedBox(height: AppSpacing.xxl),
          Text(
            eyebrow,
            style: text.labelSmall?.copyWith(
              color: AppColors.citron,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: text.displaySmall?.copyWith(
              color: Colors.white,
              fontSize: 43,
              height: .98,
              letterSpacing: -1.8,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            body,
            style: text.bodyLarge?.copyWith(
              color: Colors.white60,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _IconVisual extends StatelessWidget {
  const _IconVisual({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 190.0 : 238.0;
    return Center(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(52),
          boxShadow: [
            BoxShadow(
              color: AppColors.citron.withValues(alpha: .12),
              blurRadius: 48,
              spreadRadius: 4,
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Image.asset(
          'assets/brand/app_icon_premium.png',
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}

class _ResultPreview extends StatelessWidget {
  const _ResultPreview();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.xl),
    decoration: BoxDecoration(
      color: const Color(0xFF1A1C1A),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: Colors.white10),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.citron,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: const Icon(Icons.check_rounded, color: AppColors.onyx),
            ),
            const SizedBox(width: AppSpacing.lg),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No flagged ingredients',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Based on the recorded English label',
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xl),
        const _PreviewRow(label: 'Product', value: 'Milk chocolate'),
        const _PreviewRow(label: 'Ingredients', value: 'English label found'),
        const _PreviewRow(label: 'Evidence', value: '3 checks complete'),
      ],
    ),
  );
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
    child: Row(
      children: [
        Text(label, style: const TextStyle(color: Colors.white38)),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(color: Colors.white70),
          ),
        ),
      ],
    ),
  );
}

class _BenefitList extends StatelessWidget {
  const _BenefitList();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpacing.xl),
    decoration: BoxDecoration(
      color: AppColors.citron,
      borderRadius: BorderRadius.circular(28),
    ),
    child: const Column(
      children: [
        _Benefit(
          icon: Icons.qr_code_scanner_rounded,
          text: 'Fast barcode scan',
        ),
        _Benefit(icon: Icons.translate_rounded, text: 'English-only details'),
        _Benefit(icon: Icons.favorite_border_rounded, text: 'Saved products'),
        _Benefit(
          icon: Icons.lock_outline_rounded,
          text: 'Private on-device history',
        ),
      ],
    ),
  );
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
    child: Row(
      children: [
        Icon(icon, color: AppColors.onyx),
        const SizedBox(width: AppSpacing.lg),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: AppColors.onyx,
              fontWeight: FontWeight.w600,
              fontSize: 16,
            ),
          ),
        ),
      ],
    ),
  );
}

class _BrandDot extends StatelessWidget {
  const _BrandDot();

  @override
  Widget build(BuildContext context) => Container(
    width: 10,
    height: 10,
    decoration: const BoxDecoration(
      color: AppColors.citron,
      shape: BoxShape.circle,
    ),
  );
}
