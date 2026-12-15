import 'package:bizloc_demo/app/app.dart';
import 'package:bizloc_demo/app/router.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

/// Titles of every step, read by pressing Next until the tour ends on
/// "The full picture".
Future<List<String>> walkTour(WidgetTester tester) async {
  final titles = <String>[];
  for (var i = 0; i < 20; i++) {
    final card = find.byKey(const Key('tour-card'));
    expect(card, findsOneWidget);
    final title = tester
        .widgetList<Text>(
          find.descendant(of: card, matching: find.byType(Text)),
        )
        .map((t) => t.data)
        .elementAt(1)!;
    titles.add(title);
    if (title == 'The full picture') break;
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
  }
  return titles;
}

void main() {
  testWidgets('the tour walks every feature and ends on a site', (
    tester,
  ) async {
    await pumpBizlocApp(tester);
    await tester.tap(find.byKey(const Key('start-tour')));
    await tester.pumpAndSettle();

    final titles = await walkTour(tester);
    expect(titles, [
      'A quick tour',
      'Your search',
      'Every site on the map',
      'Legend and density',
      'Recommended locations',
      'Every site, ranked',
      'Find it on the map',
      'Sort',
      'Your priorities',
      'Filters',
      'Compare',
      'The full picture',
    ]);
    expect(find.text('12 of 12'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tour-action')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tour-card')), findsNothing);
    expect(find.textContaining('Ranked 1 of'), findsOneWidget);
  });

  testWidgets('the tour spotlights the callout for the top site', (
    tester,
  ) async {
    await pumpBizlocApp(tester);
    await tester.tap(find.byKey(const Key('start-tour')));
    await tester.pumpAndSettle();
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
    }
    expect(find.text('Find it on the map'), findsOneWidget);
    expect(find.byKey(const Key('site-callout')), findsOneWidget);

    // The next step closes the callout again.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('site-callout')), findsNothing);
  });

  testWidgets('Back, Escape and the close button end or rewind the tour', (
    tester,
  ) async {
    await pumpBizlocApp(tester);
    await tester.tap(find.byKey(const Key('start-tour')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tour-back')), findsNothing);

    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(find.text('Your search'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tour-back')));
    await tester.pumpAndSettle();
    expect(find.text('A quick tour'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tour-card')), findsNothing);

    await tester.tap(find.byKey(const Key('start-tour')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tour-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tour-card')), findsNothing);

    // Keyboard shortcuts work again once the tour is over.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('site-callout')), findsOneWidget);
  });

  testWidgets('on a phone the tour skips the map callout', (tester) async {
    await pumpBizlocApp(tester, size: const Size(390, 844));
    await tester.tap(find.byKey(const Key('start-tour')));
    await tester.pumpAndSettle();

    final titles = await walkTour(tester);
    expect(titles, hasLength(11));
    expect(titles, isNot(contains('Find it on the map')));
    await tester.tap(find.byKey(const Key('tour-next')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tour-card')), findsNothing);
  });

  testWidgets('a ?tour=1 link starts the tour', (tester) async {
    await pumpBizlocApp(tester);
    ProviderScope.containerOf(tester.element(find.byType(BizlocApp)))
        .read(routerProvider)
        .go('/?tour=1');
    await tester.pumpAndSettle();
    expect(find.text('A quick tour'), findsOneWidget);
  });
}
