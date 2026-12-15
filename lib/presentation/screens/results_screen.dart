import 'dart:math' as math;

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/compare_notifier.dart';
import '../../application/filters_notifier.dart';
import '../../application/results_notifier.dart';
import '../../application/search_form_notifier.dart';
import '../../application/selection_notifier.dart';
import '../../application/sort_notifier.dart';
import '../../application/weights_notifier.dart';
import '../../domain/entities/entities.dart';
import '../format.dart';
import '../routes.dart';
import '../widgets/app_panel.dart';
import '../widgets/bizloc_map.dart';
import '../widgets/brand.dart';
import '../widgets/business_icons.dart';
import '../widgets/filters_sheet.dart';
import '../widgets/guided_tour.dart';
import '../widgets/location_card.dart';
import '../widgets/ranked_list.dart';
import '../widgets/site_callout.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_toggle.dart';
import '../widgets/top_picks_panel.dart';
import '../widgets/weight_sheet.dart';

/// The app's home: a map and the ranked list of candidate sites.
///
/// On wide screens the list sits in a left panel with the search field on
/// top and the map fills the rest. On phones the map is full screen, the
/// search field floats over it, and the list is a draggable sheet.
class ResultsScreen extends ConsumerStatefulWidget {
  const ResultsScreen({super.key, required this.criteria, this.tour = false});

  final SearchCriteria? criteria;

  /// Start the guided tour once results load (the `?tour=1` link).
  final bool tour;

