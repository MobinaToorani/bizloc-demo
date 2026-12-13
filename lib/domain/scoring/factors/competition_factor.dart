import 'dart:math' as math;

import '../../entities/entities.dart';
import '../score_factor.dart';

/// Market saturation: how many same-type businesses share the area.
///
/// Math: `per10k = competitors / population * 10000`, then
/// `score = 100 * exp(-0.9 * per10k / tolerance)`, where `tolerance` is how
/// many competitors per 10k residents the business type can absorb.
/// Zero competitors scores 100; each extra competitor lowers the score.
class CompetitionFactor extends ScoreFactor {
  const CompetitionFactor();

  @override
  String get id => FactorIds.competition;

  @override
  String get label => 'Business competition';

  @override
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c) {
    final population = math.max(m.population, 1);
    final per10k = m.competitorCount / population * 10000;
    final score = FactorMath.clampScore(
      100 * math.exp(-0.9 * per10k / p.competitionTolerance),
    );
    final n = m.competitorCount;
    return FactorScore(
      score: score,
      explanation:
          '$n competing ${n == 1 ? 'business' : 'businesses'} '
          'within 1 mile (${per10k.toStringAsFixed(1)} per 10k residents; '
          'this business type absorbs about '
          '${p.competitionTolerance.toStringAsFixed(1)}).',
      summary: score >= 60
          ? 'Low competition'
          : (score >= 35 ? 'Moderate competition' : 'High competition'),
    );
  }
}
