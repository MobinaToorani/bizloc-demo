import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/scoring/factors/factors.dart';
import 'package:bizloc_demo/domain/scoring/factors/format.dart';
import 'package:bizloc_demo/domain/scoring/score_factor.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  final profile = testProfile();

  double scoreOf(
    ScoreFactor f,
    LocationMetrics m, [
    BusinessProfile? p,
    ScoringContext c = testContext,
  ]) => f.evaluate(m, p ?? profile, c).score;

  group('every factor stays within 0..100', () {
    final extremes = <String, LocationMetrics>{
      'all zeros': testMetrics(
        population: 0,
        density: 0,
        income: 0,
        crime: 0,
        footTraffic: 0,
        competitorCount: 0,
        availableSqFt: 0,
        rentPerSqFtYear: 0,
      ),
      'huge values': testMetrics(
        population: 10000000,
        density: 1e7,
        income: 1e9,
        crime: 100,
        footTraffic: 100,
        competitorCount: 500,
        competitorRating: 5,
        availableSqFt: 1000000,
        rentPerSqFtYear: 1000,
      ),
      'out of range inputs': testMetrics(
        population: 1,
        density: 1,
        income: 1,
        crime: 250,
        footTraffic: -40,
        competitorCount: 40,
        competitorRating: 1,
        availableSqFt: 1,
        rentPerSqFtYear: 0.01,
        ageMix: const AgeMix(young: 0, middle: 0, senior: 1),
        householdMix: const HouseholdMix(
          familiesWithKids: 1,
          students: 1,
          retirees: 1,
        ),
      ),
    };
    final contexts = [
      testContext,
      const ScoringContext(requiredSqFt: 0, monthlyBudget: 0),
      const ScoringContext(requiredSqFt: 100000, monthlyBudget: 1e9),
    ];
    final profiles = [
      profile,
      testProfile(householdFocus: HouseholdSegment.familiesWithKids),
      testProfile(allowedZoning: {}),
    ];

    for (final factor in ScoreFactors.all) {
      test(factor.id, () {
        for (final m in extremes.values) {
          for (final c in contexts) {
            for (final p in profiles) {
              final r = factor.evaluate(m, p, c);
              expect(r.score, inInclusiveRange(0, 100));
              expect(r.explanation, isNotEmpty);
              expect(r.summary, isNotEmpty);
            }
          }
        }
      });
    }
  });

  test('factor ids are unique and labels are set', () {
    final ids = ScoreFactors.all.map((f) => f.id).toSet();
    expect(ids, hasLength(ScoreFactors.all.length));
    expect(ScoreFactors.all.length, 8);
    for (final f in ScoreFactors.all) {
      expect(f.label, isNotEmpty);
    }
  });

  group('DemographicFitFactor', () {
    const f = DemographicFitFactor();

    test('identical age mix scores 100', () {
      expect(scoreOf(f, testMetrics(ageMix: profile.targetAgeMix)), 100);
    });

    test('similarity of 0.6 (TVD 0.4) scores 0', () {
      // Target is 0.5 / 0.35 / 0.15; move 0.4 from young to senior.
      final m = testMetrics(
        ageMix: const AgeMix(young: 0.1, middle: 0.35, senior: 0.55),
      );
      expect(scoreOf(f, m), closeTo(0, 1e-9));
    });

    test('household focus adds a bonus where that segment is common', () {
      final daycare = testProfile(
        householdFocus: HouseholdSegment.familiesWithKids,
      );
      const mix = AgeMix(young: 0.4, middle: 0.4, senior: 0.2);
      final few = testMetrics(
        ageMix: mix,
        householdMix: const HouseholdMix(
          familiesWithKids: 0.1,
          students: 0.1,
          retirees: 0.1,
        ),
      );
      final many = testMetrics(
        ageMix: mix,
        householdMix: const HouseholdMix(
          familiesWithKids: 0.45,
          students: 0.1,
          retirees: 0.1,
        ),
      );
      expect(scoreOf(f, many, daycare), greaterThan(scoreOf(f, few, daycare)));
      expect(
        f.evaluate(many, daycare, testContext).explanation,
        contains('Families with kids'),
      );
    });
  });

  group('IncomeFactor', () {
    const f = IncomeFactor();

    test('peaks at the ideal income', () {
      expect(scoreOf(f, testMetrics(income: 80000)), closeTo(100, 1e-9));
    });

    test('is asymmetric: below the ideal hurts more than above', () {
      final below = scoreOf(f, testMetrics(income: 80000 / 1.5));
      final above = scoreOf(f, testMetrics(income: 80000 * 1.5));
      expect(above, greaterThan(below));
    });

    test('decreases monotonically away from the ideal', () {
      var previous = 101.0;
      for (final income in [80000, 70000, 55000, 40000, 25000, 10000]) {
        final s = scoreOf(f, testMetrics(income: income.toDouble()));
        expect(s, lessThanOrEqualTo(previous));
        previous = s;
      }
      previous = 101.0;
      for (final income in [80000, 100000, 140000, 200000, 400000]) {
        final s = scoreOf(f, testMetrics(income: income.toDouble()));
        expect(s, lessThanOrEqualTo(previous));
        previous = s;
      }
    });
  });

  group('CompetitionFactor', () {
    const f = CompetitionFactor();

    test('no competitors scores 100', () {
      expect(scoreOf(f, testMetrics(competitorCount: 0)), 100);
    });

    test('more competitors never raises the score', () {
      var previous = 101.0;
      for (var n = 0; n <= 30; n++) {
        final s = scoreOf(f, testMetrics(competitorCount: n));
        expect(s, lessThanOrEqualTo(previous), reason: '$n competitors');
        previous = s;
      }
    });

    test('matches the formula', () {
      // 5 competitors / 25,000 people = 2 per 10k; tolerance 2.5.
      final s = scoreOf(f, testMetrics(competitorCount: 5));
      expect(s, closeTo(100 * 0.48675225595997168, 1e-9)); // exp(-0.72)
    });
  });

  group('CompetitorQualityFactor', () {
    const f = CompetitorQualityFactor();

    test('scores 85 when there are no competitors', () {
      expect(scoreOf(f, testMetrics(competitorCount: 0)), 85);
    });

    test('higher competitor ratings never raise the score', () {
      var previous = 101.0;
      for (var r = 1.0; r <= 5.0; r += 0.25) {
        final s = scoreOf(f, testMetrics(competitorRating: r));
        expect(s, lessThanOrEqualTo(previous));
        previous = s;
      }
    });

    test('matches the formula', () {
      expect(
        scoreOf(f, testMetrics(competitorRating: 3.9)),
        closeTo((4.8 - 3.9) / 1.8 * 100, 1e-9),
      );
    });
  });

  group('DensityTrafficFactor', () {
    const f = DensityTrafficFactor();

    test('ideal density with full traffic scores 100', () {
      expect(
        scoreOf(f, testMetrics(density: 8000, footTraffic: 100)),
        closeTo(100, 1e-9),
      );
    });

    test('more foot traffic never lowers the score', () {
      var previous = -1.0;
      for (var t = 0; t <= 100; t += 10) {
        final s = scoreOf(f, testMetrics(footTraffic: t.toDouble()));
        expect(s, greaterThanOrEqualTo(previous));
        previous = s;
      }
    });

    test('half and double the ideal density score the same', () {
      expect(
        scoreOf(f, testMetrics(density: 4000)),
        closeTo(scoreOf(f, testMetrics(density: 16000)), 1e-9),
      );
    });
  });

  group('SafetyFactor', () {
    const f = SafetyFactor();

    test('higher crime never raises safety', () {
      var previous = 101.0;
      for (var crime = 0; crime <= 100; crime += 5) {
        final s = scoreOf(f, testMetrics(crime: crime.toDouble()));
        expect(s, lessThanOrEqualTo(previous));
        previous = s;
      }
    });

    test('is 100 minus the crime index', () {
      expect(scoreOf(f, testMetrics(crime: 37)), 63);
    });
  });

  group('SpaceAndRentFactor', () {
    const f = SpaceAndRentFactor();

    test('rent at or under 70% of budget scores 100', () {
      // 1500 * 24 / 12 = 3000 = 50% of 6000.
      final r = f.evaluate(
        testMetrics(rentPerSqFtYear: 24),
        profile,
        testContext,
      );
      expect(r.score, 100);
      expect(r.warning, isNull);
    });

    test('rent at 150% of budget scores 0 and warns', () {
      // 1500 * 72 / 12 = 9000 = 150% of 6000.
      final r = f.evaluate(
        testMetrics(rentPerSqFtYear: 72),
        profile,
        testContext,
      );
      expect(r.score, closeTo(0, 1e-9));
      expect(r.warning, contains('Over budget'));
    });

    test('higher rent never raises the score', () {
      var previous = 101.0;
      for (var rent = 10; rent <= 90; rent += 5) {
        final s = scoreOf(f, testMetrics(rentPerSqFtYear: rent.toDouble()));
        expect(s, lessThanOrEqualTo(previous));
        previous = s;
      }
    });

    test('a space smaller than required is penalized and flagged', () {
      final fits = f.evaluate(
        testMetrics(availableSqFt: 1500, rentPerSqFtYear: 10),
        profile,
        testContext,
      );
      final small = f.evaluate(
        testMetrics(availableSqFt: 1200, rentPerSqFtYear: 10),
        profile,
        testContext,
      );
      expect(small.score, lessThan(fits.score));
      expect(small.score, closeTo(100 - 150 * 0.2, 1e-9));
      expect(small.warning, contains('too small'));
      final tiny = f.evaluate(
        testMetrics(availableSqFt: 900, rentPerSqFtYear: 10),
        profile,
        testContext,
      );
      expect(tiny.summary, 'Space too small');
    });
  });

  group('ZoningFactor', () {
    const f = ZoningFactor();

    test('allowed zoning scores 100 with no gate penalty', () {
      final m = testMetrics(zoning: ZoningType.mixedUse);
      expect(scoreOf(f, m), 100);
      expect(f.gateMultiplier(m, profile), 1.0);
      expect(f.evaluate(m, profile, testContext).warning, isNull);
    });

    test('disallowed zoning scores 0, gates at 0.4 and warns', () {
      final m = testMetrics(zoning: ZoningType.lightIndustrial);
      expect(scoreOf(f, m), 0);
      expect(f.gateMultiplier(m, profile), ZoningFactor.failMultiplier);
      expect(
        f.evaluate(m, profile, testContext).warning,
        contains('Zoning conflict'),
      );
    });
  });

  group('Fmt', () {
    test('formats thousands and dollars', () {
      expect(Fmt.thousands(0), '0');
      expect(Fmt.thousands(999), '999');
      expect(Fmt.thousands(1000), '1,000');
      expect(Fmt.thousands(1234567), '1,234,567');
      expect(Fmt.thousands(-4500), '-4,500');
      expect(Fmt.dollars(72500.4), r'$72,500');
      expect(Fmt.percent(0.456, decimals: 1), '45.6%');
    });
  });
}
