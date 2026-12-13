import '../../entities/entities.dart';

/// Estimates how likely a business at a location is to survive.
///
/// The app depends on this interface, not on a particular model, so the
/// built-in logistic approximation can be swapped for a trained model
/// served from a backend without touching the UI.
abstract interface class SurvivalEstimator {
  SurvivalEstimate estimate({
    required double overallScore,
    required SurvivalCurve baseline,
    required List<FactorResult> factors,
    double gateMultiplier = 1.0,
  });
}
