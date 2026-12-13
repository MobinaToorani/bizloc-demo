import 'candidate_location.dart';
import 'factor_result.dart';

/// Letter grade bands for the 0-100 location score.
enum Grade {
  a('A', 80),
  b('B', 70),
  c('C', 60),
  d('D', 50),
  f('F', 0);

  const Grade(this.letter, this.minScore);

  final String letter;
  final double minScore;

  static Grade forScore(double score) =>
      values.firstWhere((g) => score >= g.minScore, orElse: () => Grade.f);
}

/// One factor's effect on the 3-year survival estimate.
class SurvivalDriver {
  const SurvivalDriver({
    required this.factorId,
    required this.summary,
    required this.points,
  });

  final String factorId;

  /// E.g. "Low competition".
  final String summary;

  /// Change in 3-year survival, in percentage points.
  final double points;

  /// E.g. "Low competition +6 pts".
  String get label {
    final rounded = points.round();
    final sign = rounded >= 0 ? '+' : '−';
    return '$summary $sign${rounded.abs()} pts';
  }
}

/// Estimated share of businesses at this site still open after N years.
class SurvivalEstimate {
  const SurvivalEstimate({
    required this.oneYear,
    required this.threeYear,
    required this.fiveYear,
    required this.baselineOneYear,
    required this.baselineThreeYear,
    required this.baselineFiveYear,
    required this.drivers,
  });

  final double oneYear;
  final double threeYear;
  final double fiveYear;
  final double baselineOneYear;
  final double baselineThreeYear;
  final double baselineFiveYear;

  /// Up to three factors with the largest effect, biggest first.
  final List<SurvivalDriver> drivers;
}

/// A candidate location with its full score breakdown.
class ScoredLocation {
  const ScoredLocation({
    required this.location,
    required this.overall,
    required this.factors,
    required this.warnings,
    required this.survival,
    required this.gateMultiplier,
  });

  final CandidateLocation location;

  /// 0-100 after weights and gates.
  final double overall;
  final List<FactorResult> factors;
  final List<String> warnings;
  final SurvivalEstimate survival;

  /// 1.0 unless a gate (e.g. zoning) failed.
  final double gateMultiplier;

  Grade get grade => Grade.forScore(overall);
  String get id => location.id;
  bool get isGated => gateMultiplier < 1;

  FactorResult? factor(String id) {
    for (final f in factors) {
      if (f.factorId == id) return f;
    }
    return null;
  }
}
