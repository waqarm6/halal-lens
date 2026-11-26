import '../../core/utils/tag_format.dart';
import 'halal_info.dart';
import 'halal_status.dart';

/// A packaged food product as returned by the Halal Open Food Facts API.
///
/// The same class is used for full product records and for lighter search
/// results, so every field beyond [barcode] is optional.
class Product {
  const Product({
    required this.barcode,
    required this.name,
    this.brand,
    this.quantity,
    this.genericName,
    this.imageUrl,
    this.imageSmallUrl,
    this.imageIngredientsUrl,
    this.ingredientsText,
    this.additivesTags = const [],
    this.allergensTags = const [],
    this.labelsTags = const [],
    this.countriesTags = const [],
    this.categoriesTags = const [],
    this.status = HalalStatus.unknown,
    this.halal,
    this.lastModified,
    this.uniqueScans,
  });

  final String barcode;
  final String name;
  final String? brand;
  final String? quantity;
  final String? genericName;
  final String? imageUrl;
  final String? imageSmallUrl;
  final String? imageIngredientsUrl;
  final String? ingredientsText;
  final List<String> additivesTags;
  final List<String> allergensTags;
  final List<String> labelsTags;
  final List<String> countriesTags;
  final List<String> categoriesTags;
  final HalalStatus status;
  final HalalInfo? halal;
  final DateTime? lastModified;
  final int? uniqueScans;

  /// Ingredient phrases split out of the comma-separated label text.
  List<String> get ingredients {
    final text = ingredientsText?.trim() ?? '';
    if (text.isEmpty) return const [];
    return text
        .split(RegExp(r'[,;•\n]'))
        .map((e) => e.trim().replaceAll(RegExp(r'\.$'), ''))
        .where((e) => e.isNotEmpty)
        .toList();
  }

  /// Additives rendered as display labels, e.g. `E471`.
  List<String> get additiveLabels =>
      additivesTags.map(TagFormat.humanize).toList();

  /// Ingredient names the analyser flagged as uncertain (gelatine, E120, ...).
  List<String> get flaggedIngredients => halal?.ingredientSignals ?? const [];

  bool get hasIngredients => ingredients.isNotEmpty;

  Product copyWith({HalalStatus? status, HalalInfo? halal}) {
    return Product(
      barcode: barcode,
      name: name,
      brand: brand,
      quantity: quantity,
      genericName: genericName,
      imageUrl: imageUrl,
      imageSmallUrl: imageSmallUrl,
      imageIngredientsUrl: imageIngredientsUrl,
      ingredientsText: ingredientsText,
      additivesTags: additivesTags,
      allergensTags: allergensTags,
      labelsTags: labelsTags,
      countriesTags: countriesTags,
      categoriesTags: categoriesTags,
      status: status ?? this.status,
      halal: halal ?? this.halal,
      lastModified: lastModified,
      uniqueScans: uniqueScans,
    );
  }

  factory Product.fromApi(Map<String, dynamic> json) {
    final barcode = (json['code'] as String?) ?? '';
    final brand = _firstNonEmpty([json['brands']]);
    final name = _englishText(json, 'product_name');
    final ingredientImage = _selectedEnglishImage(json, 'ingredients');
    final defaultIngredients = _firstNonEmpty([json['ingredients_text']]);

    return Product(
      barcode: barcode,
      name: name.isNotEmpty
          ? name
          : brand.isNotEmpty
          ? '$brand product'
          : 'Product $barcode',
      brand: brand,
      quantity: _firstNonEmpty([json['quantity']]),
      genericName: _englishText(json, 'generic_name'),
      imageUrl: _firstNonEmpty([
        _selectedEnglishImage(json, 'front'),
        json['image_front_url'],
        json['image_url'],
      ]),
      imageSmallUrl: _firstNonEmpty([
        _selectedEnglishImage(json, 'front', size: 'small'),
        json['image_front_small_url'],
        json['image_small_url'],
        json['image_front_url'],
      ]),
      imageIngredientsUrl: _firstNonEmpty([
        ingredientImage,
        if (_isEnglishImageUrl(json['image_ingredients_url']))
          json['image_ingredients_url'],
      ]),
      // Keep the UI consistently English. If an English ingredient panel is
      // unavailable, the result explains that instead of dumping unrelated
      // foreign-language database text into the screen.
      ingredientsText: _firstNonEmpty([
        json['ingredients_text_en'],
        if (_looksLikeEnglishIngredients(defaultIngredients))
          defaultIngredients,
      ]),
      additivesTags: _stringList(json['additives_tags']),
      allergensTags: _englishTags(json['allergens_tags']),
      labelsTags: _englishTags(json['labels_tags']),
      countriesTags: _englishTags(json['countries_tags']),
      categoriesTags: _englishTags(json['categories_tags']),
      status: HalalStatus.fromApi(json['halal_status'] as String?),
      halal: HalalInfo.fromApi(json['halal']),
      lastModified: _epochSeconds(json['last_modified_t']),
      uniqueScans: json['unique_scans_n'] is int
          ? json['unique_scans_n'] as int
          : null,
    );
  }

