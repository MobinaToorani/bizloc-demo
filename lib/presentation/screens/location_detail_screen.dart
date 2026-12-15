import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/compare_notifier.dart';
import '../../application/results_notifier.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import '../routes.dart';
import '../widgets/bizloc_map.dart';
import '../widgets/brand.dart';
import '../widgets/competitor_list.dart';
import '../widgets/demographics_chart.dart';
import '../widgets/factor_bar.dart';
import '../widgets/score_mark.dart';
import '../widgets/state_views.dart';
import '../widgets/survival_panel.dart';
import '../widgets/theme_toggle.dart';
import '../widgets/verdict.dart';

/// Everything about one candidate site.
class LocationDetailScreen extends ConsumerWidget {
  const LocationDetailScreen({
    super.key,
    required this.locationId,
    required this.criteria,
  });

  final String locationId;
  final SearchCriteria? criteria;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = criteria;
    if (c == null) return const _NotFound();
    final results = ref.watch(resultsProvider(c));
    return results.when(
      loading: () => Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(
          child: MessageView(
            icon: Icons.cloud_off,
            isError: true,
            title: 'Could not load this location',
            message: 'Scoring stopped before it finished.',
            actionLabel: 'Retry',
            onAction: () => ref.invalidate(resultsProvider(c)),
          ),
        ),
      ),
      data: (data) {
        final scored = data.byId(locationId);
        if (scored == null) return const _NotFound();
        return _DetailView(data: data, scored: scored, criteria: c);
      },
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const BizlocLogo()),
    body: Center(
      child: MessageView(
        icon: Icons.location_off_outlined,
        title: 'Location not found',
        message: 'This link may be out of date. Start a new search.',
        actionLabel: 'New search',
        onAction: () => context.go(AppRoutes.search),
      ),
    ),
  );
}

class _DetailView extends ConsumerWidget {
  const _DetailView({
    required this.data,
    required this.scored,
    required this.criteria,
  });

  final ResultsData data;
  final ScoredLocation scored;
  final SearchCriteria criteria;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final inCompare = ref.watch(compareProvider).contains(scored.id);
    final l = scored.location;

    final header = _HeaderCard(data: data, scored: scored);
    final survival = _Section(
      title: 'AI survival estimate',
      child: SurvivalPanel(survival: scored.survival),
    );
    final breakdown = _Section(
      title: 'Score breakdown',
      subtitle: 'Tap a factor to see why it scored that way.',
      child: FactorBreakdown(scored: scored),
    );
    final map = _Section(
      title: 'Site and competitors',
      // Tops the right column on wide screens: no rule above it, so its
      // heading lines up with the score ring opposite.
      first: wide,
      child: SizedBox(
        height: 260,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(BizlocRadius.card),
          child: BizlocMap(
            locations: [scored],
            fallbackCenter: l.point,
            selectedId: scored.id,
            flyToSelection: false,
            initialZoom: 14,
          ),
        ),
      ),
    );
    final stats = _Section(
      title: 'Area at a glance (1 mile radius)',
      child: _StatsGrid(metrics: l.metrics),
    );
    final demographics = _Section(
      title: 'Customer demographics',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AgeMixChart(
            area: l.metrics.ageMix,
            target: data.business.targetAgeMix,
          ),
          const SizedBox(height: 20),
          Text(
            'Household composition',
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          HouseholdBars(
            mix: l.metrics.householdMix,
            focus: data.business.householdFocus,
          ),
        ],
      ),
    );
    final competitors = _Section(
      title: 'Nearby competitors (${l.metrics.competitorCount})',
      subtitle: l.metrics.averageCompetitorRating == null
          ? null
          : 'Average rating '
                '${l.metrics.averageCompetitorRating!.toStringAsFixed(1)} '
                'stars (mock Google ratings)',
      child: CompetitorList(competitors: l.metrics.competitors),
    );
    final space = _Section(
      title: 'Space and rent',
      child: _SpaceRent(scored: scored, criteria: criteria),
    );
    final zoning = _Section(
      title: 'Zoning',
      child: _ZoningInfo(scored: scored, business: data.business),
    );

    const gap = SizedBox(height: 24);
    final body = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [header, gap, survival, gap, breakdown],
                ),
              ),
              const SizedBox(width: 40),
              Expanded(
                child: Column(
                  children: [
                    map,
                    gap,
                    space,
                    gap,
                    zoning,
                    gap,
                    stats,
                    gap,
                    demographics,
                    gap,
                    competitors,
                  ],
                ),
              ),
            ],
          )
        : Column(
            children: [
              header,
              gap,
              survival,
              gap,
              breakdown,
              gap,
              space,
              gap,
              zoning,
              gap,
              map,
              gap,
              stats,
              gap,
              demographics,
              gap,
              competitors,
            ],
          );

    return Scaffold(
      appBar: AppBar(
        leading: context.canPop()
            ? null
            : IconButton(
                tooltip: 'All results',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go(AppRoutes.results(criteria)),
              ),
        title: Text(l.neighborhood),
        actions: [
          IconButton(
            key: const Key('detail-compare-toggle'),
            tooltip: inCompare ? 'Remove from compare' : 'Add to compare',
            isSelected: inCompare,
            icon: const Icon(Icons.compare_arrows),
            selectedIcon: const Icon(Icons.check_box),
            onPressed: () {
              final ok = ref.read(compareProvider.notifier).toggle(scored.id);
              if (!ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('You can compare up to 3 locations.'),
                  ),
                );
              }
            },
          ),
          const ThemeToggleButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1200),
            child: Padding(padding: const EdgeInsets.all(16), child: body),
          ),
        ),
      ),
    );
  }
}

