import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import 'score_ring.dart';

/// Fixed card height, so the ranked list can animate re-ordering by
/// sliding cards to `rank * extent`.
const double kLocationCardHeight = 176;
const double kLocationCardGap = 12;
const double kLocationCardExtent = kLocationCardHeight + kLocationCardGap;

/// One candidate site in the ranked list.
class LocationCard extends StatelessWidget {
  const LocationCard({
    super.key,
    required this.scored,
    required this.rank,
    required this.selected,
    required this.inCompare,
    required this.onTap,
    required this.onOpen,
    required this.onToggleCompare,
  });

  final ScoredLocation scored;
  final int rank;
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
        color: selected
            ? scheme.secondary.withValues(alpha: 0.08)
            : scheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? scheme.secondary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: kLocationCardHeight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 6, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ExcludeSemantics(
                    child: Column(
                      children: [
                        ScoreRing(score: scored.overall, size: 62),
                        const SizedBox(height: 6),
                        Text(
                          '#$rank',
                          style: text.labelLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  l.neighborhood,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: text.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (hasWarning)
                                Tooltip(
                                  message: scored.warnings.join('\n'),
                                  child: Icon(
                                    Icons.warning_amber_rounded,
                                    size: 20,
                                    color: scored.isGated
                                        ? BizlocColors.scoreF
                                        : BizlocColors.scoreC,
                                    semanticLabel: 'Warning',
                                  ),
                                ),
                            ],
                          ),
                          Text(
                            '${l.address}  ·  ${m.zoning.code}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _Stat(
                            icon: Icons.groups_outlined,
                            text:
                                '${UiFormat.number(m.densityPerSqMi)}/sq mi'
                                '  ·  ${UiFormat.compactMoney(m.medianIncome)} '
                                'median income',
                          ),
                          _Stat(
                            icon: Icons.storefront_outlined,
                            text:
                                '${m.competitorCount} '
                                '${m.competitorCount == 1 ? 'competitor' : 'competitors'}'
                                ' within 1 mi'
                                '${avg == null ? '' : '  ·  ★ ${avg.toStringAsFixed(1)} avg'}',
                          ),
                          _Stat(
                            icon: Icons.square_foot_outlined,
                            text:
                                '${UiFormat.number(m.availableSqFt)} sq ft'
                                '  ·  \$${m.rentPerSqFtYear.toStringAsFixed(0)}/sq ft'
                                '  ·  ${UiFormat.money(m.monthlyRent)}/mo',
                          ),
                          _Stat(
                            icon: Icons.trending_up,
                            text:
                                'AI 3-yr survival '
                                '${UiFormat.percent(scored.survival.threeYear)}'
                                '  (avg ${UiFormat.percent(scored.survival.baselineThreeYear)})',
                            strong: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        key: Key('compare-toggle-${scored.id}'),
                        tooltip: inCompare
                            ? 'Remove from compare'
                            : 'Add to compare',
                        isSelected: inCompare,
                        onPressed: onToggleCompare,
                        icon: const Icon(Icons.compare_arrows),
                        selectedIcon: Icon(
                          Icons.check_box,
                          color: scheme.secondary,
                        ),
                      ),
                      IconButton(
                        key: Key('open-${scored.id}'),
                        tooltip: 'View details',
                        onPressed: onOpen,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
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

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.text, this.strong = false});

  final IconData icon;
  final String text;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        children: [
          Icon(icon, size: 15, color: scheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
                color: strong ? scheme.secondary : null,
              ),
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
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_pulse),
      child: Card(
        child: SizedBox(
          height: kLocationCardHeight,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 62,
                  height: 62,
                  decoration: BoxDecoration(
                    color: base,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      bar(140, 16),
                      bar(200, 10),
                      const SizedBox(height: 6),
                      bar(double.infinity, 10),
                      bar(double.infinity, 10),
                      bar(180, 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
