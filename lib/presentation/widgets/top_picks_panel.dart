import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import '../format.dart';
import 'score_ring.dart';

/// "Recommended locations": the top three picks above the ranked list.
class TopPicksPanel extends StatelessWidget {
  const TopPicksPanel({
    super.key,
    required this.picks,
    required this.onOpen,
    required this.onSelect,
  });

  final List<ScoredLocation> picks;
  final ValueChanged<ScoredLocation> onOpen;
  final ValueChanged<ScoredLocation> onSelect;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Row(
            children: [
              Icon(Icons.auto_awesome, color: scheme.tertiary, size: 20),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Recommended locations',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Best overall fit for your business, space and budget.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 150,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: picks.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) => _PickCard(
              scored: picks[i],
              place: i + 1,
              onTap: () => onSelect(picks[i]),
              onOpen: () => onOpen(picks[i]),
            ),
          ),
        ),
      ],
    );
  }
}

class _PickCard extends StatelessWidget {
  const _PickCard({
    required this.scored,
    required this.place,
    required this.onTap,
    required this.onOpen,
  });

  final ScoredLocation scored;
  final int place;
  final VoidCallback onTap;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final driver = scored.survival.drivers.isEmpty
        ? null
        : scored.survival.drivers.first;
    return SizedBox(
      width: 200,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('top-pick-$place'),
          onTap: onOpen,
          onLongPress: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: scheme.tertiary,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#$place pick',
                        style: TextStyle(
                          color: scheme.onTertiary,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    const Spacer(),
                    ScoreBadge(score: scored.overall, dense: true),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  scored.location.neighborhood,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                Text(
                  scored.location.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
                const Spacer(),
                Text(
                  '3-yr survival ${UiFormat.percent(scored.survival.threeYear)}',
                  style: text.labelMedium?.copyWith(
                    color: scheme.secondary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (driver != null)
                  Text(
                    driver.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
