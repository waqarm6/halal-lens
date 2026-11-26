import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../data/api/halal_api_client.dart';
import '../data/local/local_store.dart';
import '../data/models/app_preferences.dart';
import '../data/models/country.dart';
import '../data/models/halal_status.dart';
import '../data/models/history_entry.dart';
import '../data/models/product.dart';
import '../data/models/report_submission.dart';
import '../data/models/rule_set.dart';
import '../data/models/search_page.dart';

/// Overridden in `main()` once shared preferences have loaded.
final localStoreProvider = Provider<LocalStore>(
  (ref) => throw UnimplementedError('localStoreProvider must be overridden'),
);

final apiClientProvider = Provider<HalalApiClient>((ref) {
  final client = HalalApiClient();
  ref.onDispose(client.dispose);
  return client;
});

// ---------------------------------------------------------------------------
// Preferences
// ---------------------------------------------------------------------------

class PreferencesController extends Notifier<AppPreferences> {
  @override
  AppPreferences build() => ref.read(localStoreProvider).loadPreferences();

  Future<void> _persist(AppPreferences next) async {
    state = next;
    await ref.read(localStoreProvider).savePreferences(next);
  }

  Future<void> setCountry(Country country) =>
      _persist(state.copyWith(country: country));

  Future<void> setRuleSet(RuleSet ruleSet) =>
      _persist(state.copyWith(ruleSet: ruleSet));

  Future<void> setThemeMode(ThemeMode mode) =>
      _persist(state.copyWith(themeMode: mode));

  Future<void> setNotifications(bool enabled) =>
      _persist(state.copyWith(notificationsEnabled: enabled));

  Future<void> completeOnboarding() =>
      _persist(state.copyWith(onboardingComplete: true));

  Future<void> setPremiumUnlocked(bool value) =>
      _persist(state.copyWith(premiumUnlocked: value));
}

final preferencesProvider =
    NotifierProvider<PreferencesController, AppPreferences>(
      PreferencesController.new,
    );

final themeModeProvider = Provider<ThemeMode>(
  (ref) => ref.watch(preferencesProvider.select((p) => p.themeMode)),
);

// ---------------------------------------------------------------------------
// History and saved products
// ---------------------------------------------------------------------------

class HistoryController extends Notifier<List<HistoryEntry>> {
  @override
  List<HistoryEntry> build() => ref.read(localStoreProvider).loadHistory();

  Future<void> _persist(List<HistoryEntry> next) async {
    state = next;
    await ref.read(localStoreProvider).saveHistory(next);
  }

  /// Records a scan, de-duplicating by barcode and preserving any note the
  /// user already added.
  Future<void> record(Product product) async {
    final existingIndex = state.indexWhere(
      (e) => e.product.barcode == product.barcode,
    );
    final entry = HistoryEntry(product: product, scannedAt: DateTime.now());

    final next = [...state];
    if (existingIndex >= 0) {
      final previous = next.removeAt(existingIndex);
      next.insert(
        0,
        entry.copyWith(saved: previous.saved, note: previous.note),
      );
    } else {
      next.insert(0, entry);
    }
    await _persist(next);
  }

  Future<void> toggleSaved(String barcode) async {
    final next = state
        .map(
          (e) => e.product.barcode == barcode ? e.copyWith(saved: !e.saved) : e,
        )
        .toList();
    await _persist(next);
  }

  Future<void> setNote(String barcode, String? note) async {
    final next = state
        .map((e) => e.product.barcode == barcode ? e.copyWith(note: note) : e)
        .toList();
    await _persist(next);
  }

  Future<void> remove(String barcode) async {
    await _persist(state.where((e) => e.product.barcode != barcode).toList());
  }

  Future<void> clear() => _persist(const []);
}

final historyProvider = NotifierProvider<HistoryController, List<HistoryEntry>>(
  HistoryController.new,
);

/// Convenience selector for a single product's saved flag.
final isSavedProvider = Provider.family<bool, String>(
  (ref, barcode) => ref.watch(
    historyProvider.select(
      (entries) => entries.any((e) => e.product.barcode == barcode && e.saved),
    ),
  ),
);

// ---------------------------------------------------------------------------
// Queued community reports
// ---------------------------------------------------------------------------

class ReportsController extends Notifier<List<ReportSubmission>> {
  @override
  List<ReportSubmission> build() => ref.read(localStoreProvider).loadReports();

  Future<void> submit(ReportSubmission report) async {
    final next = [report, ...state];
    state = next;
    await ref.read(localStoreProvider).saveReports(next);
  }

  Future<void> clear() async {
    state = const [];
    await ref.read(localStoreProvider).saveReports(const []);
  }
}

final reportsProvider =
    NotifierProvider<ReportsController, List<ReportSubmission>>(
      ReportsController.new,
    );

