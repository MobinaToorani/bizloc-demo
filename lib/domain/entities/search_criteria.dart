/// What the user asked for on the search screen.
class SearchCriteria {
  const SearchCriteria({
    required this.cityId,
    required this.businessTypeId,
    required this.requiredSqFt,
    required this.monthlyBudget,
  });

  final String cityId;
  final String businessTypeId;
  final int requiredSqFt;
  final double monthlyBudget;

  /// Encodes the criteria as URL query parameters so results can be
  /// refreshed and shared.
  Map<String, String> toQuery() => {
        'city': cityId,
        'type': businessTypeId,
        'sqft': '$requiredSqFt',
        'budget': monthlyBudget.round().toString(),
      };

  /// Parses [toQuery] output. Returns `null` if anything is missing.
  static SearchCriteria? fromQuery(Map<String, String> query) {
    final city = query['city'];
    final type = query['type'];
    final sqft = int.tryParse(query['sqft'] ?? '');
    final budget = double.tryParse(query['budget'] ?? '');
    if (city == null || type == null || sqft == null || budget == null) {
      return null;
    }
    return SearchCriteria(
      cityId: city,
      businessTypeId: type,
      requiredSqFt: sqft,
      monthlyBudget: budget,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is SearchCriteria &&
      other.cityId == cityId &&
      other.businessTypeId == businessTypeId &&
      other.requiredSqFt == requiredSqFt &&
      other.monthlyBudget == monthlyBudget;

  @override
  int get hashCode =>
      Object.hash(cityId, businessTypeId, requiredSqFt, monthlyBudget);
}
