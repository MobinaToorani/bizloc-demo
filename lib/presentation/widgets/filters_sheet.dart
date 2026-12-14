import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/filters_notifier.dart';
import '../format.dart';
import 'app_panel.dart';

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

    final scheme = Theme.of(context).colorScheme;
    final label = text.bodyMedium?.copyWith(fontWeight: FontWeight.w500);
    final value = text.bodyMedium?.copyWith(
      color: scheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    Widget labelRow(String name, String shown) => Padding(
      padding: const EdgeInsets.only(right: 12),
      child: Row(
        children: [
          Expanded(child: Text(name, style: label)),
          Text(shown, style: value),
        ],
      ),
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 8, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPanelHeader(
              title: 'Filters',
              action: TextButton(
                onPressed: filters.isActive ? notifier.reset : null,
                child: const Text('Clear all'),
              ),
            ),
            const SizedBox(height: 12),
            labelRow('Minimum score', '${filters.minScore.round()}'),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Slider(
                key: const Key('min-score-slider'),
                value: filters.minScore,
                max: 90,
                divisions: 18,
                label: '${filters.minScore.round()}',
                onChanged: notifier.setMinScore,
              ),
            ),
            const SizedBox(height: 8),
            labelRow(
              'Maximum rent',
              filters.maxMonthlyRent == null
                  ? 'No limit'
                  : '${UiFormat.money(maxRent)}/mo',
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Slider(
                key: const Key('max-rent-slider'),
                value: maxRent.clamp(1000, ceiling),
                min: 1000,
                max: ceiling,
                divisions: ((ceiling - 1000) / 250).round().clamp(1, 400),
                label: UiFormat.money(maxRent),
                onChanged: (v) =>
                    notifier.setMaxMonthlyRent(v >= ceiling ? null : v),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('hide-zoning-switch'),
              contentPadding: const EdgeInsets.only(right: 7),
              title: Text('Hide zoning conflicts', style: label),
              subtitle: Text(
                'Sites where the business is not allowed',
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              value: filters.hideZoningConflicts,
              onChanged: notifier.setHideZoningConflicts,
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> showFiltersSheet(BuildContext context, double rentCeiling) =>
    showAppPanel(
      context,
      barrierLabel: 'Close filters',
      builder: (_) => FiltersSheet(rentCeiling: rentCeiling),
    );
