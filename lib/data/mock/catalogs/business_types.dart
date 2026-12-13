import '../../../domain/entities/entities.dart';
import '../../../domain/scoring/score_factor.dart';

/// Business types offered on the search screen.
///
/// Target customers, ideal income and density, competition tolerance and
/// weights are informed judgment calls for the demo. Baseline survival
/// curves are illustrative approximations in the range reported by the
/// U.S. Bureau of Labor Statistics Business Employment Dynamics data; they
/// are not official figures for these exact categories.
abstract final class BusinessTypeCatalog {
  static const coffeeShop = BusinessProfile(
    id: 'coffee_shop',
    name: 'Coffee shop',
    description: 'Cafe or espresso bar',
    targetAgeMix: AgeMix(young: 0.55, middle: 0.30, senior: 0.15),
    idealIncome: 85000,
    idealDensity: 9000,
    competitionTolerance: 2.6,
    allowedZoning: {
      ZoningType.neighborhoodCommercial,
      ZoningType.generalCommercial,
      ZoningType.mixedUse,
      ZoningType.office,
    },
    typicalSqFt: 1800,
    baselineSurvival: SurvivalCurve(
      oneYear: 0.82,
      threeYear: 0.58,
      fiveYear: 0.47,
    ),
    defaultWeights: {
      FactorIds.demographics: 1.2,
      FactorIds.income: 1.0,
      FactorIds.competition: 1.2,
      FactorIds.competitorQuality: 0.8,
      FactorIds.densityTraffic: 1.5,
      FactorIds.safety: 0.8,
      FactorIds.spaceRent: 1.0,
      FactorIds.zoning: 0.5,
    },
  );

  static const restaurant = BusinessProfile(
    id: 'restaurant',
    name: 'Restaurant',
    description: 'Full or quick service',
    targetAgeMix: AgeMix(young: 0.45, middle: 0.35, senior: 0.20),
    idealIncome: 75000,
    idealDensity: 8000,
    competitionTolerance: 6.0,
    allowedZoning: {
      ZoningType.neighborhoodCommercial,
      ZoningType.generalCommercial,
      ZoningType.mixedUse,
    },
    typicalSqFt: 3000,
    baselineSurvival: SurvivalCurve(
      oneYear: 0.78,
      threeYear: 0.52,
      fiveYear: 0.40,
    ),
    defaultWeights: {
      FactorIds.demographics: 1.0,
      FactorIds.income: 1.1,
      FactorIds.competition: 1.0,
      FactorIds.competitorQuality: 1.0,
      FactorIds.densityTraffic: 1.4,
      FactorIds.safety: 0.9,
      FactorIds.spaceRent: 1.2,
      FactorIds.zoning: 0.5,
    },
  );

  static const fitnessStudio = BusinessProfile(
    id: 'fitness_studio',
    name: 'Fitness studio',
    description: 'Gym, yoga or boutique fitness',
    targetAgeMix: AgeMix(young: 0.60, middle: 0.32, senior: 0.08),
    idealIncome: 95000,
    idealDensity: 8500,
    competitionTolerance: 1.8,
    allowedZoning: {
      ZoningType.generalCommercial,
      ZoningType.mixedUse,
      ZoningType.lightIndustrial,
    },
    typicalSqFt: 2500,
    baselineSurvival: SurvivalCurve(
      oneYear: 0.80,
      threeYear: 0.55,
      fiveYear: 0.44,
    ),
    defaultWeights: {
      FactorIds.demographics: 1.4,
      FactorIds.income: 1.3,
      FactorIds.competition: 1.0,
      FactorIds.competitorQuality: 0.7,
      FactorIds.densityTraffic: 1.0,
      FactorIds.safety: 0.8,
      FactorIds.spaceRent: 1.1,
      FactorIds.zoning: 0.5,
    },
  );

  static const retailBoutique = BusinessProfile(
    id: 'retail_boutique',
    name: 'Retail boutique',
    description: 'Clothing, gifts or specialty retail',
    targetAgeMix: AgeMix(young: 0.40, middle: 0.38, senior: 0.22),
    idealIncome: 110000,
    idealDensity: 7000,
    competitionTolerance: 2.0,
    allowedZoning: {
      ZoningType.neighborhoodCommercial,
      ZoningType.generalCommercial,
      ZoningType.mixedUse,
    },
    typicalSqFt: 1200,
    baselineSurvival: SurvivalCurve(
      oneYear: 0.80,
      threeYear: 0.54,
      fiveYear: 0.45,
    ),
    defaultWeights: {
      FactorIds.demographics: 1.0,
      FactorIds.income: 1.5,
      FactorIds.competition: 0.9,
      FactorIds.competitorQuality: 0.6,
      FactorIds.densityTraffic: 1.3,
      FactorIds.safety: 1.0,
      FactorIds.spaceRent: 1.0,
      FactorIds.zoning: 0.5,
    },
  );

  static const laundromat = BusinessProfile(
    id: 'laundromat',
    name: 'Laundromat',
    description: 'Self-service laundry',
    targetAgeMix: AgeMix(young: 0.50, middle: 0.33, senior: 0.17),
    householdFocus: HouseholdSegment.familiesWithKids,
    idealIncome: 40000,
    idealDensity: 12000,
    competitionTolerance: 0.9,
    allowedZoning: {
      ZoningType.neighborhoodCommercial,
      ZoningType.generalCommercial,
      ZoningType.mixedUse,
    },
    typicalSqFt: 2400,
    baselineSurvival: SurvivalCurve(
      oneYear: 0.88,
      threeYear: 0.72,
      fiveYear: 0.62,
    ),
    defaultWeights: {
      FactorIds.demographics: 0.8,
      FactorIds.income: 1.2,
      FactorIds.competition: 1.5,
      FactorIds.competitorQuality: 1.0,
      FactorIds.densityTraffic: 1.4,
      FactorIds.safety: 0.8,
      FactorIds.spaceRent: 1.0,
      FactorIds.zoning: 0.5,
    },
  );