// ---------------------------------------------------------------------------
// Product lookups
// ---------------------------------------------------------------------------

/// Full record lookup used by the analysing screen and the result screen.
final productProvider = FutureProvider.autoDispose.family<Product?, String>(
  (ref, barcode) => ref.watch(apiClientProvider).fetchProduct(barcode),
);

/// Barcode resolution with the "not found" outcome modelled explicitly.
final barcodeLookupProvider = FutureProvider.autoDispose
    .family<LookupResult, String>(
      (ref, barcode) => ref.watch(apiClientProvider).lookupBarcode(barcode),
    );

// ---------------------------------------------------------------------------
// Search
// ---------------------------------------------------------------------------

class SearchState {
  const SearchState({
    this.query = '',
    this.products = const [],
    this.status = SearchStatus.idle,
    this.error,
    this.page = 1,
    this.pageCount = 1,
    this.count = 0,
    this.statusFilter,
  });

  final String query;
  final List<Product> products;
  final SearchStatus status;
  final String? error;
  final int page;
  final int pageCount;
  final int count;
  final HalalStatus? statusFilter;

  bool get hasMore => page < pageCount;
  bool get isEmptyResult => status == SearchStatus.loaded && products.isEmpty;

  SearchState copyWith({
    String? query,
    List<Product>? products,
    SearchStatus? status,
    String? error,
    int? page,
    int? pageCount,
    int? count,
    HalalStatus? statusFilter,
    bool clearStatusFilter = false,
  }) {
    return SearchState(
      query: query ?? this.query,
      products: products ?? this.products,
      status: status ?? this.status,
      error: error,
      page: page ?? this.page,
      pageCount: pageCount ?? this.pageCount,
      count: count ?? this.count,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
    );
  }
}

enum SearchStatus { idle, loading, loadingMore, loaded, error }

class SearchController extends Notifier<SearchState> {
  @override
  SearchState build() => const SearchState();

  String get _countryTag => ref.read(preferencesProvider).country.tag;

  Future<void> submit(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      state = const SearchState();
      return;
    }
    state = SearchState(query: trimmed, status: SearchStatus.loading);
    await _run(page: 1, append: false);
  }

  Future<void> setStatusFilter(HalalStatus? status) async {
    state = state.copyWith(
      statusFilter: status,
      clearStatusFilter: status == null,
    );
    if (state.query.isEmpty) return;
    state = state.copyWith(status: SearchStatus.loading);
    await _run(page: 1, append: false);
  }

  Future<void> loadMore() async {
    if (!state.hasMore || state.status == SearchStatus.loadingMore) return;
    state = state.copyWith(status: SearchStatus.loadingMore);
    await _run(page: state.page + 1, append: true);
  }

  Future<void> _run({required int page, required bool append}) async {
    try {
      final result = await ref
          .read(apiClientProvider)
          .search(
            query: state.query,
            page: page,
            halalStatus: state.statusFilter,
            countriesTag: _countryTag,
          );
      state = state.copyWith(
        products: append
            ? [...state.products, ...result.products]
            : result.products,
        status: SearchStatus.loaded,
        page: result.page,
        pageCount: result.pageCount,
        count: result.count,
      );
    } on ApiException catch (e) {
      state = state.copyWith(status: SearchStatus.error, error: e.message);
    }
  }

  void reset() => state = const SearchState();
}

final searchProvider = NotifierProvider<SearchController, SearchState>(
  SearchController.new,
);

// ---------------------------------------------------------------------------
// Explore content
// ---------------------------------------------------------------------------

final statsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(apiClientProvider).stats(),
);

final recentProductsProvider = FutureProvider.autoDispose<List<Product>>(
  (ref) => ref.watch(apiClientProvider).recentProducts(limit: 10),
);

/// Products that carry a particular additive, used by the additive library.
final additiveProductsProvider = FutureProvider.autoDispose
    .family<List<Product>, String>((ref, additive) async {
      final page = await ref
          .watch(apiClientProvider)
          .search(query: additive, pageSize: 12);
      return page.products;
    });

// ---------------------------------------------------------------------------
// Premium subscription
// ---------------------------------------------------------------------------

const premiumWeeklyProductId = 'halal_lens_premium_weekly';
const premiumMonthlyProductId = 'halal_lens_premium_monthly';
const premiumYearlyProductId = 'halal_lens_premium_yearly';

const premiumProductIds = {
  premiumWeeklyProductId,
  premiumMonthlyProductId,
  premiumYearlyProductId,
};

/// Fallbacks shown before StoreKit returns localized product prices.
/// App Store Connect remains the source of truth for the actual charge.
const premiumFallbackPrices = {
  premiumWeeklyProductId: r'$4.00',
  premiumMonthlyProductId: r'$19.00',
  premiumYearlyProductId: r'$30.00',
};

