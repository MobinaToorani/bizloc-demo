import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/compare_notifier.dart';
import '../../application/results_notifier.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import '../routes.dart';
import '../widgets/radar_chart.dart';
import '../widgets/score_ring.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_toggle.dart';

/// Two or three locations side by side.
class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key, required this.criteria, required this.ids});

  final SearchCriteria? criteria;

  /// Ids from the URL, so a refreshed or shared compare link still works.
  final List<String> ids;

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  @override
  void initState() {
    super.initState();
    if (ref.read(compareProvider).isEmpty && widget.ids.isNotEmpty) {
      Future.microtask(
        () => ref.read(compareProvider.notifier).setAll(widget.ids),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final criteria = widget.criteria;
    final selected = ref.watch(compareProvider);
    final ids = selected.isEmpty ? widget.ids : selected;

    Widget body;
    if (criteria == null) {
      body = MessageView(
        icon: Icons.travel_explore,
        title: 'Nothing to compare',
        message: 'Run a search, then add 2 or 3 locations to compare.',
        actionLabel: 'Start a search',
        onAction: () => context.go(AppRoutes.search),
      );
    } else {
      final results = ref.watch(resultsProvider(criteria));
      body = results.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(48),
          child: CircularProgressIndicator(),
        ),
        error: (e, _) => MessageView(
          icon: Icons.cloud_off,
          isError: true,
          title: 'Could not load locations',
          message: 'Scoring stopped before it finished.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(resultsProvider(criteria)),
        ),
        data: (data) {
          final locations = [for (final id in ids) ?data.byId(id)];
          if (locations.length < CompareNotifier.minItems) {
            return MessageView(
              icon: Icons.compare_arrows,
              title: 'Pick at least two locations',
              message: 'Use the compare button on any result card.',
              actionLabel: 'Back to results',
              onAction: () => context.go(AppRoutes.results(criteria)),
            );
          }
          return _CompareView(
            data: data,
            locations: locations,
            criteria: criteria,
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        leading: context.canPop()
            ? null
            : IconButton(
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go(
                  criteria == null
                      ? AppRoutes.search
                      : AppRoutes.results(criteria),
                ),
              ),
        title: const Text('Compare locations'),
        actions: const [ThemeToggleButton(), SizedBox(width: 4)],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(padding: const EdgeInsets.all(16), child: body),
          ),
        ),
      ),
    );
  }
}

class _CompareView extends ConsumerWidget {
  const _CompareView({
    required this.data,
    required this.locations,
    required this.criteria,
  });

  final ResultsData data;
  final List<ScoredLocation> locations;
  final SearchCriteria criteria;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final text = Theme.of(context).textTheme;

    final rule = BoxDecoration(
      border: Border(
        top: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
    );
    final radar = DecoratedBox(
      decoration: rule,
      child: Padding(
        padding: const EdgeInsets.only(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Factor profile', style: text.titleLarge),
            Text(
              'Each axis is a factor score from 0 to 100.',
              style: text.bodySmall,
            ),
            const SizedBox(height: 8),
            FactorRadarChart(locations: locations),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                for (var i = 0; i < locations.length; i++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: compareColors[i],
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(locations[i].location.neighborhood),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    final table = DecoratedBox(
      decoration: rule,
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: _CompareTable(
          data: data,
          locations: locations,
          criteria: criteria,
        ),
      ),
    );

    final headers = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < locations.length; i++) ...[
          if (i > 0) const SizedBox(width: 12),
          Expanded(
            child: _LocationHeader(
              scored: locations[i],
              color: compareColors[i],
              rank: data.rankOf(locations[i].id),
              onOpen: () =>
                  context.push(AppRoutes.location(locations[i].id, criteria)),
              onRemove: () =>
                  ref.read(compareProvider.notifier).toggle(locations[i].id),
            ),
          ),
        ],
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${data.business.name} in ${data.city.displayName}',
          style: text.headlineMedium,
        ),
        const SizedBox(height: 16),
        headers,
        const SizedBox(height: 32),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 4, child: radar),
              const SizedBox(width: 40),
              Expanded(flex: 6, child: table),
            ],
          )
        else ...[
          radar,
          const SizedBox(height: 24),
          table,
        ],
      ],
    );
  }
}

class _LocationHeader extends StatelessWidget {
  const _LocationHeader({
    required this.scored,
    required this.color,
    required this.rank,
    required this.onOpen,
    required this.onRemove,
  });

