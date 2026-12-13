import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';
import 'location_card.dart';

/// Ranked location cards that slide to their new positions when the order
/// changes (for example while the user drags a priority slider).
///
/// Cards have a fixed height, so each card is an [AnimatedPositioned] at
/// `rank * kLocationCardExtent`. Keys are location ids, so a card keeps its
/// state and animates from its old slot.
class AnimatedRankedList extends StatelessWidget {
  const AnimatedRankedList({
    super.key,
    required this.items,
    required this.itemKeys,
    required this.itemBuilder,
  });

  final List<ScoredLocation> items;

  /// Keys used to scroll a card into view.
  final GlobalKey Function(String id) itemKeys;
  final Widget Function(BuildContext context, ScoredLocation item, int rank)
  itemBuilder;

  @override
  Widget build(BuildContext context) {
    final height = items.isEmpty
        ? 0.0
        : items.length * kLocationCardExtent - kLocationCardGap;
    return SizedBox(
      height: height,
      child: Stack(
        children: [
          for (var i = 0; i < items.length; i++)
            AnimatedPositioned(
              key: ValueKey(items[i].id),
              duration: const Duration(milliseconds: 450),
              curve: Curves.easeInOutCubic,
              top: i * kLocationCardExtent,
              left: 0,
              right: 0,
              height: kLocationCardHeight,
              child: KeyedSubtree(
                key: itemKeys(items[i].id),
                child: itemBuilder(context, items[i], i + 1),
              ),
            ),
        ],
      ),
    );
  }
}
