/// Helpers for the Open Food Facts tag vocabulary (e.g. `en:france`,
/// `en:e471`, `en:vegetarian`).
abstract final class TagFormat {
  /// Turns `en:e471` into `E471` and `en:france` into `France`.
  static String humanize(String tag) {
    var value = tag;
    final colon = value.indexOf(':');
    if (colon >= 0) value = value.substring(colon + 1);
    value = value.replaceAll('_', ' ').replaceAll('-', ' ').trim();
    if (value.isEmpty) return tag;

    // E-number / additive codes stay uppercase, e.g. e471 -> E471.
    if (RegExp(r'^[a-z]\d{3,4}[a-z]?$', caseSensitive: false).hasMatch(value)) {
      return value.toUpperCase();
    }
    return value
        .split(' ')
        .where((w) => w.isNotEmpty)
        .map((w) => w[0].toUpperCase() + w.substring(1))
        .join(' ');
  }

  static List<String> humanizeAll(Iterable<String> tags) =>
      tags.map(humanize).toList();

  /// Extracts an E-number from an additive tag, if present.
  static String? eNumber(String tag) {
    final match = RegExp(
      r'e\s?-?\s?(\d{3,4}[a-z]?)',
      caseSensitive: false,
    ).firstMatch(tag);
    return match == null ? null : 'E${match.group(1)!.toUpperCase()}';
  }
}
