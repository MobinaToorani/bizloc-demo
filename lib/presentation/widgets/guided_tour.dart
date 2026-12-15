import 'dart:math' as math;

import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// One stop on the guided tour.
class TourStep {
  const TourStep({
    required this.title,
    required this.body,
    this.target,
    this.area,
    this.onEnter,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String body;

  /// Key of the widget to spotlight, found anywhere under the tour's root.
  /// Steps with neither [target] nor [area] show the card in the middle.
  final Key? target;

  /// A fixed region to spotlight instead of a widget, given the screen.
  final Rect Function(Size screen)? area;

  /// Runs when the step opens, e.g. to select a site first.
  final VoidCallback? onEnter;

  /// An extra button on the card, e.g. "Open the top pick".
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// A step-by-step tour over a live screen: the screen is dimmed except for
/// the part being explained, and a card beside it says what it does.
///
/// Targets are looked up by their widget keys under [root], so the screen
/// needs no extra wiring beyond keys it already has. The spotlight follows
/// its target while it moves (a list scrolling, the map flying).
class GuidedTour extends StatefulWidget {
  const GuidedTour({
    super.key,
    required this.steps,
    required this.root,
    required this.onClose,
  });

  final List<TourStep> steps;
  final BuildContext root;
  final VoidCallback onClose;

  @override
  State<GuidedTour> createState() => _GuidedTourState();
}

class _GuidedTourState extends State<GuidedTour>
    with SingleTickerProviderStateMixin {
  /// How long the spotlight keeps tracking its target after a step opens:
  /// long enough for a list scroll and the map's flight to finish.
  static const _trackFor = Duration(milliseconds: 1400);

  late final Ticker _ticker = createTicker(_onTick);
  final _focus = FocusNode(debugLabel: 'tour');
  int _index = 0;
  Rect? _hole;
  Element? _element;

  int get _last => widget.steps.length - 1;
  TourStep get _step => widget.steps[math.min(_index, _last)];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The screen underneath already holds focus, so autofocus alone
      // would not move it here.
      _focus.requestFocus();
      _enter(0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The window changed size: re-measure.
    MediaQuery.sizeOf(context);
    if (mounted && _index <= _last) _track();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _enter(int index) {
    if (!mounted) return;
    setState(() {
      _index = index.clamp(0, _last);
      _element = null;
    });
    _step.onEnter?.call();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final target = _resolve();
      if (target != null && Scrollable.maybeOf(target) != null) {
        Scrollable.ensureVisible(
          target,
          alignment: 0.2,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
        );
      }
      _track();
    });
  }

  void _track() {
    if (_ticker.isActive) _ticker.stop();
    _ticker.start();
  }

  void _onTick(Duration elapsed) {
    if (elapsed > _trackFor) _ticker.stop();
    final rect = _measure();
    if (rect != _hole) setState(() => _hole = rect);
  }

  Element? _resolve() {
    final key = _step.target;
    if (key == null) return null;
    final cached = _element;
    if (cached != null && cached.mounted && cached.widget.key == key) {
      return cached;
    }
    Element? found;
    void visit(Element e) {
      if (found != null) return;
      if (e.widget.key == key) {
        found = e;
        return;
      }
      e.visitChildElements(visit);
    }

    final root = widget.root;
    if (root is Element && root.mounted) root.visitChildElements(visit);
    return _element = found;
  }

  Rect? _measure() {
    final layer = context.findRenderObject();
    if (layer is! RenderBox || !layer.hasSize) return null;
    final screen = Offset.zero & layer.size;
    final area = _step.area;
    if (area != null) return area(layer.size).intersect(screen);
    final box = _resolve()?.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    final topLeft = layer.globalToLocal(box.localToGlobal(Offset.zero));
    final rect = (topLeft & box.size).intersect(screen);
    if (rect.width <= 0 || rect.height <= 0) return null;
    return rect.inflate(6);
  }

  void _next() => _index >= _last ? widget.onClose() : _enter(_index + 1);
  void _back() => _enter(_index - 1);

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final size = MediaQuery.sizeOf(context);
    final empty = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: 0,
      height: 0,
    );
    return BlockSemantics(
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): _next,
          const SingleActivator(LogicalKeyboardKey.enter): _next,
          const SingleActivator(LogicalKeyboardKey.arrowLeft): () {
            if (_index > 0) _back();
          },
          const SingleActivator(LogicalKeyboardKey.escape): widget.onClose,
        },
        child: Focus(
          focusNode: _focus,
          autofocus: true,
          child: TweenAnimationBuilder<Rect?>(
            tween: RectTween(end: _hole ?? empty),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            builder: (context, hole, _) {
              final open = hole != null && !hole.isEmpty ? hole : null;
              return Stack(
                children: [
                  // Swallows taps so the screen underneath stays still.
                  Positioned.fill(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {},
                      child: CustomPaint(
                        painter: _ScrimPainter(
                          hole: open,
                          color: Colors.black.withValues(
                            alpha: dark ? 0.62 : 0.48,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: CustomSingleChildLayout(
                      delegate: _CardLayout(open),
                      child: _TourCard(
                        key: const Key('tour-card'),
                        step: _step,
                        index: _index,
                        count: widget.steps.length,
                        onNext: _next,
                        onBack: _index > 0 ? _back : null,
                        onClose: widget.onClose,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _TourCard extends StatelessWidget {
  const _TourCard({
    super.key,
    required this.step,
    required this.index,
    required this.count,
    required this.onNext,
    required this.onBack,
    required this.onClose,
  });

  final TourStep step;
  final int index;
  final int count;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final last = index == count - 1;
    final action = step.actionLabel;
    return Semantics(
      container: true,
      liveRegion: true,
      label: 'Tour, step ${index + 1} of $count',
      child: Material(
        color: scheme.surfaceContainerLowest,
        elevation: 8,
        shadowColor: Colors.black38,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BizlocRadius.sheet),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${index + 1} of $count',
                        style: text.labelMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    IconButton(
                      key: const Key('tour-close'),
                      tooltip: 'End tour',
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: onClose,
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(step.title, style: text.titleMedium),
                      const SizedBox(height: 6),
                      Text(
                        step.body,
                        style: text.bodyMedium?.copyWith(
                          height: 1.45,
                          color: scheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _Progress(index: index, count: count),
                      const SizedBox(height: 12),
                      OverflowBar(
                        alignment: MainAxisAlignment.end,
                        overflowAlignment: OverflowBarAlignment.end,
                        spacing: 8,
                        overflowSpacing: 8,
                        children: [
                          if (onBack != null)
                            TextButton(
                              key: const Key('tour-back'),
                              onPressed: onBack,
                              child: const Text('Back'),
                            ),
                          // On a step with its own action, that action is
                          // the main button and Done steps back.
                          if (action != null) ...[
                            TextButton(
                              key: const Key('tour-next'),
                              onPressed: onNext,
                              child: Text(last ? 'Done' : 'Next'),
                            ),
                            FilledButton(
                              key: const Key('tour-action'),
                              onPressed: step.onAction,
                              child: Text(action),
                            ),
                          ] else
                            FilledButton(
                              key: const Key('tour-next'),
                              onPressed: onNext,
                              child: Text(last ? 'Done' : 'Next'),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A thin bar of segments, one per step, filled up to the current one.
class _Progress extends StatelessWidget {
  const _Progress({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 3,
                color: i <= index ? scheme.primary : scheme.outlineVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ScrimPainter extends CustomPainter {
  const _ScrimPainter({required this.hole, required this.color});

  final Rect? hole;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final screen = Path()..addRect(Offset.zero & size);
    final h = hole;
    if (h == null) {
      canvas.drawPath(screen, Paint()..color = color);
      return;
    }
    final cut = RRect.fromRectAndRadius(h, const Radius.circular(10));
    canvas.drawPath(
      Path.combine(PathOperation.difference, screen, Path()..addRRect(cut)),
      Paint()..color = color,
    );
    canvas.drawRRect(
      cut,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(_ScrimPainter old) =>
      old.hole != hole || old.color != color;
}

/// Puts the card beside the spotlight: right, left, below or above,
/// whichever fits first; over the bottom of the screen if none does.
class _CardLayout extends SingleChildLayoutDelegate {
  const _CardLayout(this.hole);

  final Rect? hole;

  static const _gap = 16.0;
  static const _margin = 16.0;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    // A fixed width, so only the card's height changes between steps.
    final width = math.min(380.0, constraints.maxWidth - 2 * _margin);
    return BoxConstraints(
      minWidth: width,
      maxWidth: width,
      maxHeight: constraints.maxHeight - 2 * _margin,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size child) {
    Offset at(double x, double y) => Offset(
      x.clamp(_margin, math.max(_margin, size.width - child.width - _margin)),
      y.clamp(_margin, math.max(_margin, size.height - child.height - _margin)),
    );
    final h = hole;
    if (h == null) {
      return at(
        (size.width - child.width) / 2,
        (size.height - child.height) / 2,
      );
    }
    final midY = h.center.dy - child.height / 2;
    final midX = h.center.dx - child.width / 2;
    if (size.width - h.right - _gap >= child.width + _margin) {
      return at(h.right + _gap, midY);
    }
    if (h.left - _gap >= child.width + _margin) {
      return at(h.left - _gap - child.width, midY);
    }
    if (size.height - h.bottom - _gap >= child.height + _margin) {
      return at(midX, h.bottom + _gap);
    }
    if (h.top - _gap >= child.height + _margin) {
      return at(midX, h.top - _gap - child.height);
    }
    return at(midX, size.height - child.height - _margin);
  }

  @override
  bool shouldRelayout(_CardLayout old) => old.hole != hole;
}
