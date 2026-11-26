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

/// S10 - Explore.
///
/// Education sits beside the library, never in front of scanning: an additive
/// search up top, then what the community is scanning, then short guides.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final query = _search.text.trim();
    final matches = AdditiveLibrary.search(query);

    return Scaffold(
      appBar: AppBar(title: const Text('Explore')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          0,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        children: [
          TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search an E-number or ingredient',
              prefixIcon: Icon(Icons.search, color: c.muted),
              suffixIcon: query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: 'Clear',
                      onPressed: () {
                        _search.clear();
                        setState(() {});
                      },
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          if (query.isNotEmpty) ...[
            if (matches.isEmpty)
              EmptyState(
                icon: Icons.science_outlined,
                title: 'Not in the offline library',
                message:
                    'The library covers the additives that most often affect a '
                    'halal decision. You can still look up products that carry it.',
                action: FilledButton(
                  onPressed: () => context.push(Routes.additiveFor(query)),
                  child: const Text('Look it up anyway'),
                ),
              )
            else ...[
              SectionHeading(
                title:
                    '${matches.length} matching additive${matches.length == 1 ? '' : 's'}',
              ),
              for (final additive in matches)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _AdditiveRow(additive: additive),
                ),
            ],
          ] else ...[
            const _StatsCard(),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeading(title: 'Check these first'),
            for (final additive
                in AdditiveLibrary.all
                    .where((a) => a.status != HalalStatus.halal)
                    .take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _AdditiveRow(additive: additive),
              ),
            const SizedBox(height: AppSpacing.lg),
            TextButton.icon(
              onPressed: () => setState(() => _search.text = 'E'),
              icon: const Icon(Icons.list_alt, size: 18),
              label: const Text('Browse the full additive library'),
            ),
            const SizedBox(height: AppSpacing.lg),
            const _RecentProducts(),
            const SizedBox(height: AppSpacing.xl),
            const SectionHeading(title: 'Guides'),
            const SectionCard(
              child: Column(
                children: [
                  _Guide(
                    title: 'Gelatine, rennet and E471',
                    body:
                        'These are the ingredients behind most Mushbooh results. '
                        'They are not automatically haram - the problem is that the '
                        'label rarely names the animal or plant source, so the '
                        'decision moves to the packaging and its certification mark.',
                  ),
                  Divider(height: AppSpacing.xl),
                  _Guide(
                    title: 'Alcohol in flavourings',
                    body:
                        'Small amounts of ethanol appear in extracts and flavourings. '
                        'It is usually declared in the ingredient list as alcohol, '
                        'ethanol or by naming the spirit. If it is absent from the '
                        'list, the app will not flag it.',
                  ),
                  Divider(height: AppSpacing.xl),
                  _Guide(
                    title: 'Why the same brand can differ by country',
                    body:
                        'Recipes and certification are set per market. A product '
                        'that carries a halal mark in one country may be made to a '
                        'different recipe elsewhere, so the region setting on your '
                        'result matters.',
                  ),
                  Divider(height: AppSpacing.xl),
                  _Guide(
                    title: 'What "needs review" means',
                    body:
                        'It is a statement about the evidence, not about the product. '
                        'The database could not resolve an ingredient, or two sources '
                        'disagree. The app will not collapse that into a green or red '
                        'verdict for you.',
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'Additive notes are a general reference, not a certification. '
              'Product data comes from Halal Open Food Facts (ODbL).',
              style: text.labelMedium?.copyWith(color: c.muted, height: 1.4),
            ),
          ],
        ],
      ),
    );
  }
}

class _AdditiveRow extends StatelessWidget {
  const _AdditiveRow({required this.additive});

  final Additive additive;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    return TapScale(
      onTap: () => context.push(Routes.additiveFor(additive.code)),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: c.border),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: additive.status.softColor(c),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Center(
                child: Text(
                  additive.code,
                  style: text.labelMedium?.copyWith(
                    color: additive.status.color(c),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    additive.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    additive.category,
                    style: text.labelMedium?.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            StatusBadge(status: additive.status, dense: true),
          ],
        ),
      ),
    );
  }
}

class _StatsCard extends ConsumerWidget {
  const _StatsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final stats = ref.watch(statsProvider);

    return SectionCard(
      title: 'The community database',
      child: stats.when(
        loading: () => const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: LinearProgressIndicator(minHeight: 3),
        ),
        error: (_, _) => Text(
          'Live figures are unavailable right now. Additive notes below still work offline.',
          style: text.bodyMedium?.copyWith(color: c.muted),
        ),
        data: (json) {
          final entries = _numericEntries(json).take(4).toList();
          if (entries.isEmpty) {
            return Text(
              'No figures reported at the moment.',
              style: text.bodyMedium?.copyWith(color: c.muted),
            );
          }
          return Wrap(
            spacing: AppSpacing.xl,
            runSpacing: AppSpacing.lg,
            children: [
              for (final entry in entries)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _formatNumber(entry.value),
                      style: text.headlineSmall?.copyWith(color: c.action),
                    ),
                    Text(
                      _humaniseKey(entry.key),
                      style: text.labelMedium?.copyWith(color: c.muted),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RecentProducts extends ConsumerWidget {
  const _RecentProducts();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentProductsProvider);

    return recent.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (products) {
        if (products.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeading(title: 'Recently updated in the database'),
            for (final product in products.take(4))
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: ProductRow(
                  product: product,
                  onTap: () => context.push(Routes.productFor(product.barcode)),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Guide extends StatefulWidget {
  const _Guide({required this.title, required this.body});

  final String title;
  final String body;

  @override
  State<_Guide> createState() => _GuideState();
}

class _GuideState extends State<_Guide> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () => setState(() => _open = !_open),
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
            child: Row(
              children: [
                Expanded(child: Text(widget.title, style: text.titleMedium)),
                AnimatedRotation(
                  turns: _open ? 0.5 : 0,
                  duration: const Duration(milliseconds: 180),
                  child: Icon(Icons.expand_more, color: c.muted),
                ),
              ],
            ),
          ),
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 200),
          crossFadeState: _open
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          firstChild: Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Text(
              widget.body,
              style: text.bodyMedium?.copyWith(color: c.inkSoft, height: 1.5),
            ),
          ),
          secondChild: const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Stats helpers - the endpoint's shape is not guaranteed, so read defensively
// ---------------------------------------------------------------------------

List<MapEntry<String, num>> _numericEntries(Map<String, dynamic> json) {
  final entries = <MapEntry<String, num>>[];
  void visit(Map<String, dynamic> map) {
    for (final entry in map.entries) {
      final value = entry.value;
      if (value is num) {
        entries.add(MapEntry(entry.key, value));
      } else if (value is Map<String, dynamic>) {
        visit(value);
      }
    }
  }

  visit(json);
  entries.sort((a, b) => b.value.compareTo(a.value));
  return entries;
}

String _humaniseKey(String key) {
  final spaced = key.replaceAll('_', ' ').replaceAll('-', ' ');
  return spaced
      .split(' ')
      .where((w) => w.isNotEmpty)
      .map((w) => w[0].toUpperCase() + w.substring(1))
      .join(' ');
}

String _formatNumber(num value) {
  if (value >= 1000000) {
    return '${(value / 1000000).toStringAsFixed(1)}M';
  }
  if (value >= 1000) {
    return '${(value / 1000).toStringAsFixed(1)}k';
  }
  if (value is double) return value.toStringAsFixed(1);
  return '$value';
}
