import 'package:bizloc_demo/application/filters_notifier.dart';
import 'package:bizloc_demo/data/mock/mock_location_repository.dart';
import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/repositories/location_repository.dart';
import 'package:bizloc_demo/presentation/widgets/location_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// Fails candidate searches until [failing] is set to false.
class _FlakyRepository implements LocationRepository {
  bool failing = true;
  static const _inner = MockLocationRepository(simulateLatency: false);

  @override
  Future<List<City>> fetchCities() => _inner.fetchCities();

  @override
  Future<List<BusinessProfile>> fetchBusinessTypes() =>
      _inner.fetchBusinessTypes();

  @override
  Future<List<CandidateLocation>> fetchCandidates({
    required String cityId,
    required String businessTypeId,
  }) async {
    if (failing) throw Exception('network down');
    return _inner.fetchCandidates(
      cityId: cityId,
      businessTypeId: businessTypeId,
    );
  }
}

void main() {
  testWidgets('shows loading skeletons while the search runs', (tester) async {
    await pumpBizlocApp(
      tester,
      repository: const MockLocationRepository(),
      settle: false,
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(LocationCardSkeleton), findsWidgets);
    expect(find.text('Analyzing locations...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(LocationCardSkeleton), findsNothing);
    expect(find.text('Recommended locations'), findsOneWidget);
  });

  testWidgets('error state retries and recovers', (tester) async {
    final repo = _FlakyRepository();
    await pumpBizlocApp(tester, repository: repo);
    expect(find.text('Could not load locations'), findsOneWidget);

    repo.failing = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Recommended locations'), findsOneWidget);
  });

  testWidgets('filters that exclude everything show an empty state', (
    tester,
  ) async {
    await pumpBizlocApp(tester);

    final container = ProviderScope.containerOf(
      tester.element(find.text('Recommended locations')),
    );
    container.read(filtersProvider.notifier).setMinScore(99);
    await tester.pumpAndSettle();
    expect(find.text('No locations match your filters'), findsOneWidget);

    await tester.tap(find.text('Reset filters'));
    await tester.pumpAndSettle();
    expect(find.text('Recommended locations'), findsOneWidget);
  });

  testWidgets('phone layout puts the list in a draggable sheet', (
    tester,
  ) async {
    await pumpBizlocApp(tester, size: const Size(390, 844));
    expect(find.byType(DraggableScrollableSheet), findsOneWidget);
    expect(find.text('Recommended locations'), findsOneWidget);
  });

  testWidgets('wide layout shows map and list side by side', (tester) async {
    await pumpBizlocApp(tester);
    expect(find.byType(DraggableScrollableSheet), findsNothing);
    expect(find.byType(VerticalDivider), findsOneWidget);
  });

  testWidgets('dark mode toggle switches the theme', (tester) async {
    await pumpBizlocApp(tester);
    Brightness brightness() =>
        Theme.of(tester.element(find.text('Recommended locations'))).brightness;
    final before = brightness();
    await tester.tap(
      find.byTooltip(
        before == Brightness.dark
            ? 'Switch to light mode'
            : 'Switch to dark mode',
      ),
    );
    await tester.pumpAndSettle();
    expect(brightness(), isNot(before));
  });

  testWidgets('ranked list only builds cards near the viewport', (
    tester,
  ) async {
    await pumpBizlocApp(tester);
    final cards = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('location-card-'),
    );
    expect(find.text('All locations (59)'), findsOneWidget);
    final built = cards.evaluate().length;
    expect(built, greaterThan(0));
    expect(built, lessThan(20));
  });
}
