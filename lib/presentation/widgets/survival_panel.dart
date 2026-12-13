import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';

/// "AI survival estimate": 1, 3 and 5 years vs. the industry baseline,
/// plus the factors that move the estimate most.
class SurvivalPanel extends StatelessWidget {
  const SurvivalPanel({super.key, required this.survival});

  final SurvivalEstimate survival;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final rows = [
      ('1 year', survival.oneYear, survival.baselineOneYear),
      ('3 years', survival.threeYear, survival.baselineThreeYear),
      ('5 years', survival.fiveYear, survival.baselineFiveYear),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, value, baseline) in rows)
          _SurvivalRow(label: label, value: value, baseline: baseline),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(width: 12, height: 12, color: BizlocColors.teal),
            const SizedBox(width: 6),
            Text('This location', style: text.bodySmall),
            const SizedBox(width: 16),
            Container(width: 2, height: 12, color: scheme.onSurface),
            const SizedBox(width: 6),
            Text('Industry baseline', style: text.bodySmall),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Top drivers',
          style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (survival.drivers.isEmpty)
          Text(
            'This site is close to average on every factor.',
            style: text.bodySmall,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final d in survival.drivers)
                Chip(
                  avatar: Icon(
                    d.points >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 16,
                    color: d.points >= 0
                        ? BizlocColors.scoreA
                        : BizlocColors.scoreF,
                  ),
                  label: Text(d.label),
                ),
            ],
          ),
        const SizedBox(height: 12),
        Text(
          'Estimated by a transparent logistic model anchored on illustrative '
          'industry baselines: a score of 60 equals the industry average. '
          'In production a model trained on real business open/close '
          'records would replace it.',
          style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _SurvivalRow extends StatelessWidget {
  const _SurvivalRow({
    required this.label,
    required this.value,
    required this.baseline,
  });

  final String label;
  final double value;
  final double baseline;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final delta = (value - baseline) * 100;
    return Semantics(
      label:
          '$label survival ${UiFormat.percent(value)}, industry baseline '
          '${UiFormat.percent(baseline)}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            SizedBox(
              width: 64,
              child: Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, c) => SizedBox(
                  height: 18,
                  child: Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: scheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(9),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: value),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, v, _) => Container(
                          width: c.maxWidth * v,
                          decoration: BoxDecoration(
                            color: BizlocColors.teal,
                            borderRadius: BorderRadius.circular(9),
                          ),
                        ),
                      ),
                      Positioned(
                        left: c.maxWidth * baseline - 1,
                        top: -2,
                        bottom: -2,
                        child: Container(width: 3, color: scheme.onSurface),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 104,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: UiFormat.percent(value),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    TextSpan(
                      text: '  ${UiFormat.points(delta)}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: delta >= 0
                            ? BizlocColors.scoreA
                            : BizlocColors.scoreF,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.end,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
