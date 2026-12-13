import 'dart:math' as math;

import '../../entities/entities.dart';
import '../score_factor.dart';
import 'format.dart';

/// Whether the space fits and the rent fits the budget.
///
/// Math:
/// * `ratio = monthlyRent / monthlyBudget`, where monthly rent is
///   `availableSqFt * rentPerSqFtYear / 12`.
/// * Rent score is 100 when `ratio <= 0.7`, falls linearly to 0 at
///   `ratio >= 1.5`.
/// * Space penalty: if the unit is smaller than required, subtract
///   `150 * shortfall`, where `shortfall = (required - available) / required`
///   (a 20% shortfall costs 30 points).
class SpaceAndRentFactor extends ScoreFactor {
  const SpaceAndRentFactor();

  static const comfortableRatio = 0.7;
  static const maxRatio = 1.5;

  @override
  String get id => FactorIds.spaceRent;

  @override
  String get label => 'Space & rent';

  /// Positive wording when the score helps (>= 60), negative otherwise, so
  /// survival drivers read naturally ("Rent fits budget +3 pts").
  static String _summary(double score, double ratio, double shortfall) {
    if (score >= 60) return 'Rent fits budget';
    if (ratio > 1) return 'High rent';
    if (shortfall > 0) return 'Space too small';
    return 'Tight budget';
  }

  @override
  FactorScore evaluate(LocationMetrics m, BusinessProfile p, ScoringContext c) {
    final budget = math.max(c.monthlyBudget, 1.0);
    final rent = m.monthlyRent;
    final ratio = rent / budget;
    final rentScore = ratio <= comfortableRatio
        ? 100.0
        : 100 * (maxRatio - ratio) / (maxRatio - comfortableRatio);

    final required = math.max(c.requiredSqFt, 1);
    final shortfall =
        math.max(0, required - m.availableSqFt) / required.toDouble();
    final score = FactorMath.clampScore(rentScore - 150 * shortfall);

    final warnings = <String>[];
    if (shortfall > 0) {
      warnings.add(
        'Space is too small: ${Fmt.thousands(m.availableSqFt)} sq ft '
        'available, you need ${Fmt.thousands(c.requiredSqFt)}.',
      );
    }
    if (ratio > 1) {
      warnings.add(
        'Over budget: about ${Fmt.dollars(rent)}/mo vs. your '
        '${Fmt.dollars(c.monthlyBudget)} budget.',
      );
    }

    return FactorScore(
      score: score,
      explanation:
          '${Fmt.thousands(m.availableSqFt)} sq ft at '
          '\$${m.rentPerSqFtYear.toStringAsFixed(0)}/sq ft/yr is about '
          '${Fmt.dollars(rent)}/mo, ${(ratio * 100).round()}% of your budget'
          '${shortfall > 0 ? ', and smaller than you need' : ''}.',
      summary: _summary(score, ratio, shortfall),
      warning: warnings.isEmpty ? null : warnings.join(' '),
    );
  }
}
