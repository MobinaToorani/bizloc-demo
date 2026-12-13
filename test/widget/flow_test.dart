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
}
