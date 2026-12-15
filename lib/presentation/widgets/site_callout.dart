import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import 'brand.dart';
import 'score_mark.dart';
import 'verdict.dart';

/// Floating card over the map for the selected site: the verdict, three
/// numbers that matter most, and the next steps (details, compare).
class SiteCallout extends StatelessWidget {
  const SiteCallout({
    super.key,
    required this.scored,
    required this.rank,
    required this.cohort,
    required this.criteria,
    required this.inCompare,
    required this.onOpen,
    required this.onToggleCompare,
    required this.onClose,
  });

  final ScoredLocation scored;
  final int rank;

  /// Scores of every site in the search, for the strip under the score.
  final List<double> cohort;
  final SearchCriteria criteria;
  final bool inCompare;
  final VoidCallback onOpen;
  final VoidCallback onToggleCompare;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final l = scored.location;
    final m = l.metrics;
    final verdict = verdictFor(scored, criteria);

    Widget stat(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: text.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: text.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );

    return Semantics(
      container: true,
      label: 'Selected: ${l.neighborhood}, ${l.address}',
      child: Material(
        key: const Key('site-callout'),
        elevation: 3,
        shadowColor: Colors.black38,
        color: scheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.sheet),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SizedBox(
                    width: 56,
                    child: ScoreMark(score: scored.overall, cohort: cohort),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.neighborhood,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleMedium,
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: '#$rank'),
                              separatorDot(context),
                              TextSpan(text: l.address),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: onClose,
                    icon: const Icon(Icons.close, size: 20),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 12, 14),
                child: VerdictText(
                  verdict: verdict,
                  maxLines: 3,
                  style: text.bodyMedium?.copyWith(height: 1.45),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    stat(
                      '3-yr survival',
                      UiFormat.percent(scored.survival.threeYear),
                    ),
                    stat('Rent', '${UiFormat.money(m.monthlyRent)}/mo'),
                    stat('Competitors', '${m.competitorCount} within 1 mi'),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('callout-compare'),
                        onPressed: onToggleCompare,
                        icon: Icon(
                          inCompare ? Icons.check : Icons.compare_arrows,
                          size: 18,
                        ),
                        label: Text(inCompare ? 'In compare' : 'Compare'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        key: const Key('callout-details'),
                        onPressed: onOpen,
                        child: const Text('View details'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
