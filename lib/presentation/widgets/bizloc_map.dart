import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_marker_cluster/flutter_map_marker_cluster.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart' hide Path;
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../application/providers.dart';
import '../../application/selection_notifier.dart';
import '../../domain/entities/entities.dart';

LatLng _ll(GeoPoint p) => LatLng(p.latitude, p.longitude);

/// OpenStreetMap with score-colored, clustered pins.
///
/// * Tapping a pin calls [onSelect].
/// * When [selectedId] changes and [flyToSelection] is true, the camera
///   animates to that location.
/// * The selected location's competitors are drawn as small markers.
/// * [showDensity] adds a population-density heat layer.
class BizlocMap extends ConsumerStatefulWidget {
  const BizlocMap({
    super.key,
    required this.locations,
    required this.fallbackCenter,
    this.selectedId,
    this.flyToSelection = true,
    this.onSelect,
    this.showDensity = false,
    this.interactive = true,
    this.initialZoom,
    this.fitPadding = const EdgeInsets.all(48),
  });

  final List<ScoredLocation> locations;
  final GeoPoint fallbackCenter;
  final String? selectedId;
  final bool flyToSelection;
  final ValueChanged<String>? onSelect;
  final bool showDensity;
  final bool interactive;
  final double? initialZoom;

  /// Padding for the initial fit, e.g. to keep pins clear of a bottom sheet.
  final EdgeInsets fitPadding;

  @override
  ConsumerState<BizlocMap> createState() => _BizlocMapState();
}

