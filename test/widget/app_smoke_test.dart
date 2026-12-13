import 'package:bizloc_demo/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app boots to the search screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BizlocApp()));
    await tester.pumpAndSettle();
    expect(find.text('Analyze locations'), findsOneWidget);
  });
}
