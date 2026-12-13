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
import '../widgets/score_ring.dart';
import '../widgets/state_views.dart';
import '../widgets/survival_panel.dart';
import '../widgets/theme_toggle.dart';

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
            message: 'Please try again.',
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
      icon: Icons.insights,
      title: 'AI survival estimate',
      child: SurvivalPanel(survival: scored.survival),
    );
    final breakdown = _Section(
      icon: Icons.analytics_outlined,
      title: 'Score breakdown',
      subtitle: 'Tap a factor to see why it scored that way.',
      child: FactorBreakdown(scored: scored),
    );
    final map = _Section(
      icon: Icons.map_outlined,
      title: 'Site and competitors',
      child: SizedBox(
        height: 260,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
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
      icon: Icons.query_stats,
      title: 'Area at a glance (1 mile radius)',
      child: _StatsGrid(metrics: l.metrics),
    );
    final demographics = _Section(
      icon: Icons.groups_outlined,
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
      icon: Icons.storefront_outlined,
      title: 'Nearby competitors (${l.metrics.competitorCount})',
      subtitle: l.metrics.averageCompetitorRating == null
          ? null
          : 'Average rating '
                '${l.metrics.averageCompetitorRating!.toStringAsFixed(1)} '
                'stars (mock Google ratings)',
      child: CompetitorList(competitors: l.metrics.competitors),
    );
    final space = _Section(
      icon: Icons.square_foot_outlined,
      title: 'Space and rent',
      child: _SpaceRent(scored: scored, criteria: criteria),
    );
    final zoning = _Section(
      icon: Icons.gavel_outlined,
      title: 'Zoning',
      child: _ZoningInfo(scored: scored, business: data.business),
    );

    const gap = SizedBox(height: 16);
    final body = wide
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  children: [header, gap, survival, gap, breakdown],
                ),
              ),
              const SizedBox(width: 16),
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
        title: Text(
          l.neighborhood,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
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
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(children: [body, const AppFooter()]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Row(
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: text.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(subtitle!, style: text.bodySmall),
              ),
            const SizedBox(height: 12),
            child,
          ],
        ),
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ScoreRing(score: scored.overall, size: 112),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Location score', style: text.labelLarge),
                      Text(
                        '${scored.overall.round()} / 100  ·  '
                        'Grade ${scored.grade.letter}',
                        style: text.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: BizlocColors.forScore(scored.overall),
                        ),
                      ),
                      Text(
                        'Ranked #$rank of ${data.ranked.length} in '
                        '${data.city.name} for a '
                        '${data.business.name.toLowerCase()}',
                        style: text.bodyMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        l.address,
                        style: text.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${l.neighborhood}, ${data.city.displayName}',
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const SampleDataBadge(),
            for (final w in scored.warnings)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      (scored.isGated && w.startsWith('Zoning')
                              ? BizlocColors.scoreF
                              : BizlocColors.scoreC)
                          .withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.warning_amber_rounded, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(w)),
                  ],
                ),
              ),
          ],
        ),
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
      (Icons.people_outline, 'Population', UiFormat.number(m.population)),
      (Icons.blur_on, 'Density', '${UiFormat.number(m.densityPerSqMi)}/sq mi'),
      (
        Icons.payments_outlined,
        'Median household income',
        UiFormat.money(m.medianIncome),
      ),
      (
        Icons.directions_walk,
        'Foot traffic',
        '${m.footTrafficIndex.round()}/100',
      ),
      (Icons.shield_outlined, 'Crime index', '${m.crimeIndex.round()}/100'),
      (
        Icons.storefront_outlined,
        'Competitors within 1 mi',
        '${m.competitorCount}',
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final columns = c.maxWidth >= 420 ? 3 : 2;
        final w = (c.maxWidth - 10 * (columns - 1)) / columns;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final (icon, label, value) in stats)
              SizedBox(
                width: w,
                child: _StatTile(icon: icon, label: label, value: value),
              ),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.secondary),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          Text(
            label,
            maxLines: 2,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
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