  static const daycare = BusinessProfile(
    id: 'daycare',
    name: 'Daycare',
    description: 'Child care center',
    targetAgeMix: AgeMix(young: 0.40, middle: 0.50, senior: 0.10),
    householdFocus: HouseholdSegment.familiesWithKids,
    idealIncome: 90000,
    idealDensity: 6000,
    competitionTolerance: 1.6,
    allowedZoning: {
      ZoningType.neighborhoodCommercial,
      ZoningType.generalCommercial,
      ZoningType.mixedUse,
      ZoningType.office,
    },
    typicalSqFt: 3500,
    baselineSurvival: SurvivalCurve(
      oneYear: 0.86,
      threeYear: 0.68,
      fiveYear: 0.58,
    ),
    defaultWeights: {
      FactorIds.demographics: 1.5,
      FactorIds.income: 1.1,
      FactorIds.competition: 1.0,
      FactorIds.competitorQuality: 0.8,
      FactorIds.densityTraffic: 0.6,
      FactorIds.safety: 1.8,
      FactorIds.spaceRent: 1.0,
      FactorIds.zoning: 0.5,
    },
  );

  static const autoRepair = BusinessProfile(
    id: 'auto_repair',
    name: 'Auto repair',
    description: 'Mechanic or auto service',
    targetAgeMix: AgeMix(young: 0.35, middle: 0.40, senior: 0.25),
    idealIncome: 60000,
    idealDensity: 5000,
    competitionTolerance: 1.6,
    allowedZoning: {ZoningType.generalCommercial, ZoningType.lightIndustrial},
    typicalSqFt: 4000,
    baselineSurvival: SurvivalCurve(
      oneYear: 0.87,
      threeYear: 0.70,
      fiveYear: 0.60,
    ),
    defaultWeights: {
      FactorIds.demographics: 0.6,
      FactorIds.income: 0.7,
      FactorIds.competition: 1.4,
      FactorIds.competitorQuality: 1.2,
      FactorIds.densityTraffic: 0.9,
      FactorIds.safety: 0.7,
      FactorIds.spaceRent: 1.3,
      FactorIds.zoning: 0.5,
    },
  );

  static const salonBarber = BusinessProfile(
    id: 'salon_barber',
    name: 'Salon / barber',
    description: 'Hair salon or barbershop',
    targetAgeMix: AgeMix(young: 0.50, middle: 0.35, senior: 0.15),
    idealIncome: 70000,
    idealDensity: 8000,
    competitionTolerance: 3.5,
    allowedZoning: {
      ZoningType.neighborhoodCommercial,
      ZoningType.generalCommercial,
      ZoningType.mixedUse,
    },
    typicalSqFt: 1000,
    baselineSurvival: SurvivalCurve(
      oneYear: 0.84,
      threeYear: 0.62,
      fiveYear: 0.51,
    ),
    defaultWeights: {
      FactorIds.demographics: 1.0,
      FactorIds.income: 1.0,
      FactorIds.competition: 1.2,
      FactorIds.competitorQuality: 1.1,
      FactorIds.densityTraffic: 1.1,
      FactorIds.safety: 0.8,
      FactorIds.spaceRent: 1.1,
      FactorIds.zoning: 0.5,
    },
  );

  static const List<BusinessProfile> all = [
    coffeeShop,
    restaurant,
    fitnessStudio,
    retailBoutique,
    laundromat,
    daycare,
    autoRepair,
    salonBarber,
  ];

  static BusinessProfile? byId(String id) {
    for (final p in all) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Name endings for generated competitors, per business type.
  static const competitorSuffixes = <String, List<String>>{
    'coffee_shop': [
      'Brew Co.',
      'Coffee House',
      'Roasters',
      'Espresso Bar',
      'Coffee Co.',
      'Cafe',
    ],
    'restaurant': ['Kitchen', 'Grill', 'Bistro', 'Taqueria', 'Eatery', 'Table'],
    'fitness_studio': ['Fitness', 'Yoga', 'Cycle', 'Strength Lab', 'Pilates'],
    'retail_boutique': [
      'Boutique',
      'Goods',
      'Mercantile',
      'Supply Co.',
      'Closet',
    ],
    'laundromat': ['Laundry', 'Wash & Fold', 'Laundromat', 'Suds', 'Coin Wash'],
    'daycare': [
      'Learning Center',
      'Kids Academy',
      'Early Learning',
      'Child Care',
      'Little Scholars',
    ],
    'auto_repair': [
      'Auto Care',
      'Motors',
      'Auto Repair',
      'Garage',
      'Tire & Lube',
    ],
    'salon_barber': [
      'Salon',
      'Barber Co.',
      'Hair Studio',
      'Cuts',
      'Blowout Bar',
    ],
  };

  /// Name beginnings shared by all business types.
  static const genericPrefixes = [
    'Magnolia',
    'Bluebonnet',
    'Main Street',
    'Copper',
    'Ember',
    'Pecan',
    'Oak & Ivy',
    'Northside',
    'Golden Hour',
    'Red Door',
    'Corner',
    'Juniper',
    'Union',
    'Harbor',
    'Riverside',
    'Parkside',
  ];
}
