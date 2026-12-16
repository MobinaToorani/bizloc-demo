# Benchmarks

Two kinds, for two questions:

| Benchmark | Question | Runs on |
|---|---|---|
| `benchmark/scoring_benchmark.dart` | Is re-ranking every site cheap enough to do on each frame of a slider drag? | Dart VM, no device. CI runs it on every pull request with a 5 ms p95 budget. |
| `integration_test/perf_test.dart` | Do list scrolling and slider dragging hit the frame budget on a phone? | A real device in profile mode |

## Scoring

```bash
dart run benchmark/scoring_benchmark.dart              # print results
dart run benchmark/scoring_benchmark.dart --budget-ms 5  # exit 1 if p95 > 5 ms
```

Results on 2026-12-15 (AMD Ryzen 7 6800HS laptop, Linux, Dart 3.14.3 VM, JIT):

| Operation | median | p95 |
|---|---|---|
| Re-score and rank 59 sites (one slider step) | 0.53 ms | 1.03 ms |
| Re-rank plus verdicts for every site | 0.66 ms | 1.19 ms |
| Generate the candidate sites (once per search) | 0.30 ms | 0.65 ms |

One slider step uses about 3% of a 16 ms frame at 60 Hz (about 6% at
120 Hz), which leaves the rest for layout and painting. The 5 ms CI budget
is wide on purpose: CI machines are slower and noisier than a laptop, and
the gate is meant to catch a large regression (an accidental O(n^2), or a
refetch in the slider path), not 10% drift.

These are VM numbers. A release build on a phone runs AOT-compiled code on
a slower CPU, so on-device times differ; the frame benchmark below is the
one that measures what users feel.

## Frames on a device

```bash
flutter drive --profile \
  --driver=test_driver/perf_driver.dart \
  --target=integration_test/perf_test.dart
```

It records two traces, `list_scroll` (eight drags through the ranked list)
and `slider_drag` (dragging the Safety priority back and forth, which
re-ranks the list on every frame), and writes
`build/<trace>.timeline_summary.json` with average, 90th, 99th percentile
and worst frame build and raster times and the number of missed frames.
Map tiles are off so the network does not affect the numbers.

Use a mid-range Android phone and an older iPhone, never an emulator or a
debug build. Device results are not recorded here yet.
