import '../models/halal_status.dart';

/// A curated, offline additive/ingredient reference.
///
/// Kept deliberately short and progressive: the app shows the status and a one
/// line reason, with the fuller explanation behind a tap.
class Additive {
  const Additive({
    required this.code,
    required this.name,
    required this.category,
    required this.status,
    required this.note,
    this.origin,
    this.aliases = const [],
  });

  /// Display code, e.g. `E471`. Non-E items use a descriptive key.
  final String code;

  /// Common name, e.g. "Mono- and diglycerides of fatty acids".
  final String name;

  final String category;

  /// Typical halal status when the source is not declared.
  final HalalStatus status;

  final String note;

  /// Where the ingredient usually comes from.
  final String? origin;

  final List<String> aliases;

  bool matches(String query) {
    final q = query.toLowerCase().trim();
    if (q.isEmpty) return true;
    return code.toLowerCase().contains(q) ||
        name.toLowerCase().contains(q) ||
        aliases.any((a) => a.contains(q));
  }
}

abstract final class AdditiveLibrary {
  static const List<Additive> all = [
    Additive(
      code: 'E120',
      name: 'Cochineal / Carminic acid',
      category: 'Colour',
      status: HalalStatus.doubtful,
      origin: 'Insects',
      note:
          'A red colour from crushed insects. Many scholars consider insect-derived colour permissible, others do not - the disagreement is the reason it is flagged.',
      aliases: ['carmine', 'cochineal', 'carminic acid'],
    ),
    Additive(
      code: 'E441',
      name: 'Gelatine',
      category: 'Thickener',
      status: HalalStatus.doubtful,
      origin: 'Pork or beef collagen',
      note:
          'Unless the label says halal or names a beef source, gelatine may be pork-derived and is treated as doubtful.',
      aliases: ['gelatin', 'gelatine'],
    ),
    Additive(
      code: 'E471',
      name: 'Mono- and diglycerides of fatty acids',
      category: 'Emulsifier',
      status: HalalStatus.doubtful,
      origin: 'Plant or animal fat',
      note:
          'Can be made from vegetable oil or animal fat. Only unclear when the source is not declared.',
      aliases: ['monoglycerides', 'diglycerides', 'mono- and diglycerides'],
    ),
    Additive(
      code: 'E472',
      name: 'Esters of mono- and diglycerides',
      category: 'Emulsifier',
      status: HalalStatus.doubtful,
      origin: 'Plant or animal fat',
      note: 'Same source ambiguity as E471.',
    ),
    Additive(
      code: 'E542',
      name: 'Bone phosphate',
      category: 'Anti-caking agent',
      status: HalalStatus.doubtful,
      origin: 'Animal bones',
      note:
          'Derived from animal bone, usually porcine. Avoid unless a halal source is confirmed.',
    ),
    Additive(
      code: 'E904',
      name: 'Shellac',
      category: 'Glazing agent',
      status: HalalStatus.doubtful,
      origin: 'Insect secretion',
      note:
          'A resin secreted by the lac insect. Subject to the same insect-source discussion as E120.',
    ),
    Additive(
      code: 'E920',
      name: 'L-cysteine',
      category: 'Flour treatment',
      status: HalalStatus.doubtful,
      origin: 'Hair, feathers or duck feathers; sometimes synthetic',
      note:
          'Used in some breads and bagels. Animal-derived versions are not halal; synthetic versions are fine.',
      aliases: ['l-cysteine', 'cysteine'],
    ),
    Additive(
      code: 'E1105',
      name: 'Lysozyme',
      category: 'Preservative',
      status: HalalStatus.doubtful,
      origin: 'Egg white',
      note:
          'Usually egg-derived, so acceptable for most diets unless egg is excluded.',
    ),
    Additive(
      code: 'E322',
      name: 'Lecithin',
      category: 'Emulsifier',
      status: HalalStatus.halal,
      origin: 'Usually soy or sunflower',
      note:
          'Normally plant-derived. Only a concern if the label names animal fat.',
    ),
    Additive(
      code: 'E100',
      name: 'Curcumin',
      category: 'Colour',
      status: HalalStatus.halal,
      origin: 'Turmeric',
      note: 'Plant-derived.',
    ),
    Additive(
      code: 'E150',
      name: 'Caramel colour',
      category: 'Colour',
      status: HalalStatus.halal,
      origin: 'Sugar',
      note:
          'Plant-derived. Some caramel colours are made with ammonia compounds, which are not a halal issue.',
    ),
    Additive(
      code: 'E296',
      name: 'Malic acid',
      category: 'Acidity regulator',
      status: HalalStatus.halal,
      origin: 'Fruit or synthetic',
      note: 'No animal origin.',
    ),
    Additive(
      code: 'E330',
      name: 'Citric acid',
      category: 'Acidity regulator',
      status: HalalStatus.halal,
      origin: 'Fermentation',
      note: 'Commercially produced by fermentation of carbohydrates.',
    ),
    Additive(
      code: 'E406',
      name: 'Agar',
      category: 'Thickener',
      status: HalalStatus.halal,
      origin: 'Seaweed',
      note: 'A common vegetarian substitute for gelatine.',
    ),
    Additive(
      code: 'E440',
      name: 'Pectin',
      category: 'Thickener',
      status: HalalStatus.halal,
      origin: 'Fruit',
      note: 'Plant-derived.',
    ),
    Additive(
      code: 'E422',
      name: 'Glycerol / Glycerine',
      category: 'Humectant',
      status: HalalStatus.doubtful,
      origin: 'Plant or animal fat',
      note:
          'Often plant-derived, but animal tallow versions exist. Soy or rapeseed based glycerol is common.',
      aliases: ['glycerol', 'glycerine', 'glycerin'],
    ),
    Additive(
      code: 'E920x',
      name: 'Rennet',
      category: 'Coagulant',
      status: HalalStatus.doubtful,
      origin: 'Calf stomach; microbial or vegetable alternatives',
      note:
          'Animal rennet comes from the calf stomach lining. Microbial and vegetable rennet are alternatives used in halal cheeses.',
      aliases: ['rennet', 'animal rennet'],
    ),
    Additive(
      code: 'E1510',
      name: 'Ethanol',
      category: 'Solvent',
      status: HalalStatus.haram,
      origin: 'Fermentation',
      note:
          'Present in some flavourings and extracts such as vanilla extract. Considered khamr by most scholars.',
      aliases: ['ethanol', 'alcohol'],
    ),
    Additive(
      code: 'E153',
      name: 'Vegetable carbon',
      category: 'Colour',
      status: HalalStatus.doubtful,
      origin: 'Charcoal; sometimes bone char',
      note: 'When produced from bone char the source must be checked.',
    ),
    Additive(
      code: 'E631',
      name: 'Disodium inosinate',
      category: 'Flavour enhancer',
      status: HalalStatus.doubtful,
      origin: 'Meat or fish; often synthesised',
      note:
          'May be extracted from meat. Modern commercial production is usually fermentation-based.',
    ),
    Additive(
      code: 'E627',
      name: 'Disodium guanylate',
      category: 'Flavour enhancer',
      status: HalalStatus.doubtful,
      origin: 'Fish or yeast extract',
      note: 'Often paired with E631 in savoury snacks.',
    ),
    Additive(
      code: 'E621',
      name: 'Monosodium glutamate',
      category: 'Flavour enhancer',
      status: HalalStatus.halal,
      origin: 'Fermentation',
      note: 'Produced by fermentation of starch, sugar cane or molasses.',
    ),
    Additive(
      code: 'E901',
      name: 'Beeswax',
      category: 'Glazing agent',
      status: HalalStatus.halal,
      origin: 'Bees',
      note: 'Widely accepted as permissible.',
    ),
    Additive(
      code: 'E570',
      name: 'Fatty acids',
      category: 'Glazing agent',
      status: HalalStatus.doubtful,
      origin: 'Plant or animal fat',
      note: 'Source depends on the manufacturer.',
    ),
  ];

  static List<Additive> search(String query) =>
      all.where((a) => a.matches(query)).toList();

  static Additive? byCode(String code) {
    final normalised = code.toLowerCase().trim();
    for (final a in all) {
      if (a.code.toLowerCase() == normalised) return a;
    }
    return null;
  }
}
