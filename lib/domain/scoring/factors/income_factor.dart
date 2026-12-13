import '../../entities/entities.dart';
import '../score_factor.dart';
import 'format.dart';

/// How close local household income is to the ideal for the business.
///
/// Math: `x = ln(medianIncome / idealIncome)`, then
/// `score = 100 * exp(-x^2 / (2 * sigma^2))`.
/// The curve is asymmetric: sigma is 0.35 below the ideal and 0.7 above it,
/// because customers with less money than ideal hurt more than customers
/// with more.
class IncomeFactor extends ScoreFactor {
  const IncomeFactor();

  static const sigmaBelow = 0.35;
  static const sigmaAbove = 0.7;

  @override
  String get id => FactorIds.income;

  @override
  String get label => 'Household income';

  @override
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c) {
    final x = FactorMath.safeLn(m.medianIncome / p.idealIncome);
    final sigma = x < 0 ? sigmaBelow : sigmaAbove;
    final score = FactorMath.clampScore(100 * FactorMath.gaussian(x, sigma));

    final ratio = m.medianIncome / p.idealIncome;
    final String relation;
    if (ratio < 0.9) {
      relation = '${((1 - ratio) * 100).round()}% below';
    } else if (ratio > 1.1) {
      relation = '${((ratio - 1) * 100).round()}% above';
    } else {
      relation = 'close to';
    }
    return FactorScore(
      score: score,
      explanation:
          'Median household income is ${Fmt.dollars(m.medianIncome)}, '
          '$relation the ideal ${Fmt.dollars(p.idealIncome)} '
          'for a ${p.name.toLowerCase()}.',
      summary: score >= 60
          ? 'Good income fit'
          : (ratio < 1 ? 'Low local income' : 'Income mismatch'),
    );
  }
}