  @override
  ConsumerState<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends ConsumerState<ResultsScreen> {
  static const wideBreakpoint = kWideBreakpoint;
  static const panelWidth = kSidePanelWidth;

  final _listKey = GlobalKey<AnimatedRankedListState>();
  final _shortcutsFocus = FocusNode(debugLabel: 'results');
  bool _showDensity = false;
  bool _touring = false;
  bool _autoTourDone = false;

  @override
  void initState() {
    super.initState();
    _syncForm();
  }

  @override
  void dispose() {
    _shortcutsFocus.dispose();
    super.dispose();
  }

  void _startTour() {
    ref.read(selectionProvider.notifier).clear();
    setState(() => _touring = true);
  }

  void _endTour() {
    if (!mounted) return;
    setState(() => _touring = false);
    _shortcutsFocus.requestFocus();
  }

  /// The tour's stops, top to bottom through the screen. [first] is the
  /// site at the top of the list.
  List<TourStep> _tourSteps({
    required bool wide,
    required ResultsData data,
    required SearchCriteria criteria,
    required ScoredLocation first,
  }) {
    final selection = ref.read(selectionProvider.notifier);
    final business = data.business.name.toLowerCase();
    final article = RegExp('^[aeiou]').hasMatch(business) ? 'an' : 'a';
    final topInset = MediaQuery.paddingOf(context).top;
    return [
      TourStep(
        title: 'A quick tour',
        body:
            'Bizloc scores every candidate site for a new business and '
            'explains each score. This search is for $article $business in '
            '${data.city.name}: ${UiFormat.number(criteria.requiredSqFt)} '
            'sq ft, up to ${UiFormat.money(criteria.monthlyBudget)} a month. '
            'All of the data is generated sample data.',
      ),
      TourStep(
        target: const Key('edit-search'),
        title: 'Your search',
        body:
            'Business type, city, space and budget. '
            '${wide ? 'Click here, or press / anywhere,' : 'Tap here'} to run '
            'a new analysis. Every screen has its own link, so any result '
            'can be shared.',
      ),
      TourStep(
        target: wide ? const Key('map-pane') : null,
        area: wide
            ? null
            : (screen) => Rect.fromLTRB(
                0,
                topInset + 72,
                screen.width,
                screen.height * 0.5 - 4,
              ),
        title: 'Every site on the map',
        body:
            'Each pin is a candidate site with its score out of 100, colored '
            'by band. Zoomed out, nearby sites merge into one marker that '
            'shows the best score inside it and how many sites it holds.',
      ),
      const TourStep(
        target: Key('map-controls'),
        title: 'Legend and density',
        body:
            'The score bands at a glance. Density shades the map by '
            'population, so you can see where the people are.',
      ),
      const TourStep(
        target: Key('top-picks'),
        title: 'Recommended locations',
        body:
            'The three best fits. Each one comes with a verdict: the factors '
            'carrying its score and the one holding it back, in terms of your '
            'own budget and space.',
      ),
      TourStep(
        target: Key('location-card-${first.id}'),
        title: 'Every site, ranked',
        body:
            'Each card has the score over a strip where every other site is a '
            'tick, so you can see where it stands. Below it: the numbers '
            'behind the score, and 3-year survival odds next to the '
            "industry's typical rate.",
      ),
      if (wide)
        TourStep(
          target: const Key('site-callout'),
          onEnter: () => selection.select(first.id, SelectionSource.list),
          title: 'Find it on the map',
          body:
              'Clicking a card flies the map to the site and opens a summary. '
              'The arrow keys (or j and k) step through the sites, and Esc '
              'closes it.',
        ),
      TourStep(
        target: const Key('sort-menu'),
        onEnter: selection.clear,
        title: 'Sort',
        body:
            'Reorder the list by 3-year survival, lowest rent or fewest '
            'competitors. Cards keep their score rank, so you never lose '
            'track of the best match.',
      ),
      const TourStep(
        target: Key('open-weights'),
        title: 'Your priorities',
        body:
            'Say what matters most: foot traffic, rent, safety and more. The '
            'ranking re-sorts live as you drag, with no new search.',
      ),
      const TourStep(
        target: Key('open-filters'),
        title: 'Filters',
        body: 'Hide sites below a minimum score or above a rent limit.',
      ),
      TourStep(
        target: Key('compare-toggle-${first.id}'),
        title: 'Compare',
        body:
            'Add two or three sites to compare them side by side: every '
            'factor in one table, and a radar chart of their strengths.',
      ),
      TourStep(
        title: 'The full picture',
        body:
            'Open any site for its score breakdown, an AI estimate of its odds '
            'of surviving 1, 3 and 5 years, nearby competitors and their '
            'ratings, rent against your budget, and zoning.',
        actionLabel: 'Open the top pick',
        onAction: () {
          _endTour();
          _openDetail(first);
        },
      ),
    ];
  }

  @override
  void didUpdateWidget(ResultsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.criteria != widget.criteria) _syncForm();
  }

