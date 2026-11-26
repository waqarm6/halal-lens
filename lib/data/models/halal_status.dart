/// The four-state halal decision model described in blueprint section 8.
///
/// [unknown] is treated as a first-class state: absence of evidence is never
/// inferred as halal.
enum HalalStatus {
  halal('halal'),
  doubtful('doubtful'),
  haram('haram'),
  unknown('unknown');

  const HalalStatus(this.apiValue);

  final String apiValue;

  static HalalStatus fromApi(String? value) {
    return switch (value) {
      'halal' => HalalStatus.halal,
      'haram' => HalalStatus.haram,
      'doubtful' => HalalStatus.doubtful,
      _ => HalalStatus.unknown,
    };
  }

  /// True when the API has enough data to make a statement at all.
  bool get hasVerdict => this != HalalStatus.unknown;
}
