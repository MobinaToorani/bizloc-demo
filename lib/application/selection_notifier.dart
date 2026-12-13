import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Which location is highlighted, and who highlighted it.
///
/// The map flies to a location selected from the list, and the list
/// scrolls to a location selected on the map; [source] tells each side
/// whether it needs to react.
enum SelectionSource { map, list }

class Selection {
  const Selection(this.id, this.source);

  final String id;
  final SelectionSource source;
}

class SelectionNotifier extends Notifier<Selection?> {
  @override
  Selection? build() => null;

  void select(String id, SelectionSource source) =>
      state = Selection(id, source);

  void clear() => state = null;
}

final selectionProvider = NotifierProvider<SelectionNotifier, Selection?>(
  SelectionNotifier.new,
);
