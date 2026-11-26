import 'halal_status.dart';

/// How strictly the app reads an ambiguous (`doubtful`) result.
///
/// This is intentionally presented as a *reading preference*, not as religious
/// authority: the app names the rule set it used and never claims to issue a
/// verdict on the user's behalf.
enum RuleSet {
  general(id: 'general', strictness: Strictness.balanced),
  hanafi(id: 'hanafi', strictness: Strictness.strict),
  shafii(id: 'shafii', strictness: Strictness.balanced),
  maliki(id: 'maliki', strictness: Strictness.balanced),
  hanbali(id: 'hanbali', strictness: Strictness.balanced),
  lenient(id: 'lenient', strictness: Strictness.lenient);

  const RuleSet({required this.id, required this.strictness});

  final String id;
  final Strictness strictness;

  static RuleSet fromId(String? id) => RuleSet.values.firstWhere(
    (r) => r.id == id,
    orElse: () => RuleSet.general,
  );
}

enum Strictness {
  /// Doubtful ingredients are treated as a reason to avoid.
  strict,

  /// Doubtful ingredients require label verification.
  balanced,

  /// Doubtful ingredients are noted but not treated as blockers.
  lenient,
}

/// The practical guidance line shown on a result, derived from the API status
/// combined with the user's rule set.
class RuleGuidance {
  const RuleGuidance({
    required this.headline,
    required this.detail,
    required this.tone,
  });

  final String headline;
  final String detail;
  final GuidanceTone tone;

  static RuleGuidance forStatus(HalalStatus status, RuleSet ruleSet) {
    switch (status) {
      case HalalStatus.halal:
        return const RuleGuidance(
          headline: 'No pork or alcohol detected in the ingredient list',
          detail:
              'Basis: declared ingredients and labels. Always confirm the packaging, as recipes change.',
          tone: GuidanceTone.positive,
        );
      case HalalStatus.doubtful:
        switch (ruleSet.strictness) {
          case Strictness.strict:
            return RuleGuidance(
              headline: 'Treat as avoid under ${ruleSet.id} reading',
              detail:
                  'The flagged ingredients have no confirmed halal source. In a strict reading, avoid until the source is verified.',
              tone: GuidanceTone.caution,
            );
          case Strictness.balanced:
            return const RuleGuidance(
              headline: 'Verify the label before deciding',
              detail:
                  'Check the packaging for a halal certification mark or a named animal source for the flagged ingredients.',
              tone: GuidanceTone.caution,
            );
          case Strictness.lenient:
            return const RuleGuidance(
              headline: 'Probably acceptable - verify if you can',
              detail:
                  'No pork or alcohol was listed, but some ingredient sources are unclear.',
              tone: GuidanceTone.neutral,
            );
        }
      case HalalStatus.haram:
        return const RuleGuidance(
          headline: 'Pork or alcohol appears in the ingredient list',
          detail:
              'This is based on the declared ingredients or an explicit non-halal label.',
          tone: GuidanceTone.negative,
        );
      case HalalStatus.unknown:
        return const RuleGuidance(
          headline: 'No ingredient list available yet',
          detail:
              'A halal status cannot be inferred from missing data. Scan the ingredient panel to analyse the label yourself.',
          tone: GuidanceTone.neutral,
        );
    }
  }
}

enum GuidanceTone { positive, caution, negative, neutral }
