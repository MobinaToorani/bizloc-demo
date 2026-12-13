import '../../entities/entities.dart';
import '../score_factor.dart';
import 'format.dart';

/// Population density and foot traffic.
///
/// Math: `d = ln(density / idealDensity)`,
/// `densityFit = 100 * exp(-d^2 / (2 * 0.6^2))`, then
/// `score = 0.6 * densityFit + 0.4 * footTrafficIndex`.
/// Density is compared on a log scale, so half or double the ideal is
/// penalized equally.
class DensityTrafficFactor extends ScoreFactor {
  const DensityTrafficFactor();

  static const sigma = 0.6;

  @override
  String get id => FactorIds.densityTraffic;

  @override
  String get label => 'Density & foot traffic';

  @override
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c) {
    final d = FactorMath.safeLn(m.densityPerSqMi / p.idealDensity);
    final densityFit = 100 * FactorMath.gaussian(d, sigma);
    final traffic = m.footTrafficIndex.clamp(0, 100).toDouble();
    final score = FactorMath.clampScore(0.6 * densityFit + 0.4 * traffic);

    final density = Fmt.thousands(m.densityPerSqMi.round());
    final ideal = Fmt.thousands(p.idealDensity.round());
    final trafficWord = traffic >= 70
        ? 'busy'
        : traffic >= 45
        ? 'moderate'
        : 'light';
    return FactorScore(
      score: score,
      explanation:
          '$density residents per sq mi (ideal about $ideal) '
          'with $trafficWord foot traffic (${traffic.round()}/100).',
      summary: score >= 60 ? 'Good foot traffic' : 'Low foot traffic',
    );
  }
}
