import '../../entities/entities.dart';
import '../score_factor.dart';

/// How well the area's residents match the business's target customers.
///
/// Math:
/// * `similarity = 1 - TVD(areaAgeMix, targetAgeMix)`, where TVD is the
///   total variation distance (half the sum of absolute share differences).
/// * Rescale so similarity 0.6 maps to 0 and 1.0 maps to 100:
///   `base = (similarity - 0.6) / 0.4 * 100`.
/// * If the business targets a household segment (e.g. families for a
///   daycare), add `60 * (areaShare - typicalShare)`, limited to
///   -10..+15 points.
/// * Clamp to 0..100.
class DemographicFitFactor extends ScoreFactor {
  const DemographicFitFactor();

  @override
  String get id => FactorIds.demographics;

  @override
  String get label => 'Customer demographics';

  @override
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c) {
    final similarity = 1 - m.ageMix.totalVariationDistance(p.targetAgeMix);
    final base = (similarity - 0.6) / 0.4 * 100;

    var bonus = 0.0;
    final focus = p.householdFocus;
    if (focus != null) {
      bonus = (60 * (m.householdMix.share(focus) - focus.typicalShare))
          .clamp(-10, 15)
          .toDouble();
    }
    final score = FactorMath.clampScore(base + bonus);

    final matchPct = (similarity * 100).round();
    final dominant = _dominantBand(m.ageMix);
    final parts = <String>[
      '$matchPct% age-mix match with your target customers; '
          'the largest group here is $dominant.',
    ];
    if (focus != null) {
      final share = (m.householdMix.share(focus) * 100).round();
      final typical = (focus.typicalShare * 100).round();
      parts.add(
        '${focus.label} are $share% of households '
        '(typical: $typical%), ${bonus >= 0 ? '+' : ''}${bonus.round()} pts.',
      );
    }

    return FactorScore(
      score: score,
      explanation: parts.join(' '),
      summary: score >= 60 ? 'Strong customer fit' : 'Weak customer fit',
    );
  }

  static String _dominantBand(AgeMix mix) {
    final shares = mix.shares;
    var best = 0;
    for (var i = 1; i < shares.length; i++) {
      if (shares[i] > shares[best]) best = i;
    }
    final pct = (shares[best] * 100).round();
    return 'ages ${AgeMix.bandLabels[best]} ($pct%)';
  }
}
