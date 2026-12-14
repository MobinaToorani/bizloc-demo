import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import 'location_card.dart';

/// Ranked location cards that slide to their new positions when the order
/// changes (for example while the user drags a priority slider).
///
/// Cards have a fixed height, so each card is an [AnimatedPositioned] at
/// `rank * kLocationCardExtent`. Only the cards within a screen of the
/// visible area are built, so a long list scrolls and re-sorts as cheaply
/// as a short one.
class AnimatedRankedList extends StatefulWidget {
  const AnimatedRankedList({
    super.key,
    required this.items,
    required this.itemBuilder,
  });

  final List<ScoredLocation> items;
  final Widget Function(BuildContext context, ScoredLocation item, int rank)
  itemBuilder;

  @override
  State<AnimatedRankedList> createState() => AnimatedRankedListState();
}

class AnimatedRankedListState extends State<AnimatedRankedList> {
  /// Extra distance above and below the viewport that is kept built.
  static const _buffer = 3 * kLocationCardExtent;

  ScrollPosition? _position;
  int _first = 0;
  int _last = 7;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _position?.removeListener(_updateRange);
      _position = position?..addListener(_updateRange);
    }
    _scheduleUpdate();
  }

  @override
  void didUpdateWidget(AnimatedRankedList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleUpdate();
  }

  @override
  void dispose() {
    _position?.removeListener(_updateRange);
    super.dispose();
  }

  void _scheduleUpdate() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _updateRange());

  void _updateRange() {
    if (!mounted || widget.items.isEmpty) return;
    final box = context.findRenderObject() as RenderBox?;
    final viewport = Scrollable.maybeOf(context)?.context.findRenderObject();
    if (box == null ||
        !box.attached ||
        !box.hasSize ||
        viewport is! RenderBox ||
        !viewport.hasSize) {
      return;
    }
    final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
    final start = -top - _buffer;
    final end = -top + viewport.size.height + _buffer;
    final last = widget.items.length - 1;
    final first = (start / kLocationCardExtent).floor().clamp(0, last);
    final lastVisible = (end / kLocationCardExtent).ceil().clamp(0, last);
    if (first != _first || lastVisible != _last) {
      setState(() {
        _first = first;
        _last = lastVisible;
      });
    }
  }

  /// Scrolls so the card for [id] is near the top of the viewport, even if
  /// it is not built yet.
  void reveal(String id) {
    final index = widget.items.indexWhere((s) => s.id == id);
    final box = context.findRenderObject() as RenderBox?;
    final position = _position;
    if (index < 0 || box == null || !box.attached || position == null) return;
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final rect = Rect.fromLTWH(
      0,
      index * kLocationCardExtent,
      box.size.width,
      kLocationCardHeight,
    );
    final target = viewport
        .getOffsetToReveal(box, 0.1, rect: rect)
        .offset
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    position.animateTo(
      target,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.items;
    final height = items.isEmpty
        ? 0.0
        : items.length * kLocationCardExtent - kLocationCardGap;
    final last = items.isEmpty ? -1 : _last.clamp(0, items.length - 1);
    final first = items.isEmpty ? 0 : _first.clamp(0, last);
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          for (var i = first; i <= last; i++)
            AnimatedPositioned(
              key: ValueKey(items[i].id),
              duration: const Duration(milliseconds: 380),
              curve: Curves.easeOutCubic,
              top: i * kLocationCardExtent,
              left: 0,
              right: 0,
              height: kLocationCardHeight,
              child: RepaintBoundary(
                child: widget.itemBuilder(context, items[i], i + 1),
              ),
            ),
        ],
      ),
    );
  }
}
