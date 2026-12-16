// Micro-benchmark for the work behind a priority-slider drag: re-scoring
// and re-ranking every candidate site of a search in memory.
//
//   dart run benchmark/scoring_benchmark.dart
//   dart run benchmark/scoring_benchmark.dart --budget-ms 5   # CI gate
//
// The scoring and data code is pure Dart, so this runs on the Dart VM
// without a device. With --budget-ms it exits 1 when the p95 time of the
// re-rank exceeds the budget.

import 'dart:io';

import 'package:bizloc_demo/data/mock/catalogs/business_types.dart';
import 'package:bizloc_demo/data/mock/catalogs/cities.dart';
import 'package:bizloc_demo/data/mock/mock_data_generator.dart';
import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/scoring/location_scorer.dart';
import 'package:bizloc_demo/domain/scoring/score_factor.dart';
import 'package:bizloc_demo/domain/scoring/site_verdict.dart';
import 'package:bizloc_demo/domain/scoring/survival/logistic_survival_estimator.dart';

const _warmup = 300;
const _samples = 2000;

void main(List<String> args) {
  final budgetMs = _budget(args);

  final city = CityCatalog.byId('houston')!;
  const profile = BusinessTypeCatalog.coffeeShop;
  const context = ScoringContext(requiredSqFt: 1800, monthlyBudget: 6000);
  final scorer = LocationScorer(
    survivalEstimator: const LogisticSurvivalEstimator(),
  );
  const generator = MockDataGenerator();
  final sites = generator.candidates(city, profile);

  // A slider drag sends a new weight on every frame; cycle through
  // different overrides so no result can be reused between runs.
  Map<String, double> overrides(int i) => {
    FactorIds.safety: (i % 31) / 10,
    FactorIds.densityTraffic: ((i * 7) % 31) / 10,
  };

  final rerank = _measure((i) {
    scorer.rank(sites, profile, context, weightOverrides: overrides(i));
  });

  final rerankWithVerdicts = _measure((i) {
    final ranked = scorer.rank(
      sites,
      profile,
      context,
      weightOverrides: overrides(i),
    );
    for (final s in ranked) {
      SiteVerdict.of(s, context: context);
    }
  });

  final generate = _measure((_) => generator.candidates(city, profile));

  stdout
    ..writeln('Scoring benchmark: Houston, coffee shop, ${sites.length} sites')
    ..writeln(
      'Dart ${Platform.version.split(' ').first}, '
      '${Platform.operatingSystem}, $_samples samples after $_warmup warm-up',
    )
    ..writeln()
    ..writeln('| Operation | median | p95 | max |')
    ..writeln('| --- | --- | --- | --- |')
    ..writeln(rerank.row('Re-score and rank (one slider step)'))
    ..writeln(rerankWithVerdicts.row('Re-rank plus verdicts for every site'))
    ..writeln(generate.row('Generate the candidate sites (once per search)'));

  if (budgetMs != null) {
    final p95Ms = rerank.p95.inMicroseconds / 1000;
    final ok = p95Ms <= budgetMs;
    stdout
      ..writeln()
      ..writeln(
        'Budget: p95 re-rank ${p95Ms.toStringAsFixed(3)} ms '
        '${ok ? '<=' : '>'} $budgetMs ms: ${ok ? 'PASS' : 'FAIL'}',
      );
    if (!ok) exitCode = 1;
  }
}

double? _budget(List<String> args) {
  final i = args.indexOf('--budget-ms');
  if (i < 0) return null;
  if (i + 1 >= args.length) {
    stderr.writeln('--budget-ms needs a number');
    exit(64);
  }
  return double.parse(args[i + 1]);
}

_Stats _measure(void Function(int i) body) {
  for (var i = 0; i < _warmup; i++) {
    body(i);
  }
  final times = <Duration>[];
  final watch = Stopwatch();
  for (var i = 0; i < _samples; i++) {
    watch
      ..reset()
      ..start();
    body(i);
    watch.stop();
    times.add(watch.elapsed);
  }
  times.sort();
  return _Stats(
    median: times[times.length ~/ 2],
    p95: times[(times.length * 0.95).floor()],
    max: times.last,
  );
}

class _Stats {
  const _Stats({required this.median, required this.p95, required this.max});

  final Duration median;
  final Duration p95;
  final Duration max;

  String row(String label) =>
      '| $label | ${_ms(median)} | ${_ms(p95)} | ${_ms(max)} |';

  static String _ms(Duration d) =>
      '${(d.inMicroseconds / 1000).toStringAsFixed(3)} ms';
}
