import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../analysis/ingredient_analyzer.dart';
import '../models/halal_info.dart';
import '../models/halal_status.dart';
import '../models/product.dart';
import '../models/search_page.dart';

/// Raised for any non-successful API interaction.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode, this.retryAfter});

  final String message;
  final int? statusCode;
  final Duration? retryAfter;

  bool get isNetworkIssue => statusCode == null;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Read-only client for the Open Food Facts public JSON API.
///
/// Docs: https://openfoodfacts.github.io/openfoodfacts-server/api/
/// The API asks clients to cache responses and identify the application,
/// responses, so this client keeps a small in-memory LRU of product records
/// and search pages.
class HalalApiClient {
  HalalApiClient({http.Client? httpClient, String? baseUrl})
    : _http = httpClient ?? http.Client(),
      _base = Uri.parse(baseUrl ?? defaultBaseUrl);

  static const String defaultBaseUrl = 'https://world.openfoodfacts.org';

  /// Compact field list for list views - keeps search payloads small.
  static const String _searchFields =
      'code,product_name_en,product_name,brands,quantity,'
      'image_front_small_url,image_front_url,image_ingredients_url,'
      'ingredients_text_en,ingredients_text,additives_tags,allergens_tags,'
      'labels_tags,countries_tags,categories_tags,last_modified_t,unique_scans_n';

  final http.Client _http;
  final Uri _base;

  static const int _maxCacheEntries = 80;
  final Map<String, _CacheEntry> _cache = {};

  Uri _uri(String path, [Map<String, String>? query]) =>
      _base.replace(path: path, queryParameters: query);

  /// Full-text search. Passing a barcode in [query] returns that product
  /// directly and sets `barcode_match` on the response.
  Future<SearchPage> search({
    required String query,
    int page = 1,
    int pageSize = 24,
    String sortBy = 'unique_scans_n',
    bool prefix = false,
    bool? isHalal,
    bool? isExcluded,
    HalalStatus? halalStatus,
    String? countriesTag,
    String? labelsTag,
    String? categoriesTag,
  }) async {
    final params = <String, String>{
      'search_terms': query,
      'search_simple': '1',
      'action': 'process',
      'json': '1',
      'page': '$page',
      'page_size': '${pageSize.clamp(1, 100)}',
      'sort_by': sortBy,
      'lc': 'en',
      'fields': _searchFields,
    };
    var tagIndex = 0;
    void addTag(String type, String? value) {
      if (value == null || value.isEmpty) return;
      params['tagtype_$tagIndex'] = type;
      params['tag_contains_$tagIndex'] = 'contains';
      params['tag_$tagIndex'] = value.replaceFirst('en:', '');
      tagIndex++;
    }

    addTag('countries', countriesTag);
    addTag('labels', labelsTag);
    addTag('categories', categoriesTag);

    final key = 'search:${Uri(queryParameters: params).query}';
    final cached = _readCache<SearchPage>(key);
    if (cached != null) return cached;

    final json = await _getJson(_uri('/cgi/search.pl', params));
    final rawResult = SearchPage.fromApi(json);
    final analyzed = rawResult.products.map(_withLocalAnalysis).where((
      product,
    ) {
      if (halalStatus != null && halalStatus.hasVerdict) {
        return product.status == halalStatus;
      }
      if (isHalal == true) return product.status == HalalStatus.halal;
      if (isExcluded == true) return product.status == HalalStatus.haram;
      return true;
    }).toList();
    final result = SearchPage(
      products: analyzed,
      count: rawResult.count,
      page: rawResult.page,
      pageSize: rawResult.pageSize,
      pageCount: rawResult.pageCount,
      barcodeMatch: rawResult.barcodeMatch,
    );
    _writeCache(key, result);
    return result;
  }

