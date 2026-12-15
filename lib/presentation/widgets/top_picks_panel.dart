import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import 'brand.dart';
import 'score_mark.dart';
import 'verdict.dart';

/// "Recommended locations": the top three picks above the ranked list.
class TopPicksPanel extends StatelessWidget {
  const TopPicksPanel({
    super.key,
    required this.picks,
    this.cohort = const [],
    required this.criteria,
    required this.onOpen,
    required this.onSelect,
  });

  final List<ScoredLocation> picks;

  /// Scores of every site in the search, for the strip under each score.
  final List<double> cohort;

  /// The search, so verdicts can quote the user's budget and space.
  final SearchCriteria criteria;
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
                  cohort: cohort,
                  criteria: criteria,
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
    required this.cohort,
    required this.criteria,
    required this.onTap,
    required this.onOpen,
  });

  final ScoredLocation scored;
  final int place;
  final List<double> cohort;
  final SearchCriteria criteria;
  final VoidCallback onTap;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final verdict = verdictFor(scored, criteria);
    final survival = UiFormat.percent(scored.survival.threeYear);
    return Semantics(
      button: true,
      label:
          'Pick $place: ${scored.location.neighborhood}, '
          '${scored.location.address}. Score ${scored.overall.round()}. '
          '3-year survival $survival. '
          '${verdict.headline}. ${verdict.summary}',
      excludeSemantics: true,
      child: InkWell(
        key: Key('top-pick-$place'),
        onTap: onOpen,
        onLongPress: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: scored.location.address),
                          separatorDot(context),
                          TextSpan(text: '$survival survive 3 yrs'),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    VerdictText(
                      verdict: verdict,
                      style: text.bodySmall?.copyWith(height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ScoreMark(score: scored.overall, cohort: cohort),
            ],
          ),
        ),
      ),
    );
  }
}
