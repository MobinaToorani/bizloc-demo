import '../score_factor.dart';
import 'competition_factor.dart';
import 'competitor_quality_factor.dart';
import 'demographic_fit_factor.dart';
import 'density_traffic_factor.dart';
import 'income_factor.dart';
import 'safety_factor.dart';
import 'space_and_rent_factor.dart';
import 'zoning_factor.dart';

export 'competition_factor.dart';
export 'competitor_quality_factor.dart';
export 'demographic_fit_factor.dart';
export 'density_traffic_factor.dart';
export 'income_factor.dart';
export 'safety_factor.dart';
export 'space_and_rent_factor.dart';
export 'zoning_factor.dart';

/// The factor registry. Adding a factor means adding one line here.
abstract final class ScoreFactors {
  static const List<ScoreFactor> all = [
    DemographicFitFactor(),
    IncomeFactor(),
    CompetitionFactor(),
    CompetitorQualityFactor(),
    DensityTrafficFactor(),
    SafetyFactor(),
    SpaceAndRentFactor(),
    ZoningFactor(),
  ];
}
