import 'package:bizloc_demo/presentation/widgets/demographics_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'test_app.dart';

void main() {
  testWidgets('new analysis screen meets tap target and label guidelines', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpBizlocApp(tester);
    await tester.tap(find.byKey(const Key('edit-search')));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('results screen labels pins, rings and cards', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpBizlocApp(tester);
    expect(
      find.bySemanticsLabel(RegExp(r'Rank 1, [^\n]*3-year survival \d+%')),
      findsOneWidget,
    );
    // Map markers are labeled whether they are single pins or clusters.
    expect(
      find.bySemanticsLabel(
        RegExp(r'Score \d+, grade [A-F]$|\d+ locations, best score \d+'),
      ),
      findsWidgets,
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

    await tester.tap(find.byKey(const Key('top-pick-1')));
    await tester.pumpAndSettle();
    expect(
      find.bySemanticsLabel(RegExp(r'^Location score \d+ out of 100, grade')),
      findsOneWidget,
    );
    await tester.ensureVisible(find.byType(AgeMixChart));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(r'^Age chart\.')), findsOneWidget);
    handle.dispose();
  });

  testWidgets('light theme text meets contrast guideline', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpBizlocApp(tester);
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });
}
