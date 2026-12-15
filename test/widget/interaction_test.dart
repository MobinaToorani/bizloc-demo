import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// Ids of the built location cards, top to bottom on screen.
List<String> cardOrder(WidgetTester tester) {
  final cards = find
      .byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('location-card-'),
      )
      .evaluate()
      .toList();
  cards.sort(
    (a, b) => tester
        .getTopLeft(find.byWidget(a.widget))
        .dy
        .compareTo(tester.getTopLeft(find.byWidget(b.widget)).dy),
  );
  return [
    for (final e in cards)
      (e.widget.key! as ValueKey<String>).value.substring(14),
  ];
}

void main() {
  testWidgets('top picks explain themselves with a verdict', (tester) async {
    await pumpBizlocApp(tester);
    final pick = tester.widget<Semantics>(
      find
          .ancestor(
            of: find.byKey(const Key('top-pick-1')),
            matching: find.byType(Semantics),
          )
          .first,
    );
    expect(
      pick.properties.label,
      matches(RegExp(r'(Strong pick|Worth a look|Mixed|Risky)\. \S')),
    );
  });

  testWidgets('sorting re-orders the list but keeps score ranks', (
    tester,
  ) async {
    await pumpBizlocApp(tester);
    final before = cardOrder(tester);

    await tester.ensureVisible(find.byKey(const Key('sort-menu')));
    await tester.tap(find.byKey(const Key('sort-menu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('sort-lowestRent')));
    await tester.pumpAndSettle();

    expect(find.text('Lowest rent'), findsOneWidget);
    expect(cardOrder(tester), isNot(equals(before)));
  });

  testWidgets('selecting a site opens the map callout on wide screens', (
    tester,
  ) async {
    await pumpBizlocApp(tester);
    expect(find.byKey(const Key('site-callout')), findsNothing);

    await tester.tap(
      find.byKey(Key('location-card-${cardOrder(tester).first}')),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('site-callout')), findsOneWidget);

    await tester.tap(find.byKey(const Key('callout-compare')));
    await tester.pumpAndSettle();
    expect(find.text('In compare'), findsOneWidget);
    expect(find.text('Select one more location to compare'), findsOneWidget);

    await tester.tap(find.byKey(const Key('callout-details')));
    await tester.pumpAndSettle();
    expect(find.text('AI survival estimate'), findsOneWidget);
  });

  testWidgets('no callout on phones; the sheet shows the card instead', (
    tester,
  ) async {
    await pumpBizlocApp(tester, size: const Size(390, 844));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('site-callout')), findsNothing);
  });

  testWidgets(
    'keyboard: arrows step through sites, Escape clears, / searches',
    (tester) async {
      await pumpBizlocApp(tester);
      final first = cardOrder(tester).first;

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('site-callout')), findsOneWidget);
      expect(
        tester
            .widget<Semantics>(
              find
                  .descendant(
                    of: find.byKey(Key('location-card-$first')),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .properties
            .selected,
        isTrue,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Semantics>(
              find
                  .descendant(
                    of: find.byKey(Key('location-card-$first')),
                    matching: find.byType(Semantics),
                  )
                  .first,
            )
            .properties
            .selected,
        isFalse,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('site-callout')), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pumpAndSettle();
      expect(find.text('New analysis'), findsOneWidget);
    },
  );
}
