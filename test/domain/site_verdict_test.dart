import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/scoring/score_factor.dart';
import 'package:bizloc_demo/domain/scoring/site_verdict.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

/// Builds a scored site from factor scores (equal weights).
ScoredLocation _site(
  Map<String, double> scores, {
  double? overall,
  double gate = 1,
  double survival = 0.6,
  int competitors = 3,
}) {
  final weight = 1 / scores.length;
  final factors = [
    for (final e in scores.entries)
      FactorResult(
        factorId: e.key,
        label: e.key,
        score: e.value,
        weight: weight,
        explanation: '',
        summary: '',
      ),
  ];
  final avg = scores.values.reduce((a, b) => a + b) / scores.length;
  return ScoredLocation(
    location: testLocation(
      'x',
      testMetrics(
        competitors: [for (var i = 0; i < competitors; i++) testCompetitor(i)],
      ),
    ),
    overall: overall ?? avg * gate,
    factors: factors,
    warnings: const [],
    gateMultiplier: gate,
    survival: SurvivalEstimate(
      oneYear: 0.8,
      threeYear: survival,
      fiveYear: 0.5,
      baselineOneYear: 0.8,
      baselineThreeYear: 0.55,
      baselineFiveYear: 0.45,
      drivers: const [],
    ),
  );
}

void main() {
  const allGood = {
    FactorIds.demographics: 70.0,
    FactorIds.income: 70.0,
    FactorIds.competition: 70.0,
    FactorIds.competitorQuality: 70.0,
    FactorIds.densityTraffic: 70.0,
    FactorIds.safety: 70.0,
    FactorIds.spaceRent: 70.0,
    FactorIds.zoning: 100.0,
  };

  test('names the two biggest strengths and the costliest concern', () {
    final v = SiteVerdict.of(
      _site({
        ...allGood,
        FactorIds.densityTraffic: 95,
        FactorIds.competition: 85,
        FactorIds.safety: 40,
      }),
    );
    expect(v.strengths, [FactorIds.densityTraffic, FactorIds.competition]);
    expect(v.concern, FactorIds.safety);
    expect(
      v.summary,
      'Busy streets and few direct rivals; crime is above average.',
    );
  });

  test('passing zoning is never listed as a strength', () {
    final v = SiteVerdict.of(_site(allGood));
    expect(v.strengths, isEmpty);
    expect(v.concern, isNull);
    expect(v.summary, contains('no standout'));
  });

  test('a strong score with no weak spot is a strong pick', () {
    final v = SiteVerdict.of(
      _site({
        ...allGood,
        FactorIds.demographics: 90,
        FactorIds.income: 90,
      }, overall: 82),
    );
    expect(v.tone, VerdictTone.strong);
    expect(v.headline, 'Strong pick');
    expect(v.summary, endsWith('with no weak spots.'));
  });

  test(
    'a high score with a concern is a strong pick only with a survival lift',
    () {
      final scores = {...allGood, FactorIds.safety: 40.0};
      expect(SiteVerdict.of(_site(scores, overall: 80)).tone, VerdictTone.good);
      expect(
        SiteVerdict.of(_site(scores, overall: 80, survival: 0.7)).tone,
        VerdictTone.strong,
      );
    },
  );

  test('tone follows the score bands', () {
    expect(SiteVerdict.of(_site(allGood, overall: 70)).tone, VerdictTone.good);
    expect(SiteVerdict.of(_site(allGood, overall: 60)).tone, VerdictTone.mixed);
    expect(SiteVerdict.of(_site(allGood, overall: 50)).tone, VerdictTone.risky);
  });

  test('competition concern quotes the competitor count', () {
    final v = SiteVerdict.of(
      _site({...allGood, FactorIds.competition: 20}, competitors: 9),
    );
    expect(
      v.summary,
      'Nothing stands out, and watch the competition, 9 within a mile.',
    );
  });

  test('a zoning gate overrides everything else', () {
    final v = SiteVerdict.of(
      _site({...allGood, FactorIds.densityTraffic: 99}, gate: 0.4),
    );
    expect(v.tone, VerdictTone.blocked);
    expect(v.headline, 'Not allowed here');
    expect(v.concern, FactorIds.zoning);
  });

  test('rent concern is specific when the search context is known', () {
    final site = _site({...allGood, FactorIds.spaceRent: 30});
    final rent = site.location.metrics.monthlyRent;
    final sqft = site.location.metrics.availableSqFt;
    String concern(ScoringContext c) =>
        SiteVerdict.of(site, context: c).summary;

    expect(
      concern(ScoringContext(requiredSqFt: sqft, monthlyBudget: rent - 500)),
      contains('rent runs \$500/mo over your budget'),
    );
    expect(
      concern(
        ScoringContext(requiredSqFt: sqft + 1200, monthlyBudget: rent * 2),
      ),
      contains('the space is 1,200 sq ft smaller than you need'),
    );
    expect(
      concern(ScoringContext(requiredSqFt: sqft, monthlyBudget: rent / 0.9)),
      contains('rent takes 90% of your budget'),
    );
    expect(SiteVerdict.of(site).summary, contains('is a stretch'));
  });
}
