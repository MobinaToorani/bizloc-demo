import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/mock/mock_location_repository.dart';
import '../domain/entities/entities.dart';
import '../domain/repositories/location_repository.dart';
import '../domain/scoring/location_scorer.dart';
import '../domain/scoring/survival/logistic_survival_estimator.dart';
import '../domain/scoring/survival/survival_estimator.dart';

/// Composition root. Tests and future builds override these providers:
/// switching to live data is
/// `locationRepositoryProvider.overrideWithValue(ApiLocationRepository(...))`.
final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => const MockLocationRepository(simulateLatency: false),
);

final survivalEstimatorProvider = Provider<SurvivalEstimator>(
  (ref) => const LogisticSurvivalEstimator(),
);

final locationScorerProvider = Provider<LocationScorer>(
  (ref) =>
      LocationScorer(survivalEstimator: ref.watch(survivalEstimatorProvider)),
);

final citiesProvider = FutureProvider<List<City>>(
  (ref) => ref.watch(locationRepositoryProvider).fetchCities(),
);

final businessTypesProvider = FutureProvider<List<BusinessProfile>>(
  (ref) => ref.watch(locationRepositoryProvider).fetchBusinessTypes(),
);

/// Whether the map downloads OpenStreetMap tiles. Widget tests turn this
/// off because they have no network.
final mapTilesEnabledProvider = Provider<bool>((ref) => true);
