// Host side of integration_test/perf_test.dart: turns each recorded
// timeline into a summary (frame build and raster times, missed frames)
// and writes it to build/<reportKey>.timeline_summary.json.

import 'package:flutter_driver/flutter_driver.dart' as driver;
import 'package:integration_test/integration_test_driver.dart';

Future<void> main() {
  return integrationDriver(
    responseDataCallback: (data) async {
      if (data == null) return;
      for (final key in const ['list_scroll', 'slider_drag']) {
        final raw = data[key];
        if (raw == null) continue;
        final timeline = driver.Timeline.fromJson(raw as Map<String, dynamic>);
        await driver.TimelineSummary.summarize(timeline)
            .writeTimelineToFile(key, pretty: true, includeSummary: true);
      }
    },
  );
}
