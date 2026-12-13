import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Location ids picked for side-by-side comparison, in the order chosen.
class CompareNotifier extends Notifier<List<String>> {
  static const maxItems = 3;
  static const minItems = 2;

  @override
  List<String> build() => const [];

  bool contains(String id) => state.contains(id);
  bool get isFull => state.length >= maxItems;
  bool get canCompare => state.length >= minItems;

  /// Adds or removes [id]. Returns `false` if it could not be added because
  /// [maxItems] are already selected.
  bool toggle(String id) {
    if (state.contains(id)) {
      state = [...state.where((e) => e != id)];
      return true;
    }
    if (isFull) return false;
    state = [...state, id];
    return true;
  }

  void setAll(List<String> ids) =>
      state = ids.take(maxItems).toList(growable: false);

  void clear() => state = const [];
}

final compareProvider = NotifierProvider<CompareNotifier, List<String>>(
  CompareNotifier.new,
);
