import 'dart:math' as math;

import '../../entities/entities.dart';
import '../score_factor.dart';
import 'survival_estimator.dart';

/// A transparent logistic model anchored on industry baselines.
///
/// `logit(p3) = logit(baseline3) + 0.35 * (score - 60) / 10`
///
/// A location score of 60 returns exactly the industry baseline; every 10
/// points above (below) it adds (removes) 0.35 to the log-odds. The same
/// log-odds shift is applied to the 1- and 5-year baselines so the curve
/// keeps the industry's shape.
///
/// Drivers: a factor's deviation from neutral is
/// `gate * weight * (factorScore - 60)` score points. Its driver value is
/// the change in 3-year survival if that deviation were removed. When the
/// zoning gate fails, its penalty is attributed to the zoning factor.
///
/// In production a model trained on real business open/close history,
/// served from a backend, would replace this class.
class LogisticSurvivalEstimator implements SurvivalEstimator {
  const LogisticSurvivalEstimator({
    this.slopePer10Points = 0.35,
    this.neutralScore = 60,
  });

  final double slopePer10Points;
  final double neutralScore;

  @override
  SurvivalEstimate estimate({
    required double overallScore,
    required SurvivalCurve baseline,
    required List<FactorResult> factors,
    double gateMultiplier = 1.0,
  }) {
    final shift = _shift(overallScore);
    final p3 = _apply(baseline.threeYear, shift);

    final preGate = factors.fold<double>(0, (s, f) => s + f.contribution);
    final gatePenalty = (gateMultiplier - 1) * preGate;

    final drivers = <SurvivalDriver>[];
    for (final f in factors) {
      var deviation = gateMultiplier * f.weight * (f.score - neutralScore);
      if (f.factorId == FactorIds.zoning && gateMultiplier < 1) {
        deviation += gatePenalty;
      }
      final without = _apply(
        baseline.threeYear,
        _shift(overallScore - deviation),
      );
      final points = (p3 - without) * 100;
      if (points.abs() >= 0.5) {
        drivers.add(
          SurvivalDriver(
            factorId: f.factorId,
            summary: f.summary,
            points: points,
          ),
        );
      }
    }
    drivers.sort((a, b) => b.points.abs().compareTo(a.points.abs()));

    return SurvivalEstimate(
      oneYear: _apply(baseline.oneYear, shift),
      threeYear: p3,
      fiveYear: _apply(baseline.fiveYear, shift),
      baselineOneYear: baseline.oneYear,
      baselineThreeYear: baseline.threeYear,
      baselineFiveYear: baseline.fiveYear,
      drivers: drivers.take(3).toList(growable: false),
    );
  }

  double _shift(double score) => slopePer10Points * (score - neutralScore) / 10;

  static double _apply(double baseline, double shift) =>
      _sigmoid(_logit(baseline) + shift);

  static double _logit(double p) {
    final clamped = p.clamp(1e-6, 1 - 1e-6);
    return math.log(clamped / (1 - clamped));
  }

  static double _sigmoid(double x) => 1 / (1 + math.exp(-x));
}
