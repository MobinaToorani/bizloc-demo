import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';

/// Age bands of the area next to the business's target customers.
class AgeMixChart extends StatelessWidget {
  const AgeMixChart({super.key, required this.area, required this.target});

  final AgeMix area;
  final AgeMix target;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final summary = [
      for (var i = 0; i < 3; i++)
        'ages ${AgeMix.bandLabels[i]}: ${UiFormat.percent(area.shares[i])} '
            'here vs ${UiFormat.percent(target.shares[i])} target',
    ].join('; ');

    return Semantics(
      container: true,
      label: 'Age chart. $summary',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 170,
            child: BarChart(
              BarChartData(
                maxY: 0.8,
                alignment: BarChartAlignment.spaceAround,
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: 0.2,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: scheme.outlineVariant, strokeWidth: 1),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, _, rod, rodIndex) => BarTooltipItem(
                      '${rodIndex == 0 ? 'Area' : 'Target'} '
                      '${UiFormat.percent(rod.toY)}',
                      const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 44,
                      interval: 0.2,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          UiFormat.percent(value),
                          style: text.bodySmall,
                        ),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        child: Text(
                          AgeMix.bandLabels[value.toInt()],
                          style: text.bodySmall,
                        ),
                      ),
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < 3; i++)
                    BarChartGroupData(
                      x: i,
                      barsSpace: 4,
                      barRods: [
                        BarChartRodData(
                          toY: area.shares[i],
                          width: 18,
                          color: BizlocColors.teal,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                        BarChartRodData(
                          toY: target.shares[i],
                          width: 18,
                          color: BizlocColors.amber,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Row(
            children: [
              _Legend(color: BizlocColors.teal, label: 'This area'),
              SizedBox(width: 16),
              _Legend(
                color: BizlocColors.amber,
                label: 'Your target customers',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      const SizedBox(width: 6),
      Text(label, style: Theme.of(context).textTheme.bodySmall),
    ],
  );
}

/// Household composition with the typical share marked.
class HouseholdBars extends StatelessWidget {
  const HouseholdBars({super.key, required this.mix, this.focus});

  final HouseholdMix mix;
  final HouseholdSegment? focus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final segment in HouseholdSegment.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Semantics(
              label:
                  '${segment.label}: ${UiFormat.percent(mix.share(segment))} '
                  'of households, typical ${UiFormat.percent(segment.typicalShare)}',
              excludeSemantics: true,
              child: Row(
                children: [
                  SizedBox(
                    width: 140,
                    child: Text(
                      segment.label,
                      style: TextStyle(
                        fontWeight: segment == focus
                            ? FontWeight.w800
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, c) {
                        const scale = 0.6; // bars show 0-60%
                        final w = c.maxWidth;
                        return SizedBox(
                          height: 14,
                          child: Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  color: scheme.surfaceContainerHighest,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              Container(
                                width:
                                    w *
                                    (mix.share(segment) / scale).clamp(0, 1),
                                decoration: BoxDecoration(
                                  color: segment == focus
                                      ? BizlocColors.amber
                                      : BizlocColors.teal,
                                  borderRadius: BorderRadius.circular(7),
                                ),
                              ),
                              Positioned(
                                left: w * (segment.typicalShare / scale) - 1,
                                top: 0,
                                bottom: 0,
                                child: Container(
                                  width: 2,
                                  color: scheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  SizedBox(
                    width: 48,
                    child: Text(
                      UiFormat.percent(mix.share(segment)),
                      textAlign: TextAlign.end,
                      style: text.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Black tick = typical share in a U.S. metro.'
            '${focus == null ? '' : ' Highlighted: the segment this business targets.'}',
            style: text.bodySmall,
          ),
        ),
      ],
    );
  }
}
