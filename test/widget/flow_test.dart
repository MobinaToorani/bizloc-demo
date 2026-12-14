import 'package:bizloc_demo/domain/scoring/factors/factors.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

void main() {
  testWidgets('quick start shows recommended locations', (tester) async {
    await pumpBizlocApp(tester);
    await tester.tap(find.byKey(const Key('quick-start')));
    await tester.pumpAndSettle();
    expect(find.text('Recommended locations'), findsOneWidget);
    expect(find.textContaining('Coffee shop in Houston'), findsOneWidget);

    await tester.tap(find.byKey(const Key('top-pick-1')));
    await tester.pumpAndSettle();
    expect(find.text('AI survival estimate'), findsOneWidget);
    expect(find.text('Score breakdown'), findsOneWidget);
    for (final f in ScoreFactors.all) {
      expect(find.byKey(Key('factor-row-${f.id}')), findsOneWidget);
    }
  });

  testWidgets('compare two locations shows the radar and table', (
    tester,
  ) async {
    await pumpBizlocApp(tester);
    await tester.tap(find.byKey(const Key('quick-start')));
    await tester.pumpAndSettle();

    final toggles = find.byWidgetPredicate(
      (w) =>
          w.key is ValueKey<String> &&
          (w.key! as ValueKey<String>).value.startsWith('compare-toggle-'),
    );
    await tester.ensureVisible(toggles.first);
    await tester.tap(toggles.first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(toggles.at(1));
    await tester.tap(toggles.at(1));
    await tester.pumpAndSettle();
    expect(find.text('2 selected to compare'), findsOneWidget);

    await tester.tap(find.byKey(const Key('compare-button')));
    await tester.pumpAndSettle();
    expect(find.text('Compare locations'), findsOneWidget);
    expect(find.text('Factor profile'), findsOneWidget);
    expect(find.text('Side by side'), findsOneWidget);
  });

  testWidgets('full flow: pick city and business, analyze, open detail', (
    tester,
  ) async {
    await pumpBizlocApp(tester);

    await tester.ensureVisible(find.byKey(const Key('city-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('city-picker')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Austin, TX').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const Key('business-restaurant')));
    await tester.tap(find.byKey(const Key('business-restaurant')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Typical restaurant'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('analyze-button')));
    await tester.tap(find.byKey(const Key('analyze-button')));
    await tester.pumpAndSettle();
    expect(find.text('Restaurant in Austin, TX'), findsOneWidget);
    expect(find.text('Recommended locations'), findsOneWidget);

    await tester.tap(find.byKey(const Key('top-pick-1')));
    await tester.pumpAndSettle();
    expect(find.text('AI survival estimate'), findsOneWidget);
    expect(find.text('Sample data for demonstration'), findsWidgets);
    for (final f in ScoreFactors.all) {
      expect(find.byKey(Key('factor-row-${f.id}')), findsOneWidget);
    }
  });

  testWidgets('raising a priority weight re-orders the ranked list', (
    tester,
  ) async {
    await pumpBizlocApp(tester);
    await tester.tap(find.byKey(const Key('quick-start')));
    await tester.pumpAndSettle();

    List<String> topPickTexts() => [
      for (final e
          in find
              .descendant(
                of: find.byKey(const Key('top-pick-1')),
                matching: find.byType(Text),
              )
              .evaluate())
        (e.widget as Text).data ?? '',
    ];
    double cardTop(String id) =>
        tester.getTopLeft(find.byKey(Key('location-card-$id'))).dy;

    final before = topPickTexts();
    final rankedIds = <String>[
      for (final e
          in find
              .byWidgetPredicate(
                (w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>).value.startsWith(
                      'location-card-',
                    ),
              )
              .evaluate())
        (e.widget.key! as ValueKey<String>).value.substring(14),
    ]..sort((a, b) => cardTop(a).compareTo(cardTop(b)));

    await tester.tap(find.byKey(const Key('open-weights')));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const Key('weight-slider-safety')),
      const Offset(600, 0),
    );
    await tester.pumpAndSettle();

    expect(topPickTexts(), isNot(equals(before)));
    final after = [...rankedIds]
      ..sort((a, b) => cardTop(a).compareTo(cardTop(b)));
    expect(after, isNot(equals(rankedIds)));

    await tester.tap(find.byKey(const Key('reset-weights')));
    await tester.pumpAndSettle();
    expect(topPickTexts(), equals(before));
  });
}
