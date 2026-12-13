import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/scoring/score_factor.dart';

/// Builders for domain objects used across tests.
BusinessProfile testProfile({
  Map<String, double>? weights,
  Set<ZoningType>? allowedZoning,
  HouseholdSegment? householdFocus,
}) =>
    BusinessProfile(
      id: 'test_cafe',
      name: 'Test Cafe',
      description: 'A test business',
      targetAgeMix: const AgeMix(young: 0.5, middle: 0.35, senior: 0.15),
      householdFocus: householdFocus,
      idealIncome: 80000,
      idealDensity: 8000,
      competitionTolerance: 2.5,
      allowedZoning: allowedZoning ??
          {ZoningType.generalCommercial, ZoningType.mixedUse},
      typicalSqFt: 1500,
      baselineSurvival: const SurvivalCurve(
        oneYear: 0.8,
        threeYear: 0.55,
        fiveYear: 0.45,
      ),
      defaultWeights: weights ??
          const {
            FactorIds.demographics: 1,
            FactorIds.income: 1,
            FactorIds.competition: 1,
            FactorIds.competitorQuality: 1,
            FactorIds.densityTraffic: 1,
            FactorIds.safety: 1,
            FactorIds.spaceRent: 1,
            FactorIds.zoning: 0.5,
          },
    );

Competitor testCompetitor(int i, {double rating = 4.2}) => Competitor(
      id: 'c$i',
      name: 'Competitor $i',
      rating: rating,
      reviewCount: 100,
      location: const GeoPoint(29.75, -95.39),
      distanceMiles: 0.5,
    );

LocationMetrics testMetrics({
  int population = 25000,
  double density = 8000,
  double income = 80000,
  AgeMix ageMix = const AgeMix(young: 0.5, middle: 0.35, senior: 0.15),
  HouseholdMix householdMix = const HouseholdMix(
    familiesWithKids: 0.28,
    students: 0.10,
    retirees: 0.15,
  ),
  double crime = 30,
  double footTraffic = 60,
  int competitorCount = 3,
  double competitorRating = 4.2,
  List<Competitor>? competitors,
  int availableSqFt = 1500,
  double rentPerSqFtYear = 30,
  ZoningType zoning = ZoningType.generalCommercial,
}) =>
    LocationMetrics(
      population: population,
      densityPerSqMi: density,
      medianIncome: income,
      ageMix: ageMix,
      householdMix: householdMix,
      crimeIndex: crime,
      footTrafficIndex: footTraffic,
      competitors: competitors ??
          [
            for (var i = 0; i < competitorCount; i++)
              testCompetitor(i, rating: competitorRating),
          ],
      availableSqFt: availableSqFt,
      rentPerSqFtYear: rentPerSqFtYear,
      zoning: zoning,
    );

CandidateLocation testLocation(String id, LocationMetrics metrics) =>
    CandidateLocation(
      id: id,
      cityId: 'houston',
      neighborhood: 'Test',
      address: '$id Main St',
      point: const GeoPoint(29.75, -95.39),
      metrics: metrics,
    );

const testContext = ScoringContext(requiredSqFt: 1500, monthlyBudget: 6000);