  /// Full product record including the detailed `halal` breakdown.
  Future<Product?> fetchProduct(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return null;

    final key = 'product:$code';
    final cached = _readCache<Product>(key);
    if (cached != null) return cached;

    try {
      final json = await _getJson(
        _uri('/api/v2/product/$code.json', {
          'lc': 'en',
          'fields': _searchFields,
        }),
      );
      final raw = json['product'];
      if (json['status'] == 0 || raw is! Map<String, dynamic>) return null;
      final product = _withLocalAnalysis(Product.fromApi(raw));
      _writeCache(key, product);
      return product;
    } on ApiException catch (e) {
      // A 404 means "we do not have this barcode yet" - a valid outcome.
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }

  /// Resolves a barcode through the documented `barcode_match` behaviour,
  /// falling back to the product endpoint.
  Future<LookupResult> lookupBarcode(String barcode) async {
    final code = barcode.trim();
    if (code.isEmpty) return LookupNotFound(code);

    final product = await fetchProduct(code);
    if (product != null && product.name.isNotEmpty) return LookupFound(product);

    final page = await search(query: code, pageSize: 1);
    if (page.products.isNotEmpty) return LookupFound(page.products.first);
    return LookupNotFound(code);
  }

  /// Key figures are not exposed by the upstream public API.
  Future<Map<String, dynamic>> stats() async {
    return const {};
  }

  /// Facet values such as `countries`, `labels`, `categories`, `contributors`.
  Future<List<String>> facet(String type, {int limit = 30}) async {
    final json = await _getJson(_uri('/facets/$type.json'));
    final items =
        (json['items'] as List?) ?? (json['facets'] as List?) ?? const [];
    return items
        .whereType<Map<String, dynamic>>()
        .map((e) => (e['name'] ?? e['id'] ?? '') as String)
        .where((e) => e.isNotEmpty)
        .take(limit)
        .toList();
  }

  /// Most-scanned products in the community database.
  Future<List<Product>> topProducts({int limit = 12}) =>
      _productList(limit, sortBy: 'unique_scans_n');

  /// Recently modified products.
  Future<List<Product>> recentProducts({int limit = 12}) =>
      _productList(limit, sortBy: 'last_modified_t');

  Future<List<Product>> _productList(
    int limit, {
    required String sortBy,
  }) async {
    final json = await _getJson(
      _uri('/api/v2/search', {
        'page_size': '${limit.clamp(1, 50)}',
        'fields': _searchFields,
        'sort_by': sortBy,
      }),
    );
    final raw = json['products'];
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(Product.fromApi)
          .map(_withLocalAnalysis)
          .toList();
    }
    return const [];
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    http.Response response;
    try {
      response = await _http
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
              'User-Agent': 'HalalLens/1.0 (waqarm66@users.noreply.github.com)',
            },
          )
          .timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException('The request timed out. Check your connection.');
    } catch (e) {
      throw ApiException('Could not reach the halal database. $e');
    }

    if (response.statusCode == 503) {
      final retry = int.tryParse(response.headers['retry-after'] ?? '');
      throw ApiException(
        'The database is busy recalculating figures.',
        statusCode: 503,
        retryAfter: retry == null ? null : Duration(seconds: retry),
      );
    }
    if (response.statusCode == 429) {
      throw ApiException(
        'Too many requests. Please slow down.',
        statusCode: 429,
        retryAfter: const Duration(seconds: 2),
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'The database returned an unexpected response.',
        statusCode: response.statusCode,
      );
    }

    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map<String, dynamic>) return decoded;
      throw ApiException('Unexpected response shape from the database.');
    } on FormatException {
      throw ApiException('The database response could not be read.');
    }
  }

  T? _readCache<T>(String key) {
    final entry = _cache[key];
    if (entry == null) return null;
    if (DateTime.now().difference(entry.storedAt) > const Duration(hours: 6)) {
      _cache.remove(key);
      return null;
    }
    return entry.value as T;
  }

  void _writeCache(String key, Object value) {
    if (_cache.length >= _maxCacheEntries) {
      _cache.remove(_cache.keys.first);
    }
    _cache[key] = _CacheEntry(value, DateTime.now());
  }

  Product _withLocalAnalysis(Product product) {
    if (product.status.hasVerdict || product.ingredientsText == null) {
      return product;
    }

    final labels = product.labelsTags.join(' ');
    final analysis = IngredientAnalyzer.analyze(
      '${product.ingredientsText!} $labels',
    );
    final halalLabels = product.labelsTags
        .where((label) => label.toLowerCase().contains('halal'))
        .toList();
    return product.copyWith(
      status: analysis.status,
      halal: HalalInfo(
        status: analysis.status,
        label: analysis.status.apiValue,
        summary: analysis.summary,
        reasons: analysis.reasons,
        halalLabels: halalLabels,
        ingredientSignals: analysis.signals,
        verifiedCertification: halalLabels.isNotEmpty,
      ),
    );
  }

  void dispose() => _http.close();
}

class _CacheEntry {
  _CacheEntry(this.value, this.storedAt);

  final Object value;
  final DateTime storedAt;
}
