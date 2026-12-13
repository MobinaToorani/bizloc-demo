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
  });
}
