import 'demographics.dart';
import 'zoning_type.dart';

/// Share of new businesses still open after 1, 3 and 5 years.
class SurvivalCurve {
  const SurvivalCurve({
    required this.oneYear,
    required this.threeYear,
    required this.fiveYear,
  });

  final double oneYear;
  final double threeYear;
  final double fiveYear;
}

/// A type of business and what it needs from a location.
class BusinessProfile {
  const BusinessProfile({
    required this.id,
    required this.name,
    required this.description,
    required this.targetAgeMix,
    required this.idealIncome,
    required this.idealDensity,
    required this.competitionTolerance,
    required this.allowedZoning,
    required this.typicalSqFt,
    required this.baselineSurvival,
    required this.defaultWeights,
    this.householdFocus,
  });

  final String id;
  final String name;
  final String description;

  /// Age mix of the ideal customer base.
  final AgeMix targetAgeMix;

  /// Household segment that is especially valuable, if any
  /// (e.g. families with kids for a daycare).
  final HouseholdSegment? householdFocus;

  /// Median household income where demand peaks.
  final double idealIncome;

  /// Residents per square mile where the business does best.
  final double idealDensity;

  /// Competitors per 10,000 residents the market can absorb. Higher means
  /// the business type copes better with competition.
  final double competitionTolerance;
  final Set<ZoningType> allowedZoning;
  final int typicalSqFt;

  /// Industry baseline survival. Illustrative approximations only.
  final SurvivalCurve baselineSurvival;

  /// Default factor weights, keyed by `ScoreFactor.id`.
  final Map<String, double> defaultWeights;

  @override
  bool operator ==(Object other) =>
      other is BusinessProfile && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
