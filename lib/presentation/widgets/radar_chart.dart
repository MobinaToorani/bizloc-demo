import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/entities/entities.dart';

/// Series colors for compared locations.
const compareColors = [
  BizlocColors.teal,
  BizlocColors.amber,
  BizlocColors.steel,
];

/// Short axis labels so the radar stays readable on phones.
String _shortLabel(String factorId) => switch (factorId) {
  'demographics' => 'Customers',
  'income' => 'Income',
  'competition' => 'Competition',
  'competitor_quality' => 'Ratings',
  'density_traffic' => 'Traffic',
  'safety' => 'Safety',
  'space_rent' => 'Rent',
  'zoning' => 'Zoning',
  _ => factorId,
};

/// Factor scores of 2-3 locations on one radar.
class FactorRadarChart extends StatelessWidget {
  const FactorRadarChart({super.key, required this.locations});

  final List<ScoredLocation> locations;

  @override
  Widget build(BuildContext context) {
    if (locations.isEmpty) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final factors = locations.first.factors;
    final n = factors.length;
    final description = [
      for (final l in locations)
        '${l.location.neighborhood}: ${[for (final f in l.factors) '${_shortLabel(f.factorId)} ${f.score.round()}'].join(', ')}',
    ].join('. ');

    // Two invisible series pin the scale to 0-100; otherwise fl_chart
    // scales to the data's own min and max.
    RadarDataSet anchor(double v) => RadarDataSet(
      dataEntries: List.filled(n, RadarEntry(value: v)),
      fillColor: Colors.transparent,
      borderColor: Colors.transparent,
      borderWidth: 0,
      entryRadius: 0,
    );

    return Semantics(
      label: 'Radar chart of factor scores. $description',
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: 1.25,
        child: RadarChart(
          RadarChartData(
            radarShape: RadarShape.polygon,
            tickCount: 4,
            ticksTextStyle: const TextStyle(
              color: Colors.transparent,
              fontSize: 1,
            ),
            radarBorderData: BorderSide(color: scheme.outlineVariant),
            gridBorderData: BorderSide(color: scheme.outlineVariant),
            tickBorderData: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.6),
            ),
            titlePositionPercentageOffset: 0.14,
            titleTextStyle: TextStyle(
              color: scheme.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            getTitle: (index, angle) =>
                RadarChartTitle(text: _shortLabel(factors[index].factorId)),
            dataSets: [
              anchor(0),
              anchor(100),
              for (var i = 0; i < locations.length; i++)
                RadarDataSet(
                  dataEntries: [
                    for (final f in locations[i].factors)
                      RadarEntry(value: f.score),
                  ],
                  fillColor: compareColors[i % compareColors.length].withValues(
                    alpha: 0.18,
                  ),
                  borderColor: compareColors[i % compareColors.length],
                  borderWidth: 2.5,
                  entryRadius: 3,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
