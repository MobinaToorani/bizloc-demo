import 'package:bizloc_demo/app/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app opens on the map and ranked list', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: BizlocApp()));
    await tester.pumpAndSettle();
    expect(find.text('Recommended locations'), findsOneWidget);
    expect(find.textContaining('Coffee shop in Houston'), findsOneWidget);
  });
}