class _BizlocMapState extends ConsumerState<BizlocMap>
    with TickerProviderStateMixin {
  final _controller = MapController();
  AnimationController? _flight;

  ScoredLocation? get _selected {
    for (final l in widget.locations) {
      if (l.id == widget.selectedId) return l;
    }
    return null;
  }

  @override
  void didUpdateWidget(BizlocMap old) {
    super.didUpdateWidget(old);
    final target = _selected;
    if (widget.selectedId != old.selectedId &&
        widget.flyToSelection &&
        target != null) {
      _flyTo(_ll(target.location.point), 14.5);
    }
  }

  /// Animates center and zoom together (flutter_map has no built-in
  /// animated move).
  void _flyTo(LatLng to, double zoom) {
    final camera = _controller.camera;
    final latTween = Tween(begin: camera.center.latitude, end: to.latitude);
    final lngTween = Tween(begin: camera.center.longitude, end: to.longitude);
    final zoomTween = Tween(
      begin: camera.zoom,
      end: math.max(zoom, camera.zoom),
    );
    _flight?.dispose();
    final flight = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _flight = flight;
    final curve = CurvedAnimation(parent: flight, curve: Curves.easeInOutCubic);
    flight.addListener(() {
      _controller.move(
        LatLng(latTween.evaluate(curve), lngTween.evaluate(curve)),
        zoomTween.evaluate(curve),
      );
    });
    flight.forward();
  }

  @override
  void dispose() {
    _flight?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tiles = ref.watch(mapTilesEnabledProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final points = [for (final l in widget.locations) _ll(l.location.point)];
    final selected = _selected;
    final hoveredId = ref.watch(hoverProvider);
    // Markers paint in list order: put the hovered and selected pins last
    // so they draw on top of their neighbours.
    int lift(ScoredLocation l) => l.id == widget.selectedId
        ? 2
        : l.id == hoveredId
        ? 1
        : 0;
    final ordered = [...widget.locations]
      ..sort((a, b) => lift(a).compareTo(lift(b)));

    final MapOptions options;
    if (points.length >= 2) {
      options = MapOptions(
        initialCameraFit: CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(points),
          padding: widget.fitPadding,
          maxZoom: 15,
        ),
        interactionOptions: _interaction,
        backgroundColor: dark
            ? const Color(0xFF1E2023)
            : const Color(0xFFECEEF1),
      );
    } else {
      options = MapOptions(
        initialCenter: points.isEmpty
            ? _ll(widget.fallbackCenter)
            : points.first,
        initialZoom: widget.initialZoom ?? 11,
        interactionOptions: _interaction,
        backgroundColor: dark
            ? const Color(0xFF1E2023)
            : const Color(0xFFECEEF1),
      );
    }

    return Semantics(
      label: 'Map of ${widget.locations.length} candidate locations',
      child: FlutterMap(
        mapController: _controller,
        options: options,
        children: [
          if (tiles)
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.mobinatoorani.bizlocdemo',
              maxNativeZoom: 19,
              tileBuilder: dark ? _darkTiles : _lightTiles,
            ),
          if (widget.showDensity) CircleLayer(circles: _densityCircles()),
          if (selected != null)
            MarkerLayer(
              markers: [
                for (final c in selected.location.metrics.competitors)
                  Marker(
                    point: _ll(c.location),
                    width: 22,
                    height: 22,
                    child: _CompetitorPin(competitor: c),
                  ),
              ],
            ),
          MarkerClusterLayerWidget(
            options: MarkerClusterLayerOptions(
              maxClusterRadius: 40,
              disableClusteringAtZoom: 13,
              size: const Size(54, 42),
              padding: const EdgeInsets.all(60),
              markers: [
                for (final l in ordered)
                  Marker(
                    key: ValueKey(l.id),
                    point: _ll(l.location.point),
                    // The pin sits above its point, with the tail's tip on
                    // the address.
                    alignment: Alignment.topCenter,
                    width: l.id == widget.selectedId ? 44 : 36,
                    height: l.id == widget.selectedId ? 38 : 32,
                    child: _ScorePin(
                      scored: l,
                      selected: l.id == widget.selectedId,
                      hovered: l.id == hoveredId,
                    ),
                  ),
              ],
              onMarkerTap: (marker) {
                final key = marker.key;
                if (key is ValueKey<String>) widget.onSelect?.call(key.value);
              },
              builder: (context, markers) => _ClusterBubble(
                count: markers.length,
                bestScore: _bestScore(markers),
              ),
            ),
          ),
          // OSM tile policy: always attribute. RichAttributionWidget
          // prefixes the copyright sign.
          const RichAttributionWidget(
            showFlutterMapAttribution: false,
            attributions: [TextSourceAttribution('OpenStreetMap contributors')],
          ),
        ],
      ),
    );
  }

  /// Highest score among a cluster's markers, so clusters keep the color
  /// of their best location.
  double _bestScore(List<Marker> markers) {
    final ids = {
      for (final m in markers)
        if (m.key case ValueKey<String>(:final value)) value,
    };
    var best = 0.0;
    for (final l in widget.locations) {
      if (ids.contains(l.id) && l.overall > best) best = l.overall;
    }
    return best;
  }

  InteractionOptions get _interaction => InteractionOptions(
    flags: widget.interactive
        ? InteractiveFlag.all & ~InteractiveFlag.rotate
        : InteractiveFlag.none,
  );

  List<CircleMarker> _densityCircles() {
    if (widget.locations.isEmpty) return const [];
    final densities = widget.locations.map(
      (l) => l.location.metrics.densityPerSqMi,
    );
    final lo = densities.reduce(math.min);
    final hi = densities.reduce(math.max);
    return [
      for (final l in widget.locations)
        CircleMarker(
          point: _ll(l.location.point),
          radius: 700,
          useRadiusInMeter: true,
          color: Color.lerp(
            BizlocColors.accent.withValues(alpha: 0.06),
            BizlocColors.accent.withValues(alpha: 0.38),
            hi > lo
                ? (l.location.metrics.densityPerSqMi - lo) / (hi - lo)
                : 0.5,
          )!,
        ),
    ];
  }

  /// Near-grayscale, slightly lifted OSM tiles so the score pins are the
  /// only strong color on the map.
  static Widget _lightTiles(BuildContext context, Widget tile, TileImage _) =>
      ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          0.300, 0.470, 0.050, 0, 30, //
          0.230, 0.540, 0.050, 0, 30, //
          0.230, 0.470, 0.120, 0, 28, //
          0, 0, 0, 1, 0,
        ]),
        child: tile,
      );

  /// Inverted grayscale tiles for dark mode.
  static Widget _darkTiles(BuildContext context, Widget tile, TileImage _) =>
      ColorFiltered(
        colorFilter: const ColorFilter.matrix([
          -0.153, -0.515, -0.052, 0, 205, //
          -0.153, -0.515, -0.052, 0, 207, //
          -0.153, -0.515, -0.052, 0, 210, //
          0, 0, 0, 1, 0,
        ]),
        child: tile,
      );
}

/// Score pin: the number on a small plate in the score color, with a tail
/// that points at the address.
class _ScorePin extends StatelessWidget {
  const _ScorePin({
    required this.scored,
    required this.selected,
    this.hovered = false,
  });

  final ScoredLocation scored;
  final bool selected;

  /// Its card is under the mouse: the pin lifts, growing from the tail's
  /// tip so it keeps pointing at the same address.
  final bool hovered;

  static const _tail = 6.0;

