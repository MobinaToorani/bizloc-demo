import 'competitor.dart';
import 'demographics.dart';
import 'zoning_type.dart';

/// Everything the scoring engine knows about one candidate site.
///
/// Area statistics describe the population within a 1 mile radius.
class LocationMetrics {
  const LocationMetrics({
    required this.population,
    required this.densityPerSqMi,
    required this.medianIncome,
    required this.ageMix,
    required this.householdMix,
    required this.crimeIndex,
    required this.footTrafficIndex,
    required this.competitors,
    required this.availableSqFt,
    required this.rentPerSqFtYear,
    required this.zoning,
  });

  /// Residents within 1 mile.
  final int population;
  final double densityPerSqMi;

  /// Median household income in U.S. dollars.
  final double medianIncome;
  final AgeMix ageMix;
  final HouseholdMix householdMix;

  /// 0 (safest) to 100 (highest crime), relative to the metro area.
  final double crimeIndex;

  /// 0 (quiet) to 100 (very busy).
  final double footTrafficIndex;

  /// Same-type businesses within 1 mile.
  final List<Competitor> competitors;
  final int availableSqFt;

  /// Asking rent in dollars per square foot per year.
  final double rentPerSqFtYear;
  final ZoningType zoning;

  int get competitorCount => competitors.length;

  /// Mean competitor star rating, or `null` when there are no competitors.
  double? get averageCompetitorRating {
    if (competitors.isEmpty) return null;
    final total = competitors.fold<double>(0, (sum, c) => sum + c.rating);
    return total / competitors.length;
  }

  /// Estimated monthly rent for leasing the whole available unit.
  double get monthlyRent => availableSqFt * rentPerSqFtYear / 12;
}