String premiumPeriodLabel(String productId) => switch (productId) {
  premiumWeeklyProductId => 'week',
  premiumYearlyProductId => 'year',
  _ => 'month',
};

class SubscriptionState {
  const SubscriptionState({
    this.loading = true,
    this.storeAvailable = false,
    this.purchasePending = false,
    this.products = const {},
    this.selectedProductId = premiumMonthlyProductId,
    this.error,
  });

  final bool loading;
  final bool storeAvailable;
  final bool purchasePending;
  final Map<String, ProductDetails> products;
  final String selectedProductId;
  final String? error;

  ProductDetails? get product => products[selectedProductId];

  SubscriptionState copyWith({
    bool? loading,
    bool? storeAvailable,
    bool? purchasePending,
    Map<String, ProductDetails>? products,
    String? selectedProductId,
    String? error,
    bool clearError = false,
  }) {
    return SubscriptionState(
      loading: loading ?? this.loading,
      storeAvailable: storeAvailable ?? this.storeAvailable,
      purchasePending: purchasePending ?? this.purchasePending,
      products: products ?? this.products,
      selectedProductId: selectedProductId ?? this.selectedProductId,
      error: clearError ? null : (error ?? this.error),
    );
  }

  SubscriptionState selectProduct(String productId) => copyWith(
    selectedProductId: premiumProductIds.contains(productId)
        ? productId
        : selectedProductId,
  );
}

class SubscriptionController extends Notifier<SubscriptionState> {
  late final InAppPurchase _store;
  StreamSubscription<List<PurchaseDetails>>? _purchaseSubscription;

  @override
  SubscriptionState build() {
    _store = InAppPurchase.instance;
    _purchaseSubscription = _store.purchaseStream.listen(
      _handlePurchases,
      onError: (Object error) {
        state = state.copyWith(
          loading: false,
          purchasePending: false,
          error: 'The store could not complete that request.',
        );
      },
    );
    ref.onDispose(() => _purchaseSubscription?.cancel());
    Future<void>.microtask(_loadProduct);
    return const SubscriptionState();
  }

  Future<void> _loadProduct() async {
    try {
      final available = await _store.isAvailable();
      if (!available) {
        state = const SubscriptionState(
          loading: false,
          error: 'Subscriptions are unavailable on this device.',
        );
        return;
      }

      final response = await _store.queryProductDetails(premiumProductIds);
      if (response.error != null || response.productDetails.isEmpty) {
        state = const SubscriptionState(
          loading: false,
          storeAvailable: true,
          error: 'The premium plan is not configured in the store yet.',
        );
        return;
      }

      final products = {
        for (final product in response.productDetails) product.id: product,
      };
      state = SubscriptionState(
        loading: false,
        storeAvailable: true,
        products: products,
      );
    } catch (_) {
      state = const SubscriptionState(
        loading: false,
        error: 'Subscriptions are unavailable on this device.',
      );
    }
  }

  Future<void> startTrial() async {
    final product = state.product;
    if (product == null || state.purchasePending) return;
    state = state.copyWith(purchasePending: true, clearError: true);
    final started = await _store.buyNonConsumable(
      purchaseParam: PurchaseParam(productDetails: product),
    );
    if (!started) {
      state = state.copyWith(
        purchasePending: false,
        error: 'The purchase sheet could not be opened.',
      );
    }
  }

  void selectProduct(String productId) {
    state = state.selectProduct(productId);
  }

  Future<void> restorePurchases() async {
    state = state.copyWith(purchasePending: true, clearError: true);
    await _store.restorePurchases();
    state = state.copyWith(purchasePending: false);
  }

  Future<void> _handlePurchases(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      if (!premiumProductIds.contains(purchase.productID)) continue;

      if (purchase.status == PurchaseStatus.pending) {
        state = state.copyWith(purchasePending: true, clearError: true);
      } else if (purchase.status == PurchaseStatus.error) {
        state = state.copyWith(
          purchasePending: false,
          error: purchase.error?.message ?? 'The purchase was not completed.',
        );
      } else if (purchase.status == PurchaseStatus.canceled) {
        state = state.copyWith(purchasePending: false);
      } else if (purchase.status == PurchaseStatus.purchased ||
          purchase.status == PurchaseStatus.restored) {
        // Before production, send verificationData to a trusted backend and
        // grant entitlement only after the store receipt is verified there.
        await ref.read(preferencesProvider.notifier).setPremiumUnlocked(true);
        state = state.copyWith(purchasePending: false, clearError: true);
      }

      if (purchase.pendingCompletePurchase) {
        await _store.completePurchase(purchase);
      }
    }
  }
}

final subscriptionProvider =
    NotifierProvider<SubscriptionController, SubscriptionState>(
      SubscriptionController.new,
    );
