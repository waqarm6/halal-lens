import 'product.dart';

/// One page of full-text search results.
class SearchPage {
  const SearchPage({
    required this.products,
    this.count = 0,
    this.page = 1,
    this.pageSize = 24,
    this.pageCount = 1,
    this.barcodeMatch,
  });

  final List<Product> products;
  final int count;
  final int page;
  final int pageSize;
  final int pageCount;

  /// Set by the API when the query was an exact barcode match.
  final String? barcodeMatch;

  bool get isEmpty => products.isEmpty;

  factory SearchPage.fromApi(Map<String, dynamic> json) {
    return SearchPage(
      products: ((json['products'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(Product.fromApi)
          .toList(),
      count: (json['count'] as int?) ?? 0,
      page: (json['page'] as int?) ?? 1,
      pageSize: (json['page_size'] as int?) ?? 24,
      pageCount: (json['page_count'] as int?) ?? 1,
      barcodeMatch: json['barcode_match'] as String?,
    );
  }
}

/// Result of a barcode lookup. "Not found" is a valid, first-class state.
sealed class LookupResult {
  const LookupResult();
}

class LookupFound extends LookupResult {
  const LookupFound(this.product);
  final Product product;
}

class LookupNotFound extends LookupResult {
  const LookupNotFound(this.barcode);
  final String barcode;
}
