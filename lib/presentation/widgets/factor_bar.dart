import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import 'business_icons.dart';

/// A factor's 0-100 score as a labeled bar.
class FactorBar extends StatelessWidget {
  const FactorBar({super.key, required this.score, this.height = 8});

  final double score;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: score / 100),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
        builder: (context, value, _) => LinearProgressIndicator(
          value: value.clamp(0, 1),
          minHeight: height,
          color: BizlocColors.forScore(score),
          backgroundColor: Theme.of(context)
              .colorScheme
              .surfaceContainerHighest,
        ),
      ),
    );
  }
}

/// Expandable, factor-by-factor breakdown of a location score.
class FactorBreakdown extends StatelessWidget {
  const FactorBreakdown({super.key, required this.scored});

  final ScoredLocation scored;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final f in scored.factors)
          _FactorTile(key: Key('factor-row-${f.factorId}'), factor: f),
        const SizedBox(height: 8),
        Text(
          scored.isGated
              ? 'Weighted average ${UiFormat.number(scored.overall / scored.gateMultiplier)}'
                    ' × ${scored.gateMultiplier} zoning penalty = '
                    '${scored.overall.round()}'
              : 'Overall = weighted average of the factor scores '
                    '= ${scored.overall.round()}',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _FactorTile extends StatelessWidget {
  const _FactorTile({super.key, required this.factor});

  final FactorResult factor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Theme(
      // Remove ExpansionTile's divider lines.
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      // Icon, label, numbers and chevron share the first line; the bar runs
      // the full width under them.
      child: ListTileTheme(
        data: const ListTileThemeData(
          titleAlignment: ListTileTitleAlignment.top,
          minLeadingWidth: 24,
          horizontalTitleGap: 16,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 4),
          childrenPadding: const EdgeInsets.fromLTRB(44, 0, 44, 12),
          leading: Icon(
            factorIcon(factor.factorId),
            size: 22,
            color: scheme.onSurfaceVariant,
          ),
          title: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  factor.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
              ),
              Text(
                '${UiFormat.percent(factor.weight)} weight, '
                '+${factor.contribution.round()} pts',
                maxLines: 1,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '${factor.score.round()}',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: BizlocColors.forScore(factor.score),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: FactorBar(score: factor.score),
          ),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                factor.explanation,
                style: text.bodyMedium?.copyWith(color: scheme.onSurface),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
