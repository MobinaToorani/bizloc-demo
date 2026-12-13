import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/filters_notifier.dart';
import '../format.dart';

/// Filters: minimum score, hide zoning conflicts, maximum monthly rent.
class FiltersSheet extends ConsumerWidget {
  const FiltersSheet({super.key, required this.rentCeiling});

  /// Highest rent among the results; the rent slider's upper end.
  final double rentCeiling;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(filtersProvider);
    final notifier = ref.read(filtersProvider.notifier);
    final text = Theme.of(context).textTheme;
    final ceiling = (rentCeiling / 500).ceil() * 500.0;
    final maxRent = filters.maxMonthlyRent ?? ceiling;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.filter_list),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Filters',
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: filters.isActive ? notifier.reset : null,
                  child: const Text('Clear all'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Minimum score: ${filters.minScore.round()}'),
            Slider(
              key: const Key('min-score-slider'),
              value: filters.minScore,
              max: 90,
              divisions: 18,
              label: '${filters.minScore.round()}',
              onChanged: notifier.setMinScore,
            ),
            SwitchListTile(
              key: const Key('hide-zoning-switch'),
              contentPadding: EdgeInsets.zero,
              title: const Text('Hide zoning conflicts'),
              subtitle: const Text('Sites where the business is not allowed'),
              value: filters.hideZoningConflicts,
              onChanged: notifier.setHideZoningConflicts,
            ),
            const SizedBox(height: 8),
            Text(
              filters.maxMonthlyRent == null
                  ? 'Max rent: no limit'
                  : 'Max rent: ${UiFormat.money(maxRent)}/mo',
            ),
            Slider(
              key: const Key('max-rent-slider'),
              value: maxRent.clamp(1000, ceiling),
              min: 1000,
              max: ceiling,
              divisions: ((ceiling - 1000) / 250).round().clamp(1, 400),
              label: UiFormat.money(maxRent),
              onChanged: (v) =>
                  notifier.setMaxMonthlyRent(v >= ceiling ? null : v),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showFiltersSheet(BuildContext context, double rentCeiling) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => FiltersSheet(rentCeiling: rentCeiling),
    );
