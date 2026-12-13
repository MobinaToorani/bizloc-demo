import 'package:bizloc_demo/app/app.dart';
import 'package:bizloc_demo/application/providers.dart';
import 'package:bizloc_demo/data/mock/mock_location_repository.dart';
import 'package:bizloc_demo/domain/repositories/location_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Size;

/// Pumps the whole app with instant sample data and no map tiles.
Future<void> pumpBizlocApp(
  WidgetTester tester, {
  Size size = const Size(1280, 900),
  LocationRepository repository = const MockLocationRepository(
    simulateLatency: false,
  ),
  List<Override> overrides = const [],
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        locationRepositoryProvider.overrideWithValue(repository),
        mapTilesEnabledProvider.overrideWithValue(false),
        ...overrides,
      ],
      child: const BizlocApp(),
    ),
  );
  await tester.pumpAndSettle();
}
