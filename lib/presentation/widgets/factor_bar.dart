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
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 4),
        childrenPadding: const EdgeInsets.fromLTRB(40, 0, 8, 12),
        leading: Icon(factorIcon(factor.factorId), size: 22),
        title: Row(
          children: [
            Expanded(
              child: Text(
                factor.label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              '${factor.score.round()}',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: BizlocColors.forScore(factor.score),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Row(
            children: [
              Expanded(child: FactorBar(score: factor.score)),
              const SizedBox(width: 10),
              SizedBox(
                width: 128,
                child: Text(
                  '${UiFormat.percent(factor.weight)} weight '
                  '· +${factor.contribution.toStringAsFixed(1)} pts',
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  style: text.bodySmall,
                ),
              ),
            ],
          ),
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
    );
  }
}
