import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/history_entry.dart';
import '../../shared/widgets/product_widgets.dart';
import '../../shared/widgets/status_widgets.dart';
import '../../shared/widgets/surface_widgets.dart';
import '../../state/providers.dart';

/// S09 - History.
///
/// Repeat utility: searchable, filterable, and every row can be saved or
/// removed without leaving the list.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _search = TextEditingController();
  bool _savedOnly = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<HistoryEntry> _filter(List<HistoryEntry> entries) {
    final query = _search.text.trim().toLowerCase();
    return entries.where((entry) {
      if (_savedOnly && !entry.saved) return false;
      if (query.isEmpty) return true;
      final product = entry.product;
      return product.name.toLowerCase().contains(query) ||
          (product.brand ?? '').toLowerCase().contains(query) ||
          product.barcode.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = Theme.of(context).textTheme;
    final entries = ref.watch(historyProvider);
    final visible = _filter(entries);
    final hasFilters = _savedOnly || _search.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Your scans'),
        actions: [
          if (entries.isNotEmpty)
            PopupMenuButton<String>(
              tooltip: 'History options',
              onSelected: (value) async {
                if (value == 'clear') {
                  final confirmed = await _confirmClear();
                  if (confirmed) {
                    await ref.read(historyProvider.notifier).clear();
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'clear', child: Text('Clear all history')),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.sm,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Search your scans',
                prefixIcon: Icon(Icons.search, color: c.muted),
                suffixIcon: _search.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Clear search',
                        onPressed: () {
                          _search.clear();
                          setState(() {});
                        },
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: !_savedOnly,
                  onSelected: (_) => setState(() => _savedOnly = false),
                  showCheckmark: false,
                  selectedColor: c.softAction,
                  labelStyle: text.labelMedium?.copyWith(
                    color: !_savedOnly ? c.action : c.inkSoft,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                ChoiceChip(
                  label: const Text('Saved'),
                  selected: _savedOnly,
                  onSelected: (_) => setState(() => _savedOnly = true),
                  showCheckmark: false,
                  selectedColor: c.softAction,
                  labelStyle: text.labelMedium?.copyWith(
                    color: _savedOnly ? c.action : c.inkSoft,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: entries.isEmpty
                ? EmptyState(
                    icon: Icons.history,
                    title: 'No scans yet',
                    message: 'Your scans will appear here.',
                    action: FilledButton.icon(
                      onPressed: () => context.go(Routes.scan),
                      icon: const Icon(Icons.qr_code_scanner_outlined),
                      label: const Text('Scan a product'),
                    ),
                  )
                : visible.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_outlined,
                    title: hasFilters ? 'Nothing matched' : 'No scans yet',
                    message: hasFilters
                        ? 'Try a different search or switch back to all scans.'
                        : 'Your scans will appear here.',
                    action: hasFilters
                        ? OutlinedButton(
                            onPressed: () {
                              _search.clear();
                              setState(() => _savedOnly = false);
                            },
                            child: const Text('Clear filters'),
                          )
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      0,
                      AppSpacing.xl,
                      AppSpacing.xxl,
                    ),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (context, index) =>
                        _HistoryTile(entry: visible[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Future<bool> _confirmClear() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear all history?'),
        content: const Text(
          'This removes every scan and saved product from this device. '
          'Suggestions and preferences are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _HistoryTile extends ConsumerWidget {
  const _HistoryTile({required this.entry});

  final HistoryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final notifier = ref.read(historyProvider.notifier);
    final product = entry.product;

    return Dismissible(
      key: ValueKey(product.barcode),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: AppSpacing.lg),
        decoration: BoxDecoration(
          color: c.softHarm,
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Icon(Icons.delete_outline, color: c.harm),
      ),
      onDismissed: (_) async {
        await notifier.remove(product.barcode);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Removed ${product.name} from history')),
        );
      },
      child: ProductRow(
        product: product,
        subtitleOverride: _relativeTime(entry.scannedAt),
        onTap: () => context.push(Routes.productFor(product.barcode)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            StatusBadge(status: product.status, dense: true),
            const SizedBox(width: AppSpacing.xs),
            IconButton(
              onPressed: () => notifier.toggleSaved(product.barcode),
              tooltip: entry.saved ? 'Remove from saved' : 'Save product',
              icon: Icon(
                entry.saved ? Icons.bookmark : Icons.bookmark_border_outlined,
                color: entry.saved ? c.action : c.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _relativeTime(DateTime time) {
  final now = DateTime.now();
  final difference = now.difference(time);
  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
  if (difference.inHours < 24) return '${difference.inHours}h ago';
  if (difference.inDays < 7) return '${difference.inDays}d ago';
  return DateFormat('d MMM yyyy').format(time);
}
