import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../application/weights_notifier.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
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
    final text = Theme.of(context).textTheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Adjust priorities', style: text.titleLarge),
                ),
                TextButton(
                  key: const Key('reset-weights'),
                  onPressed: overrides.isEmpty ? null : notifier.reset,
                  child: const Text('Reset'),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            Text(
              'Defaults are tuned for a ${business.name.toLowerCase()}. '
              'Rankings re-sort live as you move a slider.',
              style: text.bodySmall,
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
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(factorIcon(factorId), size: 20),
          const SizedBox(width: 10),
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: changed ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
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
            width: 44,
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

/// Opens the weight sheet: a side panel over the map on wide screens (so
/// the list stays visible while it re-sorts), a bottom sheet on phones.
Future<void> showWeightSheet(BuildContext context, BusinessProfile business) {
  final wide = MediaQuery.sizeOf(context).width >= 900;
  if (!wide) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      barrierColor: Colors.black26,
      builder: (_) => WeightSheet(business: business),
    );
  }
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close priorities',
    barrierColor: Colors.black12,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (context, _, _) => Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Material(
          elevation: 1,
          color: Theme.of(context).colorScheme.surfaceContainerLowest,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BizlocRadius.sheet),
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: 460,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: WeightSheet(business: business),
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (context, animation, _, child) => SlideTransition(
      position: Tween(
        begin: const Offset(-0.1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: FadeTransition(opacity: animation, child: child),
    ),
  );
}
