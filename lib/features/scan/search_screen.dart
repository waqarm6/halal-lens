import 'package:flutter/material.dart' hide SearchController;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/product_widgets.dart';
import '../../shared/widgets/surface_widgets.dart';
import '../../state/providers.dart';

/// Manual search. The search surface is never blank: popular and recent
/// products fill the empty state so there is always a way forward.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialQuery ?? '',
  );
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    if ((widget.initialQuery ?? '').isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => ref.read(searchProvider.notifier).submit(widget.initialQuery!),
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(searchProvider.notifier).loadMore();
    }
  }

  void _submit(String value) {
    FocusScope.of(context).unfocus();
    ref.read(searchProvider.notifier).submit(value);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final state = ref.watch(searchProvider);
    final controller = ref.read(searchProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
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
              controller: _controller,
              autofocus: widget.initialQuery == null,
              textInputAction: TextInputAction.search,
              onSubmitted: _submit,
              decoration: InputDecoration(
                hintText: 'Search by name or barcode',
                prefixIcon: Icon(Icons.search, color: c.muted),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        tooltip: 'Clear',
                        onPressed: () {
                          _controller.clear();
                          controller.reset();
                        },
                      ),
              ),
            ),
          ),
          Expanded(child: _buildBody(context, state, controller)),
        ],
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SearchState state,
    SearchController controller,
  ) {
    if (state.status == SearchStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (state.status == SearchStatus.error) {
      return EmptyState(
        icon: Icons.cloud_off_outlined,
        title: 'Could not search',
        message: state.error ?? 'Check your connection and try again.',
        action: FilledButton(
          onPressed: () => controller.submit(state.query),
          child: const Text('Try again'),
        ),
      );
    }
    if (state.status == SearchStatus.idle) {
      return const EmptyState(
        icon: Icons.search_rounded,
        title: 'Find a product',
        message: 'Enter an English product name, brand, or barcode.',
      );
    }
    if (state.products.isEmpty) {
      return EmptyState(
        icon: Icons.search_off_outlined,
        title: 'No products matched',
        message:
            'Nothing in the database matches "${state.query}". Try fewer words, '
            'or scan the ingredient panel instead.',
        action: FilledButton(
          onPressed: () => context.push(Routes.ingredientCapture),
          child: const Text('Scan the label'),
        ),
      );
    }

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl,
        0,
        AppSpacing.xl,
        AppSpacing.xxl,
      ),
      itemCount: state.products.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: Text(
              '${state.count} result${state.count == 1 ? '' : 's'}',
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: context.colors.muted),
            ),
          );
        }
        final product = state.products[index - 1];
        return ProductRow(
          product: product,
          onTap: () => context.push(Routes.productFor(product.barcode)),
        );
      },
    );
  }
}
