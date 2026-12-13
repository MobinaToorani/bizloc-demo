/// Share of adult residents in each age band. The three shares sum to 1.
class AgeMix {
  const AgeMix({
    required this.young,
    required this.middle,
    required this.senior,
  });

  /// Builds a mix from raw weights, normalizing them to sum to 1.
  factory AgeMix.normalized(double young, double middle, double senior) {
    final total = young + middle + senior;
    if (total <= 0) {
      return const AgeMix(young: 1 / 3, middle: 1 / 3, senior: 1 / 3);
    }
    return AgeMix(
      young: young / total,
      middle: middle / total,
      senior: senior / total,
    );
  }

  /// Ages 18-34.
  final double young;

  /// Ages 35-54.
  final double middle;

  /// Ages 55 and over.
  final double senior;

  List<double> get shares => [young, middle, senior];

  static const bandLabels = ['18-34', '35-54', '55+'];

  /// Total variation distance: half the sum of absolute differences.
  /// 0 means identical mixes, 1 means no overlap at all.
  double totalVariationDistance(AgeMix other) =>
      0.5 *
      ((young - other.young).abs() +
          (middle - other.middle).abs() +
          (senior - other.senior).abs());
}

/// Household types a business may target.
enum HouseholdSegment {
  familiesWithKids('Families with kids', 0.28),
  students('Students', 0.10),
  retirees('Retirees', 0.15);

  const HouseholdSegment(this.label, this.typicalShare);

  final String label;

  /// Typical share of households in a U.S. metro area (illustrative).
  final double typicalShare;
}

/// Share of households in each segment. Shares need not sum to 1 because
/// many households are in none of these groups.
class HouseholdMix {
  const HouseholdMix({
    required this.familiesWithKids,
    required this.students,
    required this.retirees,
  });

  final double familiesWithKids;
  final double students;
  final double retirees;

  double share(HouseholdSegment segment) => switch (segment) {
        HouseholdSegment.familiesWithKids => familiesWithKids,
        HouseholdSegment.students => students,
        HouseholdSegment.retirees => retirees,
      };
}
