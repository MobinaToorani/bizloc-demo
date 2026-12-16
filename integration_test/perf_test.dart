// Frame-timing benchmarks for the two interactions that must stay smooth:
// scrolling the ranked list and dragging a priority slider (which
// re-ranks every site on each frame).
//
// Run on a real device in profile mode, never debug:
//
//   flutter drive --profile \
//     --driver=test_driver/perf_driver.dart \
//     --target=integration_test/perf_test.dart
//
// The driver writes build/<name>.timeline_summary.json for each trace:
// average and worst frame build and raster times, and missed frames.
// Map tiles are switched off so network speed does not affect the numbers.

import 'package:bizloc_demo/app/app.dart';
import 'package:bizloc_demo/application/providers.dart';
import 'package:bizloc_demo/data/mock/mock_location_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpApp(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          locationRepositoryProvider.overrideWithValue(
            const MockLocationRepository(simulateLatency: false),
          ),
          mapTilesEnabledProvider.overrideWithValue(false),
        ],
        child: const BizlocApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('scrolling the ranked list', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const Key('top-pick-1')), findsOneWidget);

    // A point inside the list on both layouts: the left panel on wide
    // screens, the bottom sheet (half the height at start) on phones.
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    final inList = Offset(
      screen.width < 900 ? screen.width / 2 : 220,
      screen.height * 0.8,
    );

    await binding.traceAction(() async {
      // Four drags down the list, then four back up.
      for (var i = 0; i < 8; i++) {
        final dy = i < 4 ? -500.0 : 500.0;
        await tester.timedDragFrom(
          inList,
          Offset(0, dy),
          const Duration(milliseconds: 500),
        );
        await tester.pumpAndSettle();
      }
    }, reportKey: 'list_scroll');
  });

  testWidgets('dragging a priority slider', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const Key('open-weights')));
    await tester.pumpAndSettle();

    final slider = find.byKey(const Key('weight-slider-safety'));
    expect(slider, findsOneWidget);

    await binding.traceAction(() async {
      for (var i = 0; i < 3; i++) {
        await tester.timedDrag(
          slider,
          const Offset(-120, 0),
          const Duration(milliseconds: 600),
        );
        await tester.pumpAndSettle();
        await tester.timedDrag(
          slider,
          const Offset(120, 0),
          const Duration(milliseconds: 600),
        );
        await tester.pumpAndSettle();
      }
    }, reportKey: 'slider_drag');
  });
}
