/// The user's requirements that factors score against.
class ScoringContext {
  const ScoringContext({
    required this.requiredSqFt,
    required this.monthlyBudget,
  });

  /// Space the user needs, in square feet.
  final int requiredSqFt;

  /// Maximum monthly rent the user wants to pay, in dollars.
  final double monthlyBudget;
}