  /// Keeps the search form in line with the results on screen (a shared
  /// link, a refresh, or the default search).
  void _syncForm() {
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
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _listKey.currentState?.reveal(id),
    );
  }

  /// Moves the selection [delta] places through the list as shown: the
  /// map flies to the site and the list scrolls to its card.
  void _step(List<ScoredLocation> listed, String? currentId, int delta) {
    if (listed.isEmpty) return;
    final current = listed.indexWhere((s) => s.id == currentId);
    final next = current < 0
        ? (delta > 0 ? 0 : listed.length - 1)
        : (current + delta).clamp(0, listed.length - 1);
    final id = listed[next].id;
    ref.read(selectionProvider.notifier).select(id, SelectionSource.list);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _listKey.currentState?.reveal(id),
    );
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
        body: Center(
          child: MessageView(
            icon: Icons.travel_explore,
            title: 'No search yet',
            message: 'Pick a city and a business type to see locations.',
            actionLabel: 'New analysis',
            onAction: () => context.push(AppRoutes.search),
          ),
        ),
      );
    }

    final results = ref.watch(resultsProvider(criteria));
    final visible = ref.watch(visibleResultsProvider(criteria));
    final data = results.value;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= wideBreakpoint;
    final selection = ref.watch(selectionProvider);
    final compareIds = ref.watch(compareProvider);
    final topInset = MediaQuery.paddingOf(context).top;
    final listed = ref.watch(listedResultsProvider(criteria)).value ?? const [];
    ScoredLocation? selected;
    for (final s in visible.value ?? const <ScoredLocation>[]) {
      if (s.id == selection?.id) selected = s;
    }

    final map = _MapPane(
      callout: !wide || selected == null || data == null
          ? null
          : SiteCallout(
              key: ValueKey(selected.id),
              scored: selected,
              rank: data.rankOf(selected.id),
              cohort: [for (final s in data.ranked) s.overall],
              criteria: criteria,
              inCompare: compareIds.contains(selected.id),
              onOpen: () => _openDetail(selected!),
              onToggleCompare: () => _toggleCompare(selected!.id),
              onClose: () => ref.read(selectionProvider.notifier).clear(),
            ),
      fitPadding: wide
          ? const EdgeInsets.fromLTRB(56, 72, 56, 56)
          : EdgeInsets.fromLTRB(32, topInset + 132, 32, size.height * 0.5),
      overlayTop: wide ? 12 : topInset + 80,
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
      listKey: _listKey,
      onSelect: _selectFromList,
      onOpen: _openDetail,
      onToggleCompare: _toggleCompare,
      onTour: _startTour,
      showDragHandle: !wide,
    );

    final header = _SearchHeader(data: data, criteria: criteria);
    final scheme = Theme.of(context).colorScheme;

    if (widget.tour && !_autoTourDone && data != null && listed.isNotEmpty) {
      _autoTourDone = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _startTour();
      });
    }

    final scaffold = Scaffold(
      body: _Shortcuts(
        focusNode: _shortcutsFocus,
        onSearch: () => context.push(AppRoutes.search),
        onClear: () => ref.read(selectionProvider.notifier).clear(),
        onStep: (delta) => _step(listed, selection?.id, delta),
        child: wide
            ? Row(
                children: [
                  SizedBox(
                    width: panelWidth,
                    child: SafeArea(
                      right: false,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                            child: header,
                          ),
                          const Divider(height: 1),
                          Expanded(child: list(null)),
                        ],
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: KeyedSubtree(key: const Key('map-pane'), child: map),
                  ),
                ],
              )
            : Stack(
                children: [
                  Positioned.fill(child: map),
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                        child: Material(
                          color: scheme.surfaceContainerLowest,
                          elevation: 1,
                          shadowColor: Colors.black26,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              BizlocRadius.sheet,
                            ),
                            side: BorderSide(color: scheme.outlineVariant),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(4, 4, 0, 4),
                            child: header,
                          ),
                        ),
                      ),
                    ),
                  ),
                  DraggableScrollableSheet(
                    initialChildSize: 0.5,
                    minChildSize: 0.16,
                    maxChildSize: 0.92,
                    snap: true,
                    snapSizes: const [0.16, 0.5, 0.92],
                    builder: (context, controller) => Material(
                      elevation: 1,
                      shadowColor: Colors.black26,
                      color: scheme.surface,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(BizlocRadius.sheet),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: list(controller),
                    ),
                  ),
                ],
              ),
      ),
      bottomNavigationBar: compareIds.isEmpty
          ? null
          : _CompareBar(criteria: criteria, ids: compareIds),
    );

    // The scaffold stays the first child either way, so starting or ending
    // the tour keeps the map and list as they are.
    return Stack(
      children: [
        scaffold,
        if (_touring && data != null && listed.isNotEmpty)
          Positioned.fill(
            child: GuidedTour(
              steps: _tourSteps(
                wide: wide,
                data: data,
                criteria: criteria,
                first: listed.first,
              ),
              root: context,
              onClose: _endTour,
            ),
          ),
      ],
    );
  }
}

/// The current search as a tappable field (opens "New analysis"), plus the
/// priorities, filters and theme controls.
class _SearchHeader extends ConsumerWidget {
  const _SearchHeader({required this.data, required this.criteria});

