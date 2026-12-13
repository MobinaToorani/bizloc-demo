import 'dart:math' as math;

import '../entities/entities.dart';

/// Strategy interface for one scoring factor.
///
/// Each factor turns a location's metrics into a 0-100 score with a
/// plain-English explanation. To add a factor (parking, transit, ...),
/// write a new subclass and register it in `ScoreFactors.all`; nothing else
/// changes (Open/Closed principle).
abstract class ScoreFactor {
  const ScoreFactor();

  /// Stable key, used for weights.
  String get id;

  /// UI label.
  String get label;

  /// Scores [m] for business [p] given the user's requirements [c].
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c);
}

/// A factor that can also cap the overall score when a hard requirement
/// fails (e.g. zoning that does not allow the business).
abstract interface class ScoreGate {
  /// Multiplier applied to the overall score: 1.0 when the gate passes.
  double gateMultiplier(LocationMetrics m, BusinessProfile p);
}

/// Shared math helpers for factors.
abstract final class FactorMath {
  /// Clamps [value] to the 0-100 score range.
  static double clampScore(double value) =>
      value.isNaN ? 0 : value.clamp(0, 100).toDouble();

  /// Unnormalized Gaussian, 1.0 at x = 0.
  static double gaussian(double x, double sigma) =>
      math.exp(-(x * x) / (2 * sigma * sigma));

  /// Natural log that tolerates zero or negative input.
  static double safeLn(double x) => math.log(math.max(x, 1e-9));
}

/// Stable factor ids, shared by weights, the UI and tests.
abstract final class FactorIds {
  static const demographics = 'demographics';
  static const income = 'income';
  static const competition = 'competition';
  static const competitorQuality = 'competitor_quality';
  static const densityTraffic = 'density_traffic';
  static const safety = 'safety';
  static const spaceRent = 'space_rent';
  static const zoning = 'zoning';
}
