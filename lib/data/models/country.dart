/// A country profile: the region context shown on results and used to filter
/// search by `countries_tags`.
class Country {
  const Country({
    required this.code,
    required this.name,
    required this.tag,
    this.flag,
  });

  /// ISO 3166-1 alpha-2 code, e.g. `PK`.
  final String code;

  /// English display name.
  final String name;

  /// Open Food Facts tag, e.g. `en:pakistan`.
  final String tag;

  final String? flag;

  static const Country unknown = Country(
    code: 'ZZ',
    name: 'Any country',
    tag: '',
    flag: '🌍',
  );

  static const List<Country> all = [
    unknown,
    Country(code: 'PK', name: 'Pakistan', tag: 'en:pakistan', flag: '🇵🇰'),
    Country(
      code: 'SA',
      name: 'Saudi Arabia',
      tag: 'en:saudi-arabia',
      flag: '🇸🇦',
    ),
    Country(
      code: 'AE',
      name: 'United Arab Emirates',
      tag: 'en:united-arab-emirates',
      flag: '🇦🇪',
    ),
    Country(
      code: 'GB',
      name: 'United Kingdom',
      tag: 'en:united-kingdom',
      flag: '🇬🇧',
    ),
    Country(
      code: 'US',
      name: 'United States',
      tag: 'en:united-states',
      flag: '🇺🇸',
    ),
    Country(code: 'FR', name: 'France', tag: 'en:france', flag: '🇫🇷'),
    Country(code: 'DE', name: 'Germany', tag: 'en:germany', flag: '🇩🇪'),
    Country(code: 'MY', name: 'Malaysia', tag: 'en:malaysia', flag: '🇲🇾'),
    Country(code: 'ID', name: 'Indonesia', tag: 'en:indonesia', flag: '🇮🇩'),
    Country(code: 'TR', name: 'Türkiye', tag: 'en:turkey', flag: '🇹🇷'),
    Country(code: 'IN', name: 'India', tag: 'en:india', flag: '🇮🇳'),
    Country(code: 'BD', name: 'Bangladesh', tag: 'en:bangladesh', flag: '🇧🇩'),
    Country(code: 'EG', name: 'Egypt', tag: 'en:egypt', flag: '🇪🇬'),
    Country(
      code: 'ZA',
      name: 'South Africa',
      tag: 'en:south-africa',
      flag: '🇿🇦',
    ),
  ];

  static Country fromCode(String? code) =>
      all.firstWhere((c) => c.code == code, orElse: () => unknown);
}
