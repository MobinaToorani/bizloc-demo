import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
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
          child: Text('Recommended locations', style: text.titleLarge),
        ),
        const SizedBox(height: 2),
        Text(
          'Best fit for your business, space and budget.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        Material(
          color: scheme.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BizlocRadius.card),
            side: BorderSide(color: scheme.outlineVariant),
          ),
          child: Column(
            children: [
              for (var i = 0; i < picks.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                _PickRow(
                  scored: picks[i],
                  place: i + 1,
                  onTap: () => onSelect(picks[i]),
                  onOpen: () => onOpen(picks[i]),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PickRow extends StatelessWidget {
  const _PickRow({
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
    final survival = UiFormat.percent(scored.survival.threeYear);
    return Semantics(
      button: true,
      label:
          'Pick $place: ${scored.location.neighborhood}, '
          '${scored.location.address}. Score ${scored.overall.round()}. '
          '3-year survival $survival.',
      excludeSemantics: true,
      child: InkWell(
        key: Key('top-pick-$place'),
        onTap: onOpen,
        onLongPress: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '$place',
                  style: text.titleLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      scored.location.neighborhood,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      driver == null
                          ? scored.location.address
                          : '${scored.location.address}. ${driver.summary}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ScoreBadge(score: scored.overall, dense: true),
                  const SizedBox(height: 4),
                  Text(
                    '$survival at 3 yrs',
                    style: text.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
