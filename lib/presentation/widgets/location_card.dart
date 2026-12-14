import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import 'score_mark.dart';

/// Fixed card height, so the ranked list can animate re-ordering by
/// sliding cards to `rank * extent`.
const double kLocationCardHeight = 178;
const double kLocationCardGap = 12;
const double kLocationCardExtent = kLocationCardHeight + kLocationCardGap;

/// Inner padding shared by the card and its skeleton, so both line up.
const double _pad = 16;
const double _markWidth = 44;

/// One candidate site in the ranked list.
///
/// Layout: a header row (score, name and address, actions) and a
/// three-column grid of key numbers, all hanging off the same left edge.
class LocationCard extends StatelessWidget {
  const LocationCard({
    super.key,
    required this.scored,
    required this.rank,
    this.cohort = const [],
    required this.selected,
    required this.inCompare,
    required this.onTap,
    required this.onOpen,
    required this.onToggleCompare,
  });

  final ScoredLocation scored;
  final int rank;

  /// Scores of every site in the search, for the strip under the score.
  final List<double> cohort;
  final bool selected;
  final bool inCompare;
  final VoidCallback onTap;
  final VoidCallback onOpen;
  final VoidCallback onToggleCompare;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = scored.location;
    final m = l.metrics;
    final avg = m.averageCompetitorRating;
    final hasWarning = scored.warnings.isNotEmpty;
    final warnColor = scored.isGated
        ? BizlocColors.scoreF
        : BizlocColors.scoreD;
    final muted = text.bodySmall?.copyWith(color: scheme.onSurfaceVariant);

    final meta = Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '#$rank',
            style: TextStyle(
              color: scheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: '  ${l.address}'),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: muted,
    );

    return Semantics(
      container: true,
      selected: selected,
      label:
          'Rank $rank, ${l.neighborhood}, ${l.address}. '
          'Score ${scored.overall.round()}, grade ${scored.grade.letter}. '
          '3-year survival ${UiFormat.percent(scored.survival.threeYear)}. '
          '${m.competitorCount} competitors within 1 mile. '
          'Rent ${UiFormat.money(m.monthlyRent)} per month.'
          '${hasWarning ? ' Warning: ${scored.warnings.join(' ')}' : ''}',
      child: Material(
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.card),
          side: BorderSide(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 1.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: kLocationCardHeight,
            child: Padding(
              // The action buttons carry their own 12 px inset, so the
              // right padding is smaller to line their icons up with
              // the grid's right edge.
              padding: const EdgeInsets.fromLTRB(_pad, _pad - 4, 4, _pad),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: 56,
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: SizedBox(
                            width: _markWidth,
                            child: ScoreMark(
                              score: scored.overall,
                              cohort: cohort,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: ExcludeSemantics(
                            child: Tooltip(
                              message: hasWarning
                                  ? scored.warnings.join('\n')
                                  : '',
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(text: l.neighborhood),
                                        if (hasWarning)
                                          WidgetSpan(
                                            alignment:
                                                PlaceholderAlignment.middle,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 6,
                                              ),
                                              child: Icon(
                                                Icons.error_outline,
                                                size: 16,
                                                color: warnColor,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: text.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  meta,
                                ],
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          key: Key('compare-toggle-${scored.id}'),
                          tooltip: inCompare
                              ? 'Remove from compare'
                              : 'Add to compare',
                          isSelected: inCompare,
                          onPressed: onToggleCompare,
                          color: scheme.onSurfaceVariant,
                          icon: const Icon(Icons.compare_arrows, size: 22),
                          selectedIcon: Icon(
                            Icons.check_box,
                            size: 22,
                            color: scheme.primary,
                          ),
                        ),
                        IconButton(
                          key: Key('open-${scored.id}'),
                          tooltip: 'View details',
                          onPressed: onOpen,
                          color: scheme.onSurfaceVariant,
                          icon: const Icon(Icons.chevron_right, size: 22),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.only(right: _pad - 4),
                    child: ExcludeSemantics(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              _Metric(
                                label: 'People / sq mi',
                                value: UiFormat.number(m.densityPerSqMi),
                              ),
                              _Metric(
                                label: 'Median income',
                                value: UiFormat.compactMoney(m.medianIncome),
                              ),
                              _Metric(
                                label: 'Competitors',
                                value: '${m.competitorCount}',
                                note: avg == null
                                    ? null
                                    : 'avg ${avg.toStringAsFixed(1)}',
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _Metric(
                                label: 'Space',
                                value:
                                    '${UiFormat.number(m.availableSqFt)} sq ft',
                              ),
                              _Metric(
                                label: 'Rent',
                                value: '${UiFormat.money(m.monthlyRent)}/mo',
                              ),
                              _Metric(
                                label: '3-yr survival',
                                value: UiFormat.percent(
                                  scored.survival.threeYear,
                                ),
                                note:
                                    'typ. ${UiFormat.percent(scored.survival.baselineThreeYear)}',
                                emphasis: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One cell of the card's number grid: a small label over a value, with an
/// optional note after the value. Each cell takes a third of the width, so
/// the columns line up from card to card.
class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.note,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final String? note;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.1,
            ),
          ),
          const SizedBox(height: 2),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: value),
                if (note != null)
                  TextSpan(
                    text: '  $note',
                    style: text.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: text.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: emphasis ? scheme.primary : scheme.onSurface,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Grey placeholder shaped like a [LocationCard], shown while loading.
class LocationCardSkeleton extends StatefulWidget {
  const LocationCardSkeleton({super.key});

  @override
  State<LocationCardSkeleton> createState() => _LocationCardSkeletonState();
}

class _LocationCardSkeletonState extends State<LocationCardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = Theme.of(context).colorScheme.surfaceContainerHighest;
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(6),
      ),
    );
    Widget cell() => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [bar(64, 10), bar(48, 14)],
      ),
    );
    final scheme = Theme.of(context).colorScheme;
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_pulse),
      child: Container(
        height: kLocationCardHeight,
        padding: const EdgeInsets.fromLTRB(_pad, _pad + 4, _pad, _pad),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(BizlocRadius.card),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: _markWidth,
                  height: 36,
                  decoration: BoxDecoration(
                    color: base,
                    borderRadius: BorderRadius.circular(BizlocRadius.chip),
                  ),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [bar(140, 14), bar(190, 10)],
                ),
              ],
            ),
            const Spacer(),
            Row(children: [cell(), cell(), cell()]),
            const SizedBox(height: 4),
            Row(children: [cell(), cell(), cell()]),
          ],
        ),
      ),
    );
  }
}
