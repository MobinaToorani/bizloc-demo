import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../application/compare_notifier.dart';
import '../../application/filters_notifier.dart';
import '../../application/results_notifier.dart';
import '../../application/search_form_notifier.dart';
import '../../application/selection_notifier.dart';
import '../../application/weights_notifier.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import '../routes.dart';
import '../widgets/bizloc_map.dart';
import '../widgets/brand.dart';
import '../widgets/business_icons.dart';
import '../widgets/filters_sheet.dart';
import '../widgets/location_card.dart';
import '../widgets/ranked_list.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_toggle.dart';
import '../widgets/top_picks_panel.dart';
import '../widgets/weight_sheet.dart';

/// Map plus ranked list. Side by side at 900 px and wider; on phones the
/// list is a draggable sheet over a full-screen map.
class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key, required this.criteria});

  final SearchCriteria? criteria;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  static const wideBreakpoint = 900.0;

  final _cardKeys = <String, GlobalKey>{};
  bool _showDensity = false;

  GlobalKey _keyFor(String id) => _cardKeys.putIfAbsent(id, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    // A refreshed or shared link: bring the search form in line with it.
    final criteria = widget.criteria;
    if (criteria != null &&
        ref.read(searchFormProvider).toCriteria() != criteria) {
      Future.microtask(
        () => ref.read(searchFormProvider.notifier).applyCriteria(criteria),
      );
    }
  }

  void _openDetail(ScoredLocation s) =>
      context.push(AppRoutes.location(s.id, widget.criteria!));

  void _selectFromList(ScoredLocation s) =>
      ref.read(selectionProvider.notifier).select(s.id, SelectionSource.list);

  void _selectFromMap(String id) {
    ref.read(selectionProvider.notifier).select(id, SelectionSource.map);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = _cardKeys[id]?.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
          alignment: 0.1,
        );
      }
    });
  }

  void _toggleCompare(String id) {
    final ok = ref.read(compareProvider.notifier).toggle(id);
    if (!ok) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('You can compare up to 3 locations.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final criteria = widget.criteria;
    if (criteria == null) {
      return Scaffold(
        appBar: AppBar(title: const BizlocLogo()),
        body: Center(
          child: MessageView(
            icon: Icons.travel_explore,
            title: 'No search yet',
            message: 'Pick a city and a business type to see locations.',
            actionLabel: 'Start a search',
            onAction: () => context.go(AppRoutes.search),
          ),
        ),
      );
    }

    final results = ref.watch(resultsProvider(criteria));
    final visible = ref.watch(visibleResultsProvider(criteria));
    final data = results.value;
    final wide = MediaQuery.sizeOf(context).width >= wideBreakpoint;
    final selection = ref.watch(selectionProvider);
    final compareIds = ref.watch(compareProvider);

    final height = MediaQuery.sizeOf(context).height;
    final map = _MapPane(
      fitPadding: wide
          ? const EdgeInsets.fromLTRB(48, 72, 48, 48)
          : EdgeInsets.fromLTRB(32, 72, 32, height * 0.5),
      locations: visible.value ?? const [],
      fallbackCenter: data?.city.center ?? const GeoPoint(29.7604, -95.3698),
      selectedId: selection?.id,
      flyToSelection: selection?.source == SelectionSource.list,
      showDensity: _showDensity,
      onToggleDensity: () => setState(() => _showDensity = !_showDensity),
      onSelect: _selectFromMap,
      loading: results.isLoading,
    );

    Widget list(ScrollController? controller) => _ResultsList(
      criteria: criteria,
      controller: controller,
      selectedId: selection?.id,
      compareIds: compareIds,
      keyFor: _keyFor,
      onSelect: _selectFromList,
      onOpen: _openDetail,
      onToggleCompare: _toggleCompare,
      showDragHandle: !wide,
    );

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        leading: context.canPop()
            ? null
            : IconButton(
                tooltip: 'New search',
                icon: const Icon(Icons.arrow_back),
                onPressed: () => context.go(AppRoutes.search),
              ),
        title: _ResultsTitle(data: data, criteria: criteria),
        actions: [
          if (data != null) ...[
            _ActionButton(
              key: const Key('open-weights'),
              icon: Icons.tune,
              label: 'Priorities',
              wide: wide,
              badge: ref.watch(weightsProvider).isNotEmpty,
              onPressed: () => showWeightSheet(context, data.business),
            ),
            _ActionButton(
              key: const Key('open-filters'),
              icon: Icons.filter_list,
              label: 'Filters',
              wide: wide,
              badge: ref.watch(filtersProvider).isActive,
              onPressed: () => showFiltersSheet(
                context,
                data.ranked
                    .map((s) => s.location.metrics.monthlyRent)
                    .fold<double>(2000, math.max),
              ),
            ),
          ],
          const ThemeToggleButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: wide
          ? Row(
              children: [
                Expanded(child: map),
                const VerticalDivider(width: 1),
                SizedBox(width: 480, child: list(null)),
              ],
            )
          : Stack(
              children: [
                Positioned.fill(child: map),
                DraggableScrollableSheet(
                  initialChildSize: 0.5,
                  minChildSize: 0.16,
                  maxChildSize: 0.94,
                  snap: true,
                  snapSizes: const [0.16, 0.5, 0.94],
                  builder: (context, controller) => Material(
                    elevation: 12,
                    color: Theme.of(context).colorScheme.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: list(controller),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: compareIds.isEmpty
          ? null
          : _CompareBar(criteria: criteria, ids: compareIds),
    );
  }
}

class _ResultsTitle extends StatelessWidget {
  const _ResultsTitle({required this.data, required this.criteria});

  final ResultsData? data;
  final SearchCriteria criteria;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final text = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(businessIcon(criteria.businessTypeId)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                d == null
                    ? 'Analyzing locations...'
                    : '${d.business.name} in ${d.city.displayName}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                '${UiFormat.number(criteria.requiredSqFt)} sq ft'
                '  ·  ${UiFormat.money(criteria.monthlyBudget)}/mo budget',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.wide,
    required this.badge,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool wide;
  final bool badge;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final iconWidget = Badge(isLabelVisible: badge, child: Icon(icon));
    if (!wide) {
      return IconButton(tooltip: label, onPressed: onPressed, icon: iconWidget);
    }
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: TextButton.icon(
        onPressed: onPressed,
        icon: iconWidget,
        label: Text(label),
      ),
    );
  }
}

class _MapPane extends StatelessWidget {
  const _MapPane({
    required this.fitPadding,
    required this.locations,
    required this.fallbackCenter,
    required this.selectedId,
    required this.flyToSelection,
    required this.showDensity,
    required this.onToggleDensity,
    required this.onSelect,
    required this.loading,
  });

  final List<ScoredLocation> locations;
  final GeoPoint fallbackCenter;
  final String? selectedId;
  final bool flyToSelection;
  final bool showDensity;
  final VoidCallback onToggleDensity;
  final ValueChanged<String> onSelect;
  final bool loading;
  final EdgeInsets fitPadding;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: BizlocMap(
            // Re-create the map when results first arrive so the camera
            // fits them.
            key: ValueKey(locations.isEmpty),
            locations: locations,
            fallbackCenter: fallbackCenter,
            selectedId: selectedId,
            flyToSelection: flyToSelection,
            showDensity: showDensity,
            onSelect: onSelect,
            fitPadding: fitPadding,
          ),
        ),
        Positioned(
          top: 12,
          left: 12,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              const ScoreLegend(),
              FilterChip(
                key: const Key('density-toggle'),
                avatar: const Icon(Icons.blur_on, size: 18),
                label: const Text('Density'),
                selected: showDensity,
                onSelected: (_) => onToggleDensity(),
                tooltip: 'Show population density',
              ),
            ],
          ),
        ),
        if (loading)
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }
}

