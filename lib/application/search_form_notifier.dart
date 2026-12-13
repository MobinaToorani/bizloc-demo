import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/entities.dart';
import 'providers.dart';
import 'weights_notifier.dart';

/// The search screen's form.
class SearchFormState {
  const SearchFormState({
    this.city,
    this.business,
    this.requiredSqFt = SearchFormNotifier.fallbackSqFt,
    this.monthlyBudget = SearchFormNotifier.fallbackBudget,
  });

  final City? city;
  final BusinessProfile? business;
  final int requiredSqFt;
  final double monthlyBudget;

  bool get isComplete => city != null && business != null;

  /// The criteria to search with, or `null` until city and business are set.
  SearchCriteria? toCriteria() {
    if (city == null || business == null) return null;
    return SearchCriteria(
      cityId: city!.id,
      businessTypeId: business!.id,
      requiredSqFt: requiredSqFt,
      monthlyBudget: monthlyBudget,
    );
  }

  SearchFormState copyWith({
    City? city,
    BusinessProfile? business,
    int? requiredSqFt,
    double? monthlyBudget,
  }) =>
      SearchFormState(
        city: city ?? this.city,
        business: business ?? this.business,
        requiredSqFt: requiredSqFt ?? this.requiredSqFt,
        monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      );
}

class SearchFormNotifier extends Notifier<SearchFormState> {
  static const fallbackSqFt = 1500;
  static const fallbackBudget = 5000.0;
  static const minSqFt = 400;
  static const maxSqFt = 8000;
  static const minBudget = 1000.0;
  static const maxBudget = 30000.0;

  /// Default monthly budget for a business: its typical space at about
  /// $40/sq ft/yr, rounded to $250.
  static double defaultBudgetFor(BusinessProfile p) =>
      ((p.typicalSqFt * 40 / 12) / 250).round() * 250.0;

  @override
  SearchFormState build() => const SearchFormState();

  void selectCity(City city) => state = state.copyWith(city: city);

  /// Selecting a business resets space and budget to its typical needs and
  /// clears custom priorities, which were tuned for the previous type.
  void selectBusiness(BusinessProfile business) {
    if (business == state.business) return;
    state = state.copyWith(
      business: business,
      requiredSqFt: business.typicalSqFt.clamp(minSqFt, maxSqFt),
      monthlyBudget: defaultBudgetFor(business).clamp(minBudget, maxBudget),
    );
    ref.read(weightsProvider.notifier).reset();
  }

  void setRequiredSqFt(int sqFt) =>
      state = state.copyWith(requiredSqFt: sqFt.clamp(minSqFt, maxSqFt));

  void setMonthlyBudget(double budget) => state =
      state.copyWith(monthlyBudget: budget.clamp(minBudget, maxBudget));

  /// Fills the form from [criteria] (quick start or a shared link).
  /// Returns `false` if the city or business type is unknown.
  Future<bool> applyCriteria(SearchCriteria criteria) async {
    final cities = await ref.read(citiesProvider.future);
    final types = await ref.read(businessTypesProvider.future);
    final city = cities.where((c) => c.id == criteria.cityId).firstOrNull;
    final business =
        types.where((t) => t.id == criteria.businessTypeId).firstOrNull;
    if (city == null || business == null) return false;
    if (business != state.business) {
      ref.read(weightsProvider.notifier).reset();
    }
    state = SearchFormState(
      city: city,
      business: business,
      requiredSqFt: criteria.requiredSqFt,
      monthlyBudget: criteria.monthlyBudget,
    );
    return true;
  }

  /// The "Try Houston coffee shop" demo search.
  static const quickStartCriteria = SearchCriteria(
    cityId: 'houston',
    businessTypeId: 'coffee_shop',
    requiredSqFt: 1800,
    monthlyBudget: 6000,
  );
}

final searchFormProvider =
    NotifierProvider<SearchFormNotifier, SearchFormState>(
  SearchFormNotifier.new,
);
