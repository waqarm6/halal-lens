import 'halal_status.dart';

/// A single machine-generated justification returned by the API.
///
/// Known [type] values include `ingredients-ok`, `alcohol`, `pork`,
/// `uncertain-ingredient`, `conflicting-labels` and `no-ingredients`.
class HalalReason {
  const HalalReason({required this.type, required this.text});

  final String type;
  final String text;

  factory HalalReason.fromApi(Map<String, dynamic> json) {
    return HalalReason(
      type: (json['type'] as String?) ?? 'info',
      text: (json['text'] as String?) ?? '',
    );
  }

  /// True when the reason points at something a shopper must resolve.
  bool get isCaution => const {
    'uncertain-ingredient',
    'conflicting-labels',
    'alcohol',
    'pork',
  }.contains(type);
}

/// The detailed `halal` object returned on a product record.
class HalalInfo {
  const HalalInfo({
    required this.status,
    this.label,
    this.summary,
    this.reasons = const [],
    this.halalLabels = const [],
    this.exclusionLabels = const [],
    this.ingredientSignals = const [],
    this.verifiedCertification = false,
  });

  final HalalStatus status;

  /// Short human label, e.g. "Halal".
  final String? label;

  /// One-sentence plain-language summary.
  final String? summary;

  final List<HalalReason> reasons;

  /// Declared halal certification labels detected on the product.
  final List<String> halalLabels;

  /// Conflicting labels (e.g. a declared non-halal or alcohol label).
  final List<String> exclusionLabels;

  /// Ingredient names the analyser could not resolve confidently.
  final List<String> ingredientSignals;

  final bool verifiedCertification;

  static HalalInfo? fromApi(Object? raw) {
    if (raw is! Map<String, dynamic>) return null;
    return HalalInfo(
      status: HalalStatus.fromApi(raw['status'] as String?),
      label: raw['label'] as String?,
      summary: raw['summary'] as String?,
      reasons: ((raw['reasons'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(HalalReason.fromApi)
          .toList(),
      halalLabels: _stringList(raw['halal_labels']),
      exclusionLabels: _stringList(raw['exclusion_labels']),
      ingredientSignals: _stringList(raw['ingredient_signals']),
      verifiedCertification: raw['verified_certification'] == true,
    );
  }

  static List<String> _stringList(Object? raw) =>
      ((raw as List?) ?? const []).whereType<String>().toList();
}
