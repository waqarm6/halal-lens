import 'product.dart';

/// An entry in the local history / saved list.
class HistoryEntry {
  const HistoryEntry({
    required this.product,
    required this.scannedAt,
    this.saved = false,
    this.note,
  });

  final Product product;
  final DateTime scannedAt;
  final bool saved;
  final String? note;

  HistoryEntry copyWith({bool? saved, String? note}) => HistoryEntry(
    product: product,
    scannedAt: scannedAt,
    saved: saved ?? this.saved,
    note: note ?? this.note,
  );

  Map<String, dynamic> toJson() => {
    'product': product.toCacheJson(),
    'scannedAt': scannedAt.millisecondsSinceEpoch,
    'saved': saved,
    'note': note,
  };

  factory HistoryEntry.fromJson(Map<String, dynamic> json) {
    return HistoryEntry(
      product: Product.fromCacheJson(
        (json['product'] as Map?)?.cast<String, dynamic>() ?? const {},
      ),
      scannedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['scannedAt'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
      ),
      saved: json['saved'] == true,
      note: json['note'] as String?,
    );
  }
}