  final ResultsData? data;
  final SearchCriteria criteria;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = data;
    return Row(
      children: [
        Expanded(
          child: _SearchField(data: d, criteria: criteria),
        ),
        if (d != null) ...[
          _HeaderIcon(
            key: const Key('open-weights'),
            icon: Icons.tune,
            label: 'Priorities',
            badge: ref.watch(weightsProvider).isNotEmpty,
            onPressed: () => showWeightSheet(context, d.business),
          ),
          _HeaderIcon(
            key: const Key('open-filters'),
            icon: Icons.filter_list,
            label: 'Filters',
            badge: ref.watch(filtersProvider).isActive,
            onPressed: () => showFiltersSheet(
              context,
              d.ranked
                  .map((s) => s.location.metrics.monthlyRent)
                  .fold<double>(2000, math.max),
            ),
          ),
        ],
        const ThemeToggleButton(),
      ],
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.data, required this.criteria});

  final ResultsData? data;
  final SearchCriteria criteria;

  @override
  Widget build(BuildContext context) {
    final d = data;
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final title = d == null
        ? 'Analyzing locations...'
        : '${d.business.name} in ${d.city.name}';
    final subtitle =
        '${UiFormat.number(criteria.requiredSqFt)} sq ft, '
        'up to ${UiFormat.money(criteria.monthlyBudget)}/mo';
    return Semantics(
      button: true,
      label: 'Change search. $title, $subtitle',
      excludeSemantics: true,
      child: InkWell(
        key: const Key('edit-search'),
        borderRadius: BorderRadius.circular(BizlocRadius.card),
        onTap: () => context.push(AppRoutes.search),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              Icon(
                businessIcon(criteria.businessTypeId),
                size: 22,
                color: scheme.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall,
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.expand_more, size: 20, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    super.key,
    required this.icon,
    required this.label,
    required this.badge,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool badge;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    icon: Badge(isLabelVisible: badge, child: Icon(icon)),
  );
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
    required this.overlayTop,
    this.callout,
  });

  /// Floating card for the selected site (wide screens only).
  final Widget? callout;
  final double overlayTop;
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
          top: overlayTop,
          left: 12,
          // Bounded on both sides so the controls wrap on narrow screens
          // instead of running off the edge.
          right: 12,
          child: Align(
            alignment: Alignment.topLeft,
            // Sized to its content, so the tour's spotlight hugs it.
            child: Wrap(
              key: const Key('map-controls'),
              spacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const ScoreLegend(),
                MapPillToggle(
                  key: const Key('density-toggle'),
                  icon: Icons.blur_on,
                  label: 'Density',
                  selected: showDensity,
                  onChanged: (_) => onToggleDensity(),
                  tooltip: 'Show population density',
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: 28,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween(
                      begin: const Offset(0, 0.08),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: callout ?? const SizedBox.shrink(),
              ),
            ),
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
    required this.listKey,
    required this.onSelect,
    required this.onOpen,
    required this.onToggleCompare,
    required this.onTour,
    required this.showDragHandle,
  });

  final VoidCallback onTour;
  final SearchCriteria criteria;
  final ScrollController? controller;
  final String? selectedId;
  final List<String> compareIds;
  final GlobalKey<AnimatedRankedListState> listKey;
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
          message: 'Scoring stopped before it finished. Retry to run it again.',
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
      final cohort = [for (final s in data.ranked) s.overall];
      final listed = ref.watch(listedResultsProvider(criteria)).value ?? shown;
      final hover = ref.read(hoverProvider.notifier);
      children = [
        _Summary(data: data, shownCount: shown.length, onTour: onTour),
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
            key: const Key('top-picks'),
            picks: shown.take(3).toList(),
            cohort: cohort,
            criteria: criteria,
            onOpen: onOpen,
            onSelect: onSelect,
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'All locations (${shown.length})',
                    style: text.titleMedium,
                  ),
                ),
              ),
              const _SortMenu(),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedRankedList(
            key: listKey,
            items: listed,
            itemBuilder: (context, s, rank) => MouseRegion(
              onEnter: (_) => hover.enter(s.id),
              onExit: (_) => hover.exit(s.id),
              child: LocationCard(
                key: Key('location-card-${s.id}'),
                scored: s,
                rank: data.rankOf(s.id),
                cohort: cohort,
                selected: s.id == selectedId,
                inCompare: compareIds.contains(s.id),
                onTap: () => onSelect(s),
                onOpen: () => onOpen(s),
                onToggleCompare: () => onToggleCompare(s.id),
              ),
            ),
          ),
        ],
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
  const _Summary({
    required this.data,
    required this.shownCount,
    required this.onTour,
  });

  final ResultsData data;
  final int shownCount;
  final VoidCallback onTour;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final filtered = data.ranked.length - shownCount;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Wrap(
                spacing: 12,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    '${data.ranked.length} sites scored in ${data.city.name}',
                    style: text.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SampleDataBadge(compact: true),
                ],
              ),
            ),
            Tooltip(
              message: 'A one-minute guided tour of the app',
              child: TextButton.icon(
                key: const Key('start-tour'),
                onPressed: onTour,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.only(left: 8, right: 4),
                  minimumSize: const Size(0, 48),
                ),
                icon: const Icon(Icons.play_circle_outline, size: 18),
                label: const Text('Tour'),
              ),
            ),
          ],
        ),
        if (filtered > 0)
          TextButton.icon(
            icon: const Icon(Icons.filter_alt_off, size: 18),
            label: Text('$filtered hidden by filters. Show all'),
            onPressed: () => ref.read(filtersProvider.notifier).reset(),
          ),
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
      color: scheme.surfaceContainerLowest,
      shape: Border(top: BorderSide(color: scheme.outlineVariant)),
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

