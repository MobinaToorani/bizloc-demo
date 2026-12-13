import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/scoring/factors/factors.dart';
import 'package:bizloc_demo/domain/scoring/location_scorer.dart';
import 'package:bizloc_demo/domain/scoring/score_factor.dart';
import 'package:bizloc_demo/domain/scoring/survival/logistic_survival_estimator.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

/// A factor that always returns the same score, to test aggregation.
class _ConstantFactor extends ScoreFactor {
  const _ConstantFactor(this.id, this.value);

  @override
  final String id;
  final double value;

  @override
  String get label => id;

  @override
  FactorScore evaluate(
    LocationMetrics m,
    BusinessProfile p,
    ScoringContext c,
  ) => FactorScore(score: value, explanation: 'constant', summary: id);
}

void main() {
  final scorer = LocationScorer(
    survivalEstimator: const LogisticSurvivalEstimator(),
  );
  final profile = testProfile();

  group('weights', () {
    test('normalized weights sum to 1', () {
      final w = scorer.normalizedWeights(profile);
      expect(w.values.reduce((a, b) => a + b), closeTo(1, 1e-12));
      expect(w.keys.toSet(), ScoreFactors.all.map((f) => f.id).toSet());
    });

    test('normalized weights sum to 1 with overrides', () {
      final w = scorer.normalizedWeights(profile, {
        FactorIds.safety: 3,
        FactorIds.income: 0,
      });
      expect(w.values.reduce((a, b) => a + b), closeTo(1, 1e-12));
      expect(w[FactorIds.income], 0);
      expect(w[FactorIds.safety], greaterThan(w[FactorIds.competition]!));
    });

    test('all-zero weights fall back to equal weights', () {
      final zeros = {for (final f in ScoreFactors.all) f.id: 0.0};
      final w = scorer.normalizedWeights(profile, zeros);
      for (final v in w.values) {
        expect(v, closeTo(1 / ScoreFactors.all.length, 1e-12));
      }
    });

    test('negative weights are treated as zero', () {
      final w = scorer.effectiveWeights(profile, {FactorIds.safety: -2});
      expect(w[FactorIds.safety], 0);
    });

    test('missing defaults count as 1.0', () {
      final w = scorer.effectiveWeights(testProfile(weights: const {}));
      expect(w.values, everyElement(1.0));
    });
  });

  group('score', () {
    test('overall is the weighted mean of factor scores', () {
      final custom = LocationScorer(
        survivalEstimator: const LogisticSurvivalEstimator(),
        factors: const [_ConstantFactor('a', 80), _ConstantFactor('b', 40)],
      );
      final p = testProfile(weights: const {'a': 3, 'b': 1});
      final s = custom.score(testLocation('x', testMetrics()), p, testContext);
      expect(s.overall, closeTo((3 * 80 + 1 * 40) / 4, 1e-9));
      final contributions = s.factors.fold<double>(
        0,
        (sum, f) => sum + f.contribution,
      );
      expect(contributions, closeTo(s.overall, 1e-9));
    });

    test('returns all 8 factors with explanations', () {
      final s = scorer.score(
        testLocation('x', testMetrics()),
        profile,
        testContext,
      );
      expect(s.factors, hasLength(8));
      expect(s.factor(FactorIds.safety), isNotNull);
      expect(s.factor('nope'), isNull);
      expect(s.overall, inInclusiveRange(0, 100));
      expect(s.isGated, isFalse);
    });

    test('zoning gate multiplies the overall score by 0.4 and warns', () {
      final ok = scorer.score(
        testLocation('ok', testMetrics(zoning: ZoningType.generalCommercial)),
        profile,
        testContext,
      );
      final bad = scorer.score(
        testLocation('bad', testMetrics(zoning: ZoningType.lightIndustrial)),
        profile,
        testContext,
      );
      expect(bad.isGated, isTrue);
      expect(bad.gateMultiplier, ZoningFactor.failMultiplier);
      final preGate = bad.factors.fold<double>(
        0,
        (sum, f) => sum + f.contribution,
      );
      expect(bad.overall, closeTo(preGate * 0.4, 1e-9));
      expect(bad.overall, lessThan(ok.overall * 0.5));
      expect(bad.warnings.join(), contains('Zoning conflict'));
      expect(ok.warnings, isEmpty);
    });

    test('collects warnings from several factors', () {
      final s = scorer.score(
        testLocation(
          'x',
          testMetrics(
            availableSqFt: 1000,
            rentPerSqFtYear: 90,
            zoning: ZoningType.office,
          ),
        ),
        profile,
        testContext,
      );
      expect(s.warnings, hasLength(2)); // space + zoning
      expect(s.warnings.first, contains('too small'));
      expect(s.warnings.first, contains('Over budget'));
    });
  });

  group('rank', () {
    final safeButPricey = testLocation(
      'safe',
      testMetrics(crime: 5, rentPerSqFtYear: 56),
    );
    final cheapButRisky = testLocation(
      'cheap',
      testMetrics(crime: 75, rentPerSqFtYear: 20),
    );

    test('sorts best first', () {
      final ranked = scorer.rank(
        [cheapButRisky, safeButPricey],
        profile,
        testContext,
      );
      expect(ranked.first.overall, greaterThanOrEqualTo(ranked.last.overall));
    });

    test('weight overrides change the ranking', () {
      final safetyFirst = scorer.rank(
        [cheapButRisky, safeButPricey],
        profile,
        testContext,
        weightOverrides: {FactorIds.safety: 3, FactorIds.spaceRent: 0},
      );
      final rentFirst = scorer.rank(
        [cheapButRisky, safeButPricey],
        profile,
        testContext,
        weightOverrides: {FactorIds.safety: 0, FactorIds.spaceRent: 3},
      );
      expect(safetyFirst.first.id, 'safe');
      expect(rentFirst.first.id, 'cheap');
    });

    test('ties break on id for a stable order', () {
      final a = testLocation('a', testMetrics());
      final b = testLocation('b', testMetrics());
      final ranked = scorer.rank([b, a], profile, testContext);
      expect(ranked.map((s) => s.id), ['a', 'b']);
    });
  });

  group('Grade', () {
    test('maps score bands to letters', () {
      expect(Grade.forScore(100), Grade.a);
      expect(Grade.forScore(80), Grade.a);
      expect(Grade.forScore(79.9), Grade.b);
      expect(Grade.forScore(70), Grade.b);
      expect(Grade.forScore(65), Grade.c);
      expect(Grade.forScore(55), Grade.d);
      expect(Grade.forScore(49.9), Grade.f);
      expect(Grade.forScore(0), Grade.f);
    });
  });
}
