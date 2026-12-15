import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/entities.dart';
import 'filters_notifier.dart';
import 'providers.dart';
import 'sort_notifier.dart';
import 'weights_notifier.dart';

/// Ranked results for one search.
class ResultsData {
  const ResultsData({
    required this.criteria,
    required this.city,
    required this.business,
    required this.ranked,
    required this.weights,
  });

  final SearchCriteria criteria;
  final City city;
  final BusinessProfile business;

  /// Every candidate, best first.
  final List<ScoredLocation> ranked;

  /// Raw weights in effect (defaults plus overrides), by factor id.
  final Map<String, double> weights;

  ScoredLocation? byId(String id) {
    for (final s in ranked) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// 1-based rank of [id] among all candidates.
  int rankOf(String id) => ranked.indexWhere((s) => s.id == id) + 1;
}

/// Fetches candidates once, then scores and ranks them.
///
/// Weight changes re-score the cached candidates in memory (a few
/// milliseconds) instead of fetching again.
class ResultsNotifier extends AsyncNotifier<ResultsData> {
  ResultsNotifier(this.criteria);

  final SearchCriteria criteria;

  late City _city;
  late BusinessProfile _business;
  List<CandidateLocation> _candidates = const [];

  @override
  Future<ResultsData> build() async {
    final repo = ref.watch(locationRepositoryProvider);
    ref.listen<Map<String, double>>(weightsProvider, (_, overrides) {
      if (state.hasValue) state = AsyncData(_score(overrides));
    });

    final cities = await repo.fetchCities();
    final types = await repo.fetchBusinessTypes();
    final city = cities.where((c) => c.id == criteria.cityId).firstOrNull;
    final business = types
        .where((t) => t.id == criteria.businessTypeId)
        .firstOrNull;
    if (city == null || business == null) {
      throw StateError('That city or business type is not available.');
    }
    _city = city;
    _business = business;
    _candidates = await repo.fetchCandidates(
      cityId: criteria.cityId,
      businessTypeId: criteria.businessTypeId,
    );
    return _score(ref.read(weightsProvider));
  }

  ResultsData _score(Map<String, double> overrides) {
    final scorer = ref.read(locationScorerProvider);
    final context = ScoringContext(
      requiredSqFt: criteria.requiredSqFt,
      monthlyBudget: criteria.monthlyBudget,
    );
    return ResultsData(
      criteria: criteria,
      city: _city,
      business: _business,
      ranked: scorer.rank(
        _candidates,
        _business,
        context,
        weightOverrides: overrides,
      ),
      weights: scorer.effectiveWeights(_business, overrides),
    );
  }
}

/// Results per search. Errors surface immediately (no automatic retry) so
/// the error state with its Retry button shows.
final resultsProvider =
    AsyncNotifierProvider.family<ResultsNotifier, ResultsData, SearchCriteria>(
      ResultsNotifier.new,
      retry: (retryCount, error) => null,
    );

/// Ranked results after the user's filters. Filtering never changes
/// scores, only which locations are shown.
final visibleResultsProvider =
    Provider.family<AsyncValue<List<ScoredLocation>>, SearchCriteria>((
      ref,
      criteria,
    ) {
      final filters = ref.watch(filtersProvider);
      return ref
          .watch(resultsProvider(criteria))
          .whenData((data) => data.ranked.where(filters.accepts).toList());
    });

/// The filtered results in the order the user picked for the list.
final listedResultsProvider =
    Provider.family<AsyncValue<List<ScoredLocation>>, SearchCriteria>((
      ref,
      criteria,
    ) {
      final order = ref.watch(sortProvider);
      return ref
          .watch(visibleResultsProvider(criteria))
          .whenData(
            (list) => order == SortOrder.bestMatch
                ? list
                : ([...list]..sort(order.compare)),
          );
    });