/// "Sort: Best match" menu above the full list.
class _SortMenu extends ConsumerWidget {
  const _SortMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(sortProvider);
    final scheme = Theme.of(context).colorScheme;
    return MenuAnchor(
      alignmentOffset: const Offset(0, 4),
      menuChildren: [
        for (final o in SortOrder.values)
          MenuItemButton(
            key: Key('sort-${o.name}'),
            leadingIcon: Icon(
              Icons.check,
              size: 18,
              color: o == order ? scheme.primary : Colors.transparent,
            ),
            onPressed: () => ref.read(sortProvider.notifier).set(o),
            child: Text(o.label),
          ),
      ],
      builder: (context, controller, _) => TextButton.icon(
        key: const Key('sort-menu'),
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurfaceVariant,
          padding: const EdgeInsets.only(left: 12, right: 4),
          minimumSize: const Size(0, 48),
        ),
        iconAlignment: IconAlignment.end,
        icon: const Icon(Icons.expand_more, size: 18),
        label: Text(
          order == SortOrder.bestMatch ? 'Sort' : order.label,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

/// Keyboard shortcuts for the home screen: "/" starts a new analysis, the
/// arrow keys (or j and k) step through the sites, Escape clears the
/// selection.
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({
    required this.focusNode,
    required this.onSearch,
    required this.onClear,
    required this.onStep,
    required this.child,
  });

  final FocusNode focusNode;
  final VoidCallback onSearch;
  final VoidCallback onClear;
  final ValueChanged<int> onStep;
  final Widget child;

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.slash): onSearch,
      const SingleActivator(LogicalKeyboardKey.escape): onClear,
      const SingleActivator(LogicalKeyboardKey.arrowDown): () => onStep(1),
      const SingleActivator(LogicalKeyboardKey.arrowUp): () => onStep(-1),
      const SingleActivator(LogicalKeyboardKey.keyJ): () => onStep(1),
      const SingleActivator(LogicalKeyboardKey.keyK): () => onStep(-1),
    },
    child: Focus(focusNode: focusNode, autofocus: true, child: child),
  );
}