class _ResultsList extends ConsumerWidget {
  const _ResultsList({
    required this.criteria,
    required this.controller,
    required this.selectedId,
    required this.compareIds,
    required this.keyFor,
    required this.onSelect,
    required this.onOpen,
    required this.onToggleCompare,
    required this.showDragHandle,
  });

  final SearchCriteria criteria;
  final ScrollController? controller;
  final String? selectedId;
  final List<String> compareIds;
  final GlobalKey Function(String) keyFor;
  final ValueChanged<ScoredLocation> onSelect;
  final ValueChanged<ScoredLocation> onOpen;
  final ValueChanged<String> onToggleCompare;
  final bool showDragHandle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(resultsProvider(criteria));
    final visible = ref.watch(visibleResultsProvider(criteria));
    final text = Theme.of(context).textTheme;

    final List<Widget> children;
    if (results.hasError && !results.isLoading) {
      children = [
        MessageView(
          key: const Key('results-error'),
          icon: Icons.cloud_off,
          isError: true,
          title: 'Could not load locations',
          message:
              'Something went wrong while analyzing this area. '
              'Please try again.',
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(resultsProvider(criteria)),
        ),
      ];
    } else if (!results.hasValue) {
      children = [
        Text('Scoring candidate sites...', style: text.titleSmall),
        const SizedBox(height: 12),
        for (var i = 0; i < 4; i++) ...[
          const LocationCardSkeleton(),
          const SizedBox(height: kLocationCardGap),
        ],
      ];
    } else {
      final data = results.requireValue;
      final shown = visible.value ?? const <ScoredLocation>[];
      children = [
        _Summary(data: data, shownCount: shown.length),
        const SizedBox(height: 16),
        if (shown.isEmpty)
          MessageView(
            key: const Key('results-empty'),
            icon: Icons.filter_alt_off,
            title: 'No locations match your filters',
            message: 'Try a lower minimum score or a higher rent limit.',
            actionLabel: 'Reset filters',
            onAction: () => ref.read(filtersProvider.notifier).reset(),
          )
        else ...[
          TopPicksPanel(
            picks: shown.take(3).toList(),
            onOpen: onOpen,
            onSelect: onSelect,
          ),
          const SizedBox(height: 20),
          Semantics(
            header: true,
            child: Text(
              'All locations (${shown.length})',
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          Text(
            'Ranked by location score. Tap a card to find it on the map.',
            style: text.bodySmall,
          ),
          const SizedBox(height: 10),
          AnimatedRankedList(
            items: shown,
            itemKeys: keyFor,
            itemBuilder: (context, s, rank) => LocationCard(
              key: Key('location-card-${s.id}'),
              scored: s,
              rank: data.rankOf(s.id),
              selected: s.id == selectedId,
              inCompare: compareIds.contains(s.id),
              onTap: () => onSelect(s),
              onOpen: () => onOpen(s),
              onToggleCompare: () => onToggleCompare(s.id),
            ),
          ),
        ],
        const AppFooter(),
      ];
    }

    return ListView(
      controller: controller,
      padding: EdgeInsets.fromLTRB(16, showDragHandle ? 0 : 16, 16, 24),
      children: [
        if (showDragHandle)
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ...children,
      ],
    );
  }
}

class _Summary extends ConsumerWidget {
  const _Summary({required this.data, required this.shownCount});

