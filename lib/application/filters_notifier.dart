import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/entities.dart';

/// Result filters. They hide locations; they never change scores.
class FiltersState {
  const FiltersState({
    this.minScore = 0,
    this.hideZoningConflicts = false,
    this.maxMonthlyRent,
  });

  final double minScore;
  final bool hideZoningConflicts;

  /// `null` means no limit.
  final double? maxMonthlyRent;

  bool get isActive =>
      minScore > 0 || hideZoningConflicts || maxMonthlyRent != null;

  int get activeCount =>
      (minScore > 0 ? 1 : 0) +
      (hideZoningConflicts ? 1 : 0) +
      (maxMonthlyRent != null ? 1 : 0);

  bool accepts(ScoredLocation s) {
    if (s.overall < minScore) return false;
    if (hideZoningConflicts && s.isGated) return false;
    final maxRent = maxMonthlyRent;
    if (maxRent != null && s.location.metrics.monthlyRent > maxRent) {
      return false;
    }
    return true;
  }
}

class FiltersNotifier extends Notifier<FiltersState> {
  @override
  FiltersState build() => const FiltersState();

  void setMinScore(double value) => state = FiltersState(
        minScore: value.clamp(0, 100).toDouble(),
        hideZoningConflicts: state.hideZoningConflicts,
        maxMonthlyRent: state.maxMonthlyRent,
      );

  void setHideZoningConflicts(bool value) => state = FiltersState(
        minScore: state.minScore,
        hideZoningConflicts: value,
        maxMonthlyRent: state.maxMonthlyRent,
      );

  /// Pass `null` to remove the rent limit.
  void setMaxMonthlyRent(double? value) => state = FiltersState(
        minScore: state.minScore,
        hideZoningConflicts: state.hideZoningConflicts,
        maxMonthlyRent: value,
      );

  void reset() => state = const FiltersState();
}

final filtersProvider = NotifierProvider<FiltersNotifier, FiltersState>(
  FiltersNotifier.new,
);