  final ScoredLocation scored;
  final Color color;
  final int rank;
  final VoidCallback onOpen;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(height: 3, color: color),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    ScoreRing(score: scored.overall, size: 52),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Remove from compare',
                      onPressed: onRemove,
                      icon: const Icon(Icons.close, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  scored.location.neighborhood,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                Text(
                  scored.location.address,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.bodySmall,
                ),
                Text('Rank #$rank', style: text.bodySmall),
                TextButton(
                  // Left-aligned with the name and address above; the tap
                  // area stays 48 px tall.
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 48),
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: onOpen,
                  child: const Text('Details'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A comparison row: label plus one value per location. The best value is
/// highlighted.
class _Row {
  const _Row(this.label, this.values, this.format, {this.higherIsBetter});

  final String label;
  final List<double> values;
  final String Function(double) format;

  /// `null` when no value is "better" (shown without highlighting).
  final bool? higherIsBetter;
}

class _CompareTable extends StatelessWidget {
  const _CompareTable({
    required this.data,
    required this.locations,
    required this.criteria,
  });

  final ResultsData data;
  final List<ScoredLocation> locations;
  final SearchCriteria criteria;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    List<double> of(double Function(ScoredLocation) f) => [
      for (final l in locations) f(l),
    ];
    String score(double v) => '${v.round()}';

    final rows = <_Row>[
      _Row('Location score', of((l) => l.overall), score, higherIsBetter: true),
      _Row(
        '3-yr survival',
        of((l) => l.survival.threeYear),
        UiFormat.percent,
        higherIsBetter: true,
      ),
      for (final f in locations.first.factors)
        _Row(
          f.label,
          of((l) => l.factor(f.factorId)!.score),
          score,
          higherIsBetter: true,
        ),
      _Row(
        'Monthly rent',
        of((l) => l.location.metrics.monthlyRent),
        UiFormat.money,
        higherIsBetter: false,
      ),
      _Row(
        'Available space',
        of((l) => l.location.metrics.availableSqFt.toDouble()),
        (v) => '${UiFormat.number(v)} sq ft',
      ),
      _Row(
        'Competitors (1 mi)',
        of((l) => l.location.metrics.competitorCount.toDouble()),
        (v) => '${v.round()}',
        higherIsBetter: false,
      ),
      _Row(
        'Median income',
        of((l) => l.location.metrics.medianIncome),
        UiFormat.compactMoney,
      ),
      _Row(
        'Density (/sq mi)',
        of((l) => l.location.metrics.densityPerSqMi),
        UiFormat.number,
      ),
      _Row(
        'Crime index',
        of((l) => l.location.metrics.crimeIndex),
        (v) => '${v.round()}',
        higherIsBetter: false,
      ),
    ];

    // Labels start flush with the section heading and values end flush
    // with the section rule.
    Widget cell(String s, {bool best = false, bool header = false}) => Padding(
      padding: header
          ? const EdgeInsets.fromLTRB(0, 8, 6, 8)
          : const EdgeInsets.fromLTRB(6, 8, 0, 8),
      child: Text(
        s,
        textAlign: header ? TextAlign.start : TextAlign.end,
        style: TextStyle(
          fontWeight: best || header ? FontWeight.w700 : FontWeight.w400,
          color: best ? BizlocColors.scoreA : null,
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Side by side', style: text.titleLarge),
        Text('Best value in each row is highlighted.', style: text.bodySmall),
        const SizedBox(height: 8),
        Table(
          columnWidths: {
            0: const FlexColumnWidth(1.6),
            for (var i = 1; i <= locations.length; i++)
              i: const FlexColumnWidth(),
          },
          border: TableBorder(
            horizontalInside: BorderSide(color: scheme.outlineVariant),
          ),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              children: [
                cell('', header: true),
                for (var i = 0; i < locations.length; i++)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(6, 6, 0, 6),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          color: compareColors[i],
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            locations[i].location.neighborhood,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            for (final r in rows)
              TableRow(
                children: [
                  cell(r.label, header: true),
                  for (final v in r.values)
                    cell(
                      r.format(v),
                      best:
                          r.higherIsBetter != null &&
                          r.values.toSet().length > 1 &&
                          v ==
                              (r.higherIsBetter!
                                  ? r.values.reduce((a, b) => a > b ? a : b)
                                  : r.values.reduce((a, b) => a < b ? a : b)),
                    ),
                ],
              ),
            TableRow(
              children: [
                cell('Zoning', header: true),
                for (final l in locations)
                  cell(
                    '${l.location.metrics.zoning.code}'
                    '${l.isGated ? ' (conflict)' : ''}',
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