  static String _firstNonEmpty(
    List<Object?> candidates, {
    String fallback = '',
  }) {
    for (final c in candidates) {
      if (c is String && c.trim().isNotEmpty) return c.trim();
    }
    return fallback;
  }

  static List<String> _stringList(Object? raw) =>
      ((raw as List?) ?? const []).whereType<String>().toList();

  static String _englishText(Map<String, dynamic> json, String field) {
    final english = _firstNonEmpty([json['${field}_en']]);
    if (english.isNotEmpty) return english;
    return json['lang'] == 'en' ? _firstNonEmpty([json[field]]) : '';
  }

  static List<String> _englishTags(Object? raw) =>
      _stringList(raw).where((tag) => tag.startsWith('en:')).toList();

  static String _selectedEnglishImage(
    Map<String, dynamic> json,
    String type, {
    String size = 'display',
  }) {
    final selected = json['selected_images'];
    if (selected is! Map) return '';
    final typeMap = selected[type];
    if (typeMap is! Map) return '';
    final sizeMap = typeMap[size];
    if (sizeMap is! Map) return '';
    return _firstNonEmpty([sizeMap['en']]);
  }

  static bool _isEnglishImageUrl(Object? raw) {
    if (raw is! String || raw.isEmpty) return false;
    return RegExp(r'ingredients_en[.]', caseSensitive: false).hasMatch(raw);
  }

  static bool _looksLikeEnglishIngredients(String text) {
    if (text.isEmpty) return false;
    const words = {
      'ingredients',
      'sugar',
      'salt',
      'water',
      'milk',
      'wheat',
      'flour',
      'oil',
      'palm',
      'cocoa',
      'butter',
      'syrup',
      'starch',
      'powder',
      'flavour',
      'flavor',
      'contains',
      'egg',
      'soy',
    };
    final tokens = RegExp(
      r'[a-z]+',
    ).allMatches(text.toLowerCase()).map((match) => match.group(0)).toSet();
    return words.where(tokens.contains).length >= 2;
  }

  static DateTime? _epochSeconds(Object? raw) {
    if (raw is int && raw > 0) {
      return DateTime.fromMillisecondsSinceEpoch(raw * 1000);
    }
    return null;
  }

  /// Lightweight serialisation for the local history cache.
  Map<String, dynamic> toCacheJson() => {
    'code': barcode,
    'name': name,
    'brand': brand,
    'quantity': quantity,
    'image': imageSmallUrl,
    'imageFront': imageUrl,
    'imageIngredients': imageIngredientsUrl,
    'ingredients': ingredientsText,
    'additives': additivesTags,
    'allergens': allergensTags,
    'status': status.apiValue,
    'modified': lastModified?.millisecondsSinceEpoch,
  };

  factory Product.fromCacheJson(Map<String, dynamic> json) {
    return Product(
      barcode: (json['code'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Unnamed product',
      brand: json['brand'] as String?,
      quantity: json['quantity'] as String?,
      imageUrl: (json['imageFront'] as String?) ?? json['image'] as String?,
      imageSmallUrl: json['image'] as String?,
      imageIngredientsUrl: json['imageIngredients'] as String?,
      ingredientsText: json['ingredients'] as String?,
      additivesTags: _stringList(json['additives']),
      allergensTags: _stringList(json['allergens']),
      status: HalalStatus.fromApi(json['status'] as String?),
      lastModified: json['modified'] is int
          ? DateTime.fromMillisecondsSinceEpoch(json['modified'] as int)
          : null,
    );
  }
}
