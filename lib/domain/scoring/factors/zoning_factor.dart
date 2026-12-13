import '../../entities/entities.dart';
import '../score_factor.dart';

/// Whether zoning (or land-use rules) allows the business.
///
/// Math: 100 if allowed, 0 if not. It is also a gate: when zoning fails
/// the whole location score is multiplied by [failMultiplier] (0.4), so a
/// great site you cannot legally use never ranks near the top.
class ZoningFactor extends ScoreFactor implements ScoreGate {
  const ZoningFactor();

  static const failMultiplier = 0.4;

  @override
  String get id => FactorIds.zoning;

  @override
  String get label => 'Zoning';

  bool allows(LocationMetrics m, BusinessProfile p) =>
      p.allowedZoning.contains(m.zoning);

  @override
  double gateMultiplier(LocationMetrics m, BusinessProfile p) =>
      allows(m, p) ? 1.0 : failMultiplier;

  @override
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c) {
    final zone = '${m.zoning.label} (${m.zoning.code})';
    if (allows(m, p)) {
      return FactorScore(
        score: 100,
        explanation: '$zone allows a ${p.name.toLowerCase()}.',
        summary: 'Zoning OK',
      );
    }
    return FactorScore(
      score: 0,
      explanation:
          '$zone does not allow a ${p.name.toLowerCase()}. '
          'The overall score is reduced by 60%.',
      summary: 'Zoning conflict',
      warning:
          'Zoning conflict: $zone does not permit a '
          '${p.name.toLowerCase()}. You would need a variance.',
    );
  }
}
