import '../models/halal_info.dart';
import '../models/halal_status.dart';

/// Result of reading an ingredient panel on-device.
class LabelAnalysis {
  const LabelAnalysis({
    required this.status,
    required this.summary,
    required this.reasons,
    required this.signals,
    required this.rawText,
  });

  final HalalStatus status;
  final String summary;
  final List<HalalReason> reasons;

  /// Ingredient phrases that triggered the verdict.
  final List<String> signals;
  final String rawText;
}

/// Local, explainable read of an ingredient list.
///
/// This mirrors the documented behaviour of the Halal Open Food Facts
/// `halal_status` model - pork and alcohol are haram, unresolved animal-derived
/// ingredients are doubtful, and a clean list is treated as halal *based on the
/// label only*. It never claims certification and its confidence is always
/// reported as label-only.
abstract final class IngredientAnalyzer {
  static const _pork = [
    'pork',
    'pig ',
    'porcine',
    'swine',
    'lard',
    'bacon',
    'ham ',
    'prosciutto',
    'pancetta',
  ];

  static const _alcohol = [
    'alcohol',
    'ethanol',
    'wine',
    'beer',
    'rum',
    'brandy',
    'liqueur',
    'cider',
    'sherry',
    'marsala',
  ];

  static const _uncertain = [
    'gelatine',
    'gelatin',
    'e120',
    'carmine',
    'cochineal',
    'e441',
    'e542',
    'e471',
    'e472',
    'mono- and diglycerides',
    'monoglyceride',
    'diglyceride',
    'rennet',
    'animal fat',
    'animal shortening',
    'shellac',
    'e904',
    'l-cysteine',
    'cysteine',
    'pepsin',
    'trypsin',
    'natural flavouring',
    'natural flavoring',
    'glycerol',
    'emulsifier',
  ];

  static const _halalMarkers = ['halal', 'dhabiha', 'zabiha'];

  static const _englishLabelWords = [
    'ingredients',
    'sugar',
    'salt',
    'water',
    'milk',
    'wheat',
    'flour',
    'oil',
    'acid',
    'flavour',
    'flavor',
    'colour',
    'color',
    'contains',
    'may contain',
  ];

  static LabelAnalysis analyze(String text) {
    final normalised = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final signals = <String>[];
    final reasons = <HalalReason>[];

    final porkHits = _matchAll(normalised, _pork, signals);
    final alcoholHits = _matchAll(normalised, _alcohol, signals);
    final uncertainHits = _matchAll(normalised, _uncertain, signals);
    final halalHits = _matchAll(normalised, _halalMarkers, signals);

    if (porkHits.isNotEmpty) {
      reasons.add(
        HalalReason(
          type: 'pork',
          text: 'Pork-derived ingredient detected: ${porkHits.join(', ')}.',
        ),
      );
    }
    if (alcoholHits.isNotEmpty) {
      reasons.add(
        HalalReason(
          type: 'alcohol',
          text:
              'Alcohol detected in the ingredients: ${alcoholHits.join(', ')}.',
        ),
      );
    }

    if (porkHits.isNotEmpty || alcoholHits.isNotEmpty) {
      return LabelAnalysis(
        status: HalalStatus.haram,
        summary:
            'The ingredient list contains pork or alcohol, which is not halal.',
        reasons: reasons,
        signals: signals,
        rawText: text,
      );
    }

    if (uncertainHits.isNotEmpty && halalHits.isEmpty) {
      reasons.add(
        HalalReason(
          type: 'uncertain-ingredient',
          text:
              'Animal-derived ingredient with unclear source: ${uncertainHits.join(', ')}.',
        ),
      );
      reasons.add(
        const HalalReason(
          type: 'label-needed',
          text:
              'Look for a halal certification mark or a named animal source on the packaging.',
        ),
      );
      return LabelAnalysis(
        status: HalalStatus.doubtful,
        summary:
            'Some ingredients could come from animal sources that are not named on the label.',
        reasons: reasons,
        signals: signals,
        rawText: text,
      );
    }

    final englishHits = _englishLabelWords
        .where((word) => normalised.contains(word))
        .length;
    if (halalHits.isEmpty && englishHits < 2) {
      return LabelAnalysis(
        status: HalalStatus.unknown,
        summary: 'The app could not confirm an English ingredient list.',
        reasons: const [
          HalalReason(
            type: 'label-needed',
            text:
                'Retake the photo using the English ingredient panel, or check '
                'the package certification directly.',
          ),
        ],
        signals: signals,
        rawText: text,
      );
    }

    if (halalHits.isNotEmpty) {
      reasons.add(
        HalalReason(
          type: 'halal-label',
          text:
              'A halal declaration was found on the label: ${halalHits.join(', ')}.',
        ),
      );
    }
    reasons.add(
      const HalalReason(
        type: 'ingredients-ok',
        text: 'No pork or alcohol was found in the ingredient list.',
      ),
    );

    return LabelAnalysis(
      status: HalalStatus.halal,
      summary:
          'Based on the label text you captured, no pork or alcohol was found.',
      reasons: reasons,
      signals: signals,
      rawText: text,
    );
  }

  static List<String> _matchAll(
    String haystack,
    List<String> needles,
    List<String> signals,
  ) {
    final hits = <String>[];
    for (final needle in needles) {
      if (haystack.contains(needle)) {
        hits.add(needle.trim());
        signals.add(needle.trim());
      }
    }
    return hits;
  }
}
