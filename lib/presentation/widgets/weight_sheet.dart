import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/providers.dart';
import '../../application/weights_notifier.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import 'app_panel.dart';
import 'business_icons.dart';

/// "Adjust priorities": one slider per factor. Rankings update live.
class WeightSheet extends ConsumerWidget {
  const WeightSheet({super.key, required this.business});

  final BusinessProfile business;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overrides = ref.watch(weightsProvider);
    final scorer = ref.watch(locationScorerProvider);
    final weights = scorer.effectiveWeights(business, overrides);
    final shares = scorer.normalizedWeights(business, overrides);
    final notifier = ref.read(weightsProvider.notifier);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppPanelHeader(
              title: 'Adjust priorities',
              subtitle:
                  'Defaults are tuned for a ${business.name.toLowerCase()}. '
                  'Rankings re-sort live as you move a slider.',
              action: TextButton(
                key: const Key('reset-weights'),
                onPressed: overrides.isEmpty ? null : notifier.reset,
                child: const Text('Reset'),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final factor in scorer.factors)
                    _WeightRow(
                      factorId: factor.id,
                      label: factor.label,
                      weight: weights[factor.id]!,
                      share: shares[factor.id]!,
                      changed: overrides.containsKey(factor.id),
                      onChanged: (v) => notifier.setWeight(factor.id, v),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeightRow extends StatelessWidget {
  const _WeightRow({
    required this.factorId,
    required this.label,
    required this.weight,
    required this.share,
    required this.changed,
    required this.onChanged,
  });

  final String factorId;
  final String label;
  final double weight;
  final double share;
  final bool changed;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(top: 4, right: 12),
      child: Row(
        children: [
          Icon(factorIcon(factorId), size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 12),
          SizedBox(
            width: 168,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                fontWeight: changed ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Slider(
              key: Key('weight-slider-$factorId'),
              value: weight,
              min: WeightsNotifier.minWeight,
              max: WeightsNotifier.maxWeight,
              divisions: 12,
              label: UiFormat.weight(weight),
              semanticFormatterCallback: (v) =>
                  '$label weight ${UiFormat.weight(v)}',
              onChanged: onChanged,
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              UiFormat.percent(share),
              textAlign: TextAlign.end,
              style: TextStyle(
                color: scheme.onSurfaceVariant,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the weight sheet: over the results column on wide screens (so the
/// map stays visible while the list re-sorts), a bottom sheet on phones.
Future<void> showWeightSheet(BuildContext context, BusinessProfile business) =>
    showAppPanel(
      context,
      barrierLabel: 'Close priorities',
      builder: (_) => WeightSheet(business: business),
    );
