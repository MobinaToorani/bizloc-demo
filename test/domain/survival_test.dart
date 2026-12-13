import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/scoring/location_scorer.dart';
import 'package:bizloc_demo/domain/scoring/score_factor.dart';
import 'package:bizloc_demo/domain/scoring/survival/logistic_survival_estimator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  const estimator = LogisticSurvivalEstimator();
  const baseline = SurvivalCurve(oneYear: 0.8, threeYear: 0.55, fiveYear: 0.45);

  SurvivalEstimate at(double score, [List<FactorResult> factors = const []]) =>
      estimator.estimate(
        overallScore: score,
        baseline: baseline,
        factors: factors,
      );

  test('a score of 60 returns the industry baseline', () {
    final e = at(60);
    expect(e.oneYear, closeTo(0.8, 1e-9));
    expect(e.threeYear, closeTo(0.55, 1e-9));
    expect(e.fiveYear, closeTo(0.45, 1e-9));
    expect(e.baselineThreeYear, 0.55);
  });

  test('survival increases with score at every horizon', () {
    var prev = at(0);
    for (var s = 5; s <= 100; s += 5) {
      final e = at(s.toDouble());
      expect(e.oneYear, greaterThan(prev.oneYear));
      expect(e.threeYear, greaterThan(prev.threeYear));
      expect(e.fiveYear, greaterThan(prev.fiveYear));
      prev = e;
    }
  });

  test('matches the logistic formula', () {
    // logit(0.55) + 0.35 * (80 - 60) / 10 = 0.2007 + 0.7
    final e = at(80);
    expect(e.threeYear, closeTo(0.71114, 1e-4));
  });

  test('survival stays a probability and keeps the curve shape', () {
    for (final s in [0.0, 50.0, 100.0]) {
      final e = at(s);
      for (final p in [e.oneYear, e.threeYear, e.fiveYear]) {
        expect(p, inExclusiveRange(0, 1));
      }
      expect(e.oneYear, greaterThan(e.threeYear));
      expect(e.threeYear, greaterThan(e.fiveYear));
    }
  });

  test('returns at most 3 drivers, largest effect first', () {
    final scorer = LocationScorer(survivalEstimator: estimator);
    final s = scorer.score(
      // Every factor sits near the neutral 60 except: no competitors
      // (competition 100, ratings 85) and rent far over budget (space 0).
      testLocation(
        'x',
        testMetrics(
          competitorCount: 0,
          rentPerSqFtYear: 70,
          crime: 40,
          income: 56170,
          footTraffic: 0,
          ageMix: const AgeMix(young: 0.34, middle: 0.35, senior: 0.31),
        ),
      ),
      testProfile(),
      testContext,
    );
    final drivers = s.survival.drivers;
    expect(drivers.length, lessThanOrEqualTo(3));
    expect(drivers, isNotEmpty);
    for (var i = 1; i < drivers.length; i++) {
      expect(
        drivers[i - 1].points.abs(),
        greaterThanOrEqualTo(drivers[i].points.abs()),
      );
    }
    expect(drivers.map((d) => d.factorId), [
      FactorIds.spaceRent,
      FactorIds.competition,
      FactorIds.competitorQuality,
    ]);
    expect(drivers[0].points, lessThan(0));
    expect(drivers[0].label, startsWith('High rent \u2212'));
    expect(drivers[1].label, startsWith('Low competition +'));
  });

  test('a zoning failure shows up as a negative driver', () {
    final scorer = LocationScorer(survivalEstimator: estimator);
    final s = scorer.score(
      testLocation('x', testMetrics(zoning: ZoningType.lightIndustrial)),
      testProfile(),
      testContext,
    );
    final zoning = s.survival.drivers.first;
    expect(zoning.factorId, FactorIds.zoning);
    expect(zoning.points, lessThan(0));
    expect(zoning.label, contains('−'));
  });
}
