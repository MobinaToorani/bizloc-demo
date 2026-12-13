/// What a single factor returns for one location.
class FactorScore {
  const FactorScore({
    required this.score,
    required this.explanation,
    required this.summary,
    this.warning,
  });

  /// 0-100, higher is better for the business.
  final double score;

  /// Plain-English reason for the score, shown in the breakdown.
  final String explanation;

  /// Two or three words for driver chips, e.g. "Low competition".
  final String summary;

  /// Shown prominently when something needs the user's attention.
  final String? warning;
}

/// A factor's score placed in the context of the overall rating.
class FactorResult {
  const FactorResult({
    required this.factorId,
    required this.label,
    required this.score,
    required this.weight,
    required this.explanation,
    required this.summary,
  });

  final String factorId;
  final String label;
  final double score;

  /// Normalized weight; the weights of all factors sum to 1.
  final double weight;
  final String explanation;
  final String summary;

  /// Points this factor adds to the (pre-gate) overall score.
  double get contribution => weight * score;
}
