import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/entities.dart';

/// Orders for the full list. The top picks and the map always use the
/// score; sorting only rearranges the list, and every card keeps its
/// score rank.
enum SortOrder {
  bestMatch('Best match'),
  survival('Best 3-yr survival'),
  lowestRent('Lowest rent'),
  fewestCompetitors('Fewest competitors');

  const SortOrder(this.label);

  final String label;

  /// Compares two sites; ties fall back to the score, then the id, so the
  /// order is stable.
  int compare(ScoredLocation a, ScoredLocation b) {
    final primary = switch (this) {
      SortOrder.bestMatch => 0,
      SortOrder.survival => b.survival.threeYear.compareTo(
        a.survival.threeYear,
      ),
      SortOrder.lowestRent => a.location.metrics.monthlyRent.compareTo(
        b.location.metrics.monthlyRent,
      ),
      SortOrder.fewestCompetitors =>
        a.location.metrics.competitorCount.compareTo(
          b.location.metrics.competitorCount,
        ),
    };
    if (primary != 0) return primary;
    final byScore = b.overall.compareTo(a.overall);
    return byScore != 0 ? byScore : a.id.compareTo(b.id);
  }
}

class SortNotifier extends Notifier<SortOrder> {
  @override
  SortOrder build() => SortOrder.bestMatch;

  void set(SortOrder order) => state = order;
}

final sortProvider = NotifierProvider<SortNotifier, SortOrder>(
  SortNotifier.new,
);