  @override
  Widget build(BuildContext context) {
    final color = BizlocColors.forScore(scored.overall);
    final edge = selected
        ? Theme.of(context).colorScheme.onSurface
        : Colors.white;
    return Semantics(
      button: true,
      selected: selected,
      label:
          '${scored.location.neighborhood}, ${scored.location.address}. '
          'Score ${scored.overall.round()}, grade ${scored.grade.letter}',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: AnimatedScale(
          scale: hovered && !selected ? 1.18 : 1,
          alignment: Alignment.bottomCenter,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(
                      color: edge,
                      width: selected ? 2.5 : 1.5,
                    ),
                    boxShadow: hovered || selected
                        ? const [
                            BoxShadow(
                              color: Color(0x40000000),
                              blurRadius: 8,
                              offset: Offset(0, 3),
                            ),
                          ]
                        : null,
                  ),
                  child: FittedBox(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Text(
                        '${scored.overall.round()}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: selected ? 17 : 15,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              CustomPaint(
                size: const Size(12, _tail),
                painter: _TailPainter(color: color, edge: edge),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter({required this.color, required this.edge});

  final Color color;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
    canvas.drawLine(
      Offset.zero,
      Offset(size.width / 2, size.height),
      Paint()
        ..color = edge
        ..strokeWidth = 1.2,
    );
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(size.width / 2, size.height),
      Paint()
        ..color = edge
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_TailPainter old) =>
      old.color != color || old.edge != edge;
}

class _CompetitorPin extends StatelessWidget {
  const _CompetitorPin({required this.competitor});

  final Competitor competitor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message:
          '${competitor.name}\n${competitor.rating} stars '
          '(${competitor.reviewCount} reviews)',
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF5E6268),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 1.5),
        ),
        child: const Icon(Icons.storefront, size: 12, color: Colors.white),
      ),
    );
  }
}

/// A group of nearby sites, drawn as a score plate with a count badge: the
/// plate shows the best score in the group, the badge how many sites it
/// holds. Tapping zooms in.
class _ClusterBubble extends StatelessWidget {
  const _ClusterBubble({required this.count, required this.bestScore});

  final int count;
  final double bestScore;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = BizlocColors.forScore(bestScore);
    Widget plate({required Color fill, Widget? child}) => Container(
      width: 44,
      height: 28,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: Colors.white, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1F000000),
            blurRadius: 3,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: child,
    );
    return Semantics(
      label:
          '$count locations, best score ${bestScore.round()}, '
          'tap to zoom in',
      excludeSemantics: true,
      child: MouseRegion(
        cursor: SystemMouseCursors.zoomIn,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: 6,
              top: 10,
              child: plate(
                fill: color,
                child: Text(
                  '${bestScore.round()}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                constraints: const BoxConstraints(minWidth: 20),
                height: 20,
                padding: const EdgeInsets.symmetric(horizontal: 5),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.inverseSurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: scheme.onInverseSurface,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                    height: 1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Legend for the pin colors.
class ScoreLegend extends StatelessWidget {
  const ScoreLegend({super.key});

  @override
  Widget build(BuildContext context) {
    const bands = [
      ('80+', 85.0),
      ('70s', 75.0),
      ('60s', 65.0),
      ('50s', 55.0),
      ('<50', 30.0),
    ];
    final scheme = Theme.of(context).colorScheme;
    return MapPill(
      // Shrinks rather than clips on the narrowest phones.
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Score',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            for (final (letter, score) in bands) ...[
              const SizedBox(width: 8),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: BizlocColors.forScore(score),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                letter,
                style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Height of the controls that float over the map.
const double kMapPillHeight = 36;

/// The shared look of everything that floats over the map: same height,
/// surface, border, radius and padding, so a row of them lines up.
class MapPill extends StatelessWidget {
  const MapPill({super.key, required this.child, this.selected = false});

  final Widget child;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      height: kMapPillHeight,
      padding: const EdgeInsets.symmetric(horizontal: 12),

      decoration: BoxDecoration(
        color: selected
            ? scheme.secondaryContainer
            : scheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(BizlocRadius.card),
        border: Border.all(
          color: selected ? scheme.primary : scheme.outlineVariant,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      // Shrink-wraps the width; a bare alignment would stretch the pill
      // to fill a bounded parent.
      child: Align(widthFactor: 1, child: child),
    );
  }
}

/// A toggle styled as a [MapPill]. The visible pill is 36 px tall; the tap
/// area around it is 48 px.
class MapPillToggle extends StatelessWidget {
  const MapPillToggle({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onChanged,
    required this.tooltip,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final ValueChanged<bool> onChanged;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        toggled: selected,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!selected),
          child: SizedBox(
            height: 48,
            child: Align(
              widthFactor: 1,
              child: MapPill(
                selected: selected,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(selected ? Icons.check : icon, size: 16, color: color),
                    const SizedBox(width: 6),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: selected
                            ? scheme.onSurface
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
