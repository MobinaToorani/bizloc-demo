import '../../entities/entities.dart';
import '../score_factor.dart';

/// Opportunity left by weak incumbents, from competitor Google ratings.
///
/// Math: `score = (4.8 - averageRating) / 1.8 * 100`, clamped to 0..100.
/// An average of 4.8 stars or more scores 0 (customers are well served);
/// 3.0 stars or less scores 100. With no competitors the score is 85.
class CompetitorQualityFactor extends ScoreFactor {
  const CompetitorQualityFactor();

  static const noCompetitorScore = 85.0;

  @override
  String get id => FactorIds.competitorQuality;

  @override
  String get label => 'Competitor ratings';

  @override
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c) {
    final avg = m.averageCompetitorRating;
    if (avg == null) {
      return const FactorScore(
        score: noCompetitorScore,
        explanation:
            'No direct competitors nearby, so there are no '
            'incumbents with loyal customers to win over.',
        summary: 'No incumbents',
      );
    }
    final score = FactorMath.clampScore((4.8 - avg) / 1.8 * 100);
    final String reading;
    if (avg >= 4.5) {
      reading = 'customers are already well served';
    } else if (avg >= 4.0) {
      reading = 'a well-run newcomer can still stand out';
    } else {
      reading = 'customers are under-served, an opening for you';
    }
    return FactorScore(
      score: score,
      explanation:
          'Nearby competitors average ${avg.toStringAsFixed(1)} '
          'stars: $reading.',
      summary: score >= 60 ? 'Weak incumbents' : 'Strong incumbents',
    );
  }
}