  final ResultsData data;
  final int shownCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final filtered = data.ranked.length - shownCount;
    final best = data.ranked.isEmpty ? null : data.ranked.first;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Chip(
          avatar: const Icon(Icons.place_outlined, size: 18),
          label: Text('${data.ranked.length} sites analyzed'),
        ),
        if (best != null)
          Chip(
            avatar: Icon(
              Icons.emoji_events_outlined,
              size: 18,
              color: scheme.tertiary,
            ),
            label: Text('Best score ${best.overall.round()}'),
          ),
        if (filtered > 0)
          ActionChip(
            avatar: const Icon(Icons.filter_alt_off, size: 18),
            label: Text('$filtered hidden by filters'),
            onPressed: () => ref.read(filtersProvider.notifier).reset(),
          ),
        const SampleDataBadge(compact: true),
      ],
    );
  }
}

class _CompareBar extends ConsumerWidget {
  const _CompareBar({required this.criteria, required this.ids});

  final SearchCriteria criteria;
  final List<String> ids;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final canCompare = ids.length >= CompareNotifier.minItems;
    return Material(
      elevation: 8,
      color: scheme.surfaceContainer,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              const Icon(Icons.compare_arrows),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  canCompare
                      ? '${ids.length} selected to compare'
                      : 'Select one more location to compare',
                ),
              ),
              TextButton(
                onPressed: ref.read(compareProvider.notifier).clear,
                child: const Text('Clear'),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const Key('compare-button'),
                onPressed: canCompare
                    ? () => context.push(AppRoutes.compare(criteria, ids))
                    : null,
                child: const Text('Compare'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
