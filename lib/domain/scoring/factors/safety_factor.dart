import '../../entities/entities.dart';
import '../score_factor.dart';

/// Area safety.
///
/// Math: `score = 100 - crimeIndex`, where the crime index runs from 0
/// (safest in the metro) to 100 (highest crime).
class SafetyFactor extends ScoreFactor {
  const SafetyFactor();

  @override
  String get id => FactorIds.safety;

  @override
  String get label => 'Safety';

  @override
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c) {
    final score = FactorMath.clampScore(100 - m.crimeIndex);
    final crime = m.crimeIndex.round();
    final String reading;
    if (crime < 30) {
      reading = 'well below the metro average';
    } else if (crime < 55) {
      reading = 'around the metro average';
    } else {
      reading = 'above the metro average';
    }
    return FactorScore(
      score: score,
      explanation: 'Crime index $crime/100, $reading.',
      summary: score >= 55 ? 'Safe area' : 'Higher crime',
    );
  }
}
