import '../entities/entities.dart';
import 'factors/factors.dart';
import 'score_factor.dart';
import 'survival/survival_estimator.dart';

/// Combines factor scores into one rating, applies gates and ranks.
///
/// `overall = sum(w_i * s_i) / sum(w_i)`, then multiplied by each gate's
/// multiplier (zoning: 0.4 on failure).
///
/// Weights start from [BusinessProfile.defaultWeights]; user overrides,
/// keyed by factor id, replace individual defaults.
class LocationScorer {
  LocationScorer({
    required this.survivalEstimator,
    List<ScoreFactor>? factors,
  }) : factors = List.unmodifiable(factors ?? ScoreFactors.all);

  final List<ScoreFactor> factors;
  final SurvivalEstimator survivalEstimator;

  /// Raw (un-normalized) weight per factor: override, then profile default,
  /// then 1.0. Negative values are treated as 0.
  Map<String, double> effectiveWeights(
    BusinessProfile profile, [
    Map<String, double> overrides = const {},
  ]) {
    return {
      for (final f in factors)
        f.id: (overrides[f.id] ?? profile.defaultWeights[f.id] ?? 1.0)
            .clamp(0, double.infinity)
            .toDouble(),
    };
  }

  /// Weights scaled to sum to 1. If every weight is 0, all factors count
  /// equally.
  Map<String, double> normalizedWeights(
    BusinessProfile profile, [
    Map<String, double> overrides = const {},
  ]) {
    final raw = effectiveWeights(profile, overrides);
    final total = raw.values.fold<double>(0, (s, w) => s + w);
    if (total <= 0) {
      return {for (final id in raw.keys) id: 1 / raw.length};
    }
    return {for (final e in raw.entries) e.key: e.value / total};
  }

  /// Scores one location.
  ScoredLocation score(
    CandidateLocation location,
    BusinessProfile profile,
    ScoringContext context, {
    Map<String, double> weightOverrides = const {},
  }) {
    final weights = normalizedWeights(profile, weightOverrides);
    final m = location.metrics;

    final results = <FactorResult>[];
    final warnings = <String>[];
    var gate = 1.0;

    for (final factor in factors) {
      final fs = factor.evaluate(m, profile, context);
      results.add(
        FactorResult(
          factorId: factor.id,
          label: factor.label,
          score: fs.score,
          weight: weights[factor.id]!,
          explanation: fs.explanation,
          summary: fs.summary,
        ),
      );
      if (fs.warning != null) warnings.add(fs.warning!);
      if (factor is ScoreGate) {
        gate *= (factor as ScoreGate).gateMultiplier(m, profile);
      }
    }

    final weighted = results.fold<double>(0, (s, r) => s + r.contribution);
    final overall = (weighted * gate).clamp(0, 100).toDouble();

    return ScoredLocation(
      location: location,
      overall: overall,
      factors: List.unmodifiable(results),
      warnings: List.unmodifiable(warnings),
      gateMultiplier: gate,
      survival: survivalEstimator.estimate(
        overallScore: overall,
        baseline: profile.baselineSurvival,
        factors: results,
        gateMultiplier: gate,
      ),
    );
  }

  /// Scores every location and sorts best first. Ties break on id so the
  /// order is stable.
  List<ScoredLocation> rank(
    Iterable<CandidateLocation> locations,
    BusinessProfile profile,
    ScoringContext context, {
    Map<String, double> weightOverrides = const {},
  }) {
    final scored = [
      for (final l in locations)
        score(l, profile, context, weightOverrides: weightOverrides),
    ];
    scored.sort((a, b) {
      final byScore = b.overall.compareTo(a.overall);
      return byScore != 0 ? byScore : a.id.compareTo(b.id);
    });
    return scored;
  }
}
