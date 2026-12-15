import 'package:bizloc_demo/application/compare_notifier.dart';
import 'package:bizloc_demo/application/filters_notifier.dart';
import 'package:bizloc_demo/application/providers.dart';
import 'package:bizloc_demo/application/results_notifier.dart';
import 'package:bizloc_demo/application/search_form_notifier.dart';
import 'package:bizloc_demo/application/selection_notifier.dart';
import 'package:bizloc_demo/application/theme_mode_notifier.dart';
import 'package:bizloc_demo/application/weights_notifier.dart';
import 'package:bizloc_demo/data/mock/mock_location_repository.dart';
import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/repositories/location_repository.dart';
import 'package:bizloc_demo/domain/scoring/score_factor.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Brightness, ThemeMode;
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements LocationRepository {}

void main() {
  const fast = MockLocationRepository(simulateLatency: false);
  const criteria = SearchFormNotifier.quickStartCriteria;

  ProviderContainer containerWith(LocationRepository repo) {
    final container = ProviderContainer.test(
      overrides: [locationRepositoryProvider.overrideWithValue(repo)],
    );
    return container;
  }

  group('ResultsNotifier', () {
    test('loads, scores and ranks every candidate best first', () async {
      final container = containerWith(fast);
      final data = await container.read(resultsProvider(criteria).future);
      expect(data.city.id, 'houston');
      expect(data.business.id, 'coffee_shop');
      expect(data.ranked, isNotEmpty);
      for (var i = 1; i < data.ranked.length; i++) {
        expect(
          data.ranked[i - 1].overall,
          greaterThanOrEqualTo(data.ranked[i].overall),
        );
      }
      final top = data.ranked.first;
      expect(data.byId(top.id), same(top));
      expect(data.rankOf(top.id), 1);
      expect(data.byId('missing'), isNull);
    });

    test('changing a weight re-ranks in memory without re-fetching', () async {
      final repo = _MockRepository();
      when(repo.fetchCities).thenAnswer((_) => fast.fetchCities());
      when(repo.fetchBusinessTypes)
          .thenAnswer((_) => fast.fetchBusinessTypes());
      when(
        () => repo.fetchCandidates(
          cityId: any(named: 'cityId'),
          businessTypeId: any(named: 'businessTypeId'),
        ),
      ).thenAnswer(
        (inv) => fast.fetchCandidates(
          cityId: inv.namedArguments[#cityId] as String,
          businessTypeId: inv.namedArguments[#businessTypeId] as String,
        ),
      );

      final container = containerWith(repo);
      container.listen(resultsProvider(criteria), (_, _) {});
      final before = await container.read(resultsProvider(criteria).future);

      container
          .read(weightsProvider.notifier)
          .setWeight(FactorIds.safety, WeightsNotifier.maxWeight);
      container
          .read(weightsProvider.notifier)
          .setWeight(FactorIds.densityTraffic, 0);
      final after = container.read(resultsProvider(criteria)).requireValue;

      expect(after.weights[FactorIds.safety], 3);
      expect(
        after.ranked.map((s) => s.id).toList(),
        isNot(before.ranked.map((s) => s.id).toList()),
      );
      verify(
        () => repo.fetchCandidates(
          cityId: 'houston',
          businessTypeId: 'coffee_shop',
        ),
      ).called(1);
    });

    test('surfaces repository errors without retrying', () async {
      final repo = _MockRepository();
      when(repo.fetchCities).thenThrow(Exception('offline'));
      final container = containerWith(repo);
      container.listen(resultsProvider(criteria), (_, _) {});
      await expectLater(
        container.read(resultsProvider(criteria).future),
        throwsException,
      );
      expect(container.read(resultsProvider(criteria)).hasError, isTrue);
      verify(repo.fetchCities).called(1);
    });

    test('unknown city is an error', () async {
      final container = containerWith(fast);
      const bad = SearchCriteria(
        cityId: 'gotham',
        businessTypeId: 'coffee_shop',
        requiredSqFt: 1000,
        monthlyBudget: 5000,
      );
      await expectLater(
        container.read(resultsProvider(bad).future),
        throwsStateError,
      );
    });
  });

  group('filters', () {
    test('hide locations without changing scores', () async {
      final container = containerWith(fast);
      container.listen(visibleResultsProvider(criteria), (_, _) {});
      final all = await container.read(resultsProvider(criteria).future);

      final filters = container.read(filtersProvider.notifier);
      filters.setMinScore(65);
      filters.setHideZoningConflicts(true);
      filters.setMaxMonthlyRent(6000);
      final state = container.read(filtersProvider);
      expect(state.isActive, isTrue);
      expect(state.activeCount, 3);

      final visible = container
          .read(visibleResultsProvider(criteria))
          .requireValue;
      expect(visible.length, lessThan(all.ranked.length));
      for (final s in visible) {
        expect(s.overall, greaterThanOrEqualTo(65));
        expect(s.isGated, isFalse);
        expect(s.location.metrics.monthlyRent, lessThanOrEqualTo(6000));
        expect(all.byId(s.id)!.overall, s.overall);
      }

      filters.setMaxMonthlyRent(null);
      expect(container.read(filtersProvider).maxMonthlyRent, isNull);
      filters.reset();
      expect(container.read(filtersProvider).isActive, isFalse);
      expect(
        container.read(visibleResultsProvider(criteria)).requireValue,
        hasLength(all.ranked.length),
      );
    });
  });

  group('SearchFormNotifier', () {
    test('selecting a business sets typical space, budget, and resets '
        'priorities', () async {
      final container = containerWith(fast);
      final types = await container.read(businessTypesProvider.future);
      final cities = await container.read(citiesProvider.future);
      final form = container.read(searchFormProvider.notifier);

      expect(container.read(searchFormProvider).isComplete, isFalse);
      expect(container.read(searchFormProvider).toCriteria(), isNull);

      container.read(weightsProvider.notifier).setWeight('safety', 2);
      final daycare = types.firstWhere((t) => t.id == 'daycare');
      form.selectCity(cities.first);
      form.selectBusiness(daycare);
      final state = container.read(searchFormProvider);
      expect(state.requiredSqFt, daycare.typicalSqFt);
      expect(state.monthlyBudget, SearchFormNotifier.defaultBudgetFor(daycare));
      expect(container.read(weightsProvider), isEmpty);
      expect(state.toCriteria()!.businessTypeId, 'daycare');

      form.setRequiredSqFt(100000);
      form.setMonthlyBudget(10);
      expect(
        container.read(searchFormProvider).requiredSqFt,
        SearchFormNotifier.maxSqFt,
      );
      expect(
        container.read(searchFormProvider).monthlyBudget,
        SearchFormNotifier.minBudget,
      );
    });

    test('applyCriteria fills the form (quick start)', () async {
      final container = containerWith(fast);
      final ok = await container
          .read(searchFormProvider.notifier)
          .applyCriteria(criteria);
      expect(ok, isTrue);
      expect(container.read(searchFormProvider).toCriteria(), criteria);

      final bad = await container
          .read(searchFormProvider.notifier)
          .applyCriteria(
            const SearchCriteria(
              cityId: 'gotham',
              businessTypeId: 'coffee_shop',
              requiredSqFt: 1,
              monthlyBudget: 1,
            ),
          );
      expect(bad, isFalse);
    });
  });

  group('CompareNotifier', () {
    test('holds at most three ids in order', () {
      final container = ProviderContainer.test();
      final compare = container.read(compareProvider.notifier);
      expect(compare.canCompare, isFalse);
      expect(compare.toggle('a'), isTrue);
      expect(compare.toggle('b'), isTrue);
      expect(compare.canCompare, isTrue);
      expect(compare.toggle('c'), isTrue);
      expect(compare.isFull, isTrue);
      expect(compare.toggle('d'), isFalse);
      expect(container.read(compareProvider), ['a', 'b', 'c']);
      expect(compare.toggle('b'), isTrue);
      expect(container.read(compareProvider), ['a', 'c']);
      expect(compare.contains('c'), isTrue);
      compare.setAll(['x', 'y', 'z', 'w']);
      expect(container.read(compareProvider), ['x', 'y', 'z']);
      compare.clear();
      expect(container.read(compareProvider), isEmpty);
    });
  });

  test('hover is cleared only by the card that set it', () {
    final container = ProviderContainer.test();
    final hover = container.read(hoverProvider.notifier);
    hover.enter('a');
    hover.enter('b');
    hover.exit('a');
    expect(container.read(hoverProvider), 'b');
    hover.exit('b');
    expect(container.read(hoverProvider), isNull);
  });

  test('selection and theme mode notifiers', () {
    final container = ProviderContainer.test();
    container.read(selectionProvider.notifier).select('a', SelectionSource.map);
    expect(container.read(selectionProvider)!.id, 'a');
    expect(container.read(selectionProvider)!.source, SelectionSource.map);
    container.read(selectionProvider.notifier).clear();
    expect(container.read(selectionProvider), isNull);

    expect(container.read(themeModeProvider), ThemeMode.system);
    container.read(themeModeProvider.notifier).toggle(Brightness.light);
    expect(container.read(themeModeProvider), ThemeMode.dark);
    container.read(themeModeProvider.notifier).toggle(Brightness.light);
    expect(container.read(themeModeProvider), ThemeMode.light);
  });

  test('weights clamp to range and reset', () {
    final container = ProviderContainer.test();
    final weights = container.read(weightsProvider.notifier);
    weights.setWeight('income', 9);
    weights.setWeight('safety', -1);
    expect(container.read(weightsProvider), {'income': 3.0, 'safety': 0.0});
    weights.reset();
    expect(container.read(weightsProvider), isEmpty);
  });
}