/// A titled block separated by a rule. Sections are read, not picked, so
/// they are not boxed in cards.
class _Section extends StatelessWidget {
  const _Section({
    required this.title,
    required this.child,
    this.subtitle,
    this.first = false,
  });

  /// The first section in a column: no rule and no space above it.
  final bool first;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(top: first ? 0 : 24, bottom: 16),
      decoration: first
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: scheme.outlineVariant)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title, style: text.titleLarge)),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.data, required this.scored});

  final ResultsData data;
  final ScoredLocation scored;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l = scored.location;
    final rank = data.rankOf(scored.id);
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.address, style: text.headlineMedium),
          Text(
            '${l.neighborhood}, ${data.city.displayName}',
            style: text.bodyLarge,
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              ScoreMark(
                score: scored.overall,
                cohort: [for (final s in data.ranked) s.overall],
                large: true,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Text(
                    'Ranked $rank of ${data.ranked.length} '
                    '${data.business.name.toLowerCase()} sites in '
                    '${data.city.name}. Each tick is another site.',
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // The one-line read on the site, before any of the numbers.
          VerdictText(
            verdict: verdictFor(scored, data.criteria),
            style: text.bodyLarge?.copyWith(height: 1.45),
          ),
          for (final w in scored.warnings)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    width: 4,
                    color: scored.isGated && w.startsWith('Zoning')
                        ? BizlocColors.scoreF
                        : BizlocColors.scoreC,
                  ),
                ),
              ),
              child: Text(w),
            ),
          const SizedBox(height: 16),
          const SampleDataBadge(),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  const _StatsGrid({required this.metrics});

  final LocationMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final m = metrics;
    final stats = [
      ('Population', UiFormat.number(m.population)),
      ('Density', '${UiFormat.number(m.densityPerSqMi)}/sq mi'),
      ('Median household income', UiFormat.money(m.medianIncome)),
      ('Foot traffic', '${m.footTrafficIndex.round()}/100'),
      ('Crime index', '${m.crimeIndex.round()}/100'),
      ('Competitors within 1 mi', '${m.competitorCount}'),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 420 ? 3 : 2;
        final w = (c.maxWidth - 10 * (columns - 1)) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (label, value) in stats)
              SizedBox(
                width: w,
                child: _StatTile(label: label, value: value),
              ),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: text.headlineSmall),
        Text(
          label,
          maxLines: 2,
          style: text.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _SpaceRent extends StatelessWidget {
  const _SpaceRent({required this.scored, required this.criteria});

  final ScoredLocation scored;
  final SearchCriteria criteria;

  @override
  Widget build(BuildContext context) {
    final m = scored.location.metrics;
    final text = Theme.of(context).textTheme;
    final tooSmall = m.availableSqFt < criteria.requiredSqFt;
    final overBudget = m.monthlyRent > criteria.monthlyBudget;
    final ratio = m.monthlyRent / criteria.monthlyBudget;

    Widget row(String label, String value, {bool bad = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          if (bad)
            const Padding(
              padding: EdgeInsets.only(right: 6),
              child: Icon(
                Icons.warning_amber_rounded,
                size: 18,
                color: BizlocColors.scoreD,
                semanticLabel: 'Warning',
              ),
            ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        row(
          'Available space',
          '${UiFormat.number(m.availableSqFt)} sq ft',
          bad: tooSmall,
        ),
        row('You need', '${UiFormat.number(criteria.requiredSqFt)} sq ft'),
        row(
          'Asking rent',
          '\$${m.rentPerSqFtYear.toStringAsFixed(2)} / sq ft / yr',
        ),
        row(
          'Estimated monthly rent',
          UiFormat.money(m.monthlyRent),
          bad: overBudget,
        ),
        row('Your budget', '${UiFormat.money(criteria.monthlyBudget)} / mo'),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: ratio.clamp(0, 1),
            minHeight: 10,
            color: overBudget
                ? BizlocColors.scoreF
                : ratio > 0.7
                ? BizlocColors.scoreC
                : BizlocColors.scoreA,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Rent uses ${UiFormat.percent(ratio)} of your budget '
          '(leasing the whole unit).',
          style: text.bodySmall,
        ),
      ],
    );
  }
}

class _ZoningInfo extends StatelessWidget {
  const _ZoningInfo({required this.scored, required this.business});

  final ScoredLocation scored;
  final BusinessProfile business;

  @override
  Widget build(BuildContext context) {
    final z = scored.location.metrics.zoning;
    final ok = !scored.isGated;
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              ok ? Icons.check_circle : Icons.block,
              color: ok ? BizlocColors.scoreA : BizlocColors.scoreF,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${z.label} (${z.code}): '
                '${ok ? 'allows' : 'does not allow'} a '
                '${business.name.toLowerCase()}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Allowed for this business: '
          '${business.allowedZoning.map((e) => e.code).join(', ')}.'
          '${ok ? '' : ' Zoning is a hard requirement, so the overall score '
                    'is cut by 60%.'}',
          style: text.bodySmall,
        ),
        if (scored.location.cityId == 'houston')
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Houston has no zoning code; here these categories stand in '
              'for deed restrictions and land-use rules.',
              style: text.bodySmall,
            ),
          ),
      ],
    );
  }
}
