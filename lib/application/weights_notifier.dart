import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The user's factor priorities, layered over the business type defaults.
///
/// State maps factor id to a raw weight (0-3). An empty map means "use the
/// business type's defaults". Changing weights re-ranks in memory; it never
/// re-fetches data.
class WeightsNotifier extends Notifier<Map<String, double>> {
  static const minWeight = 0.0;
  static const maxWeight = 3.0;

  @override
  Map<String, double> build() => const {};

  void setWeight(String factorId, double weight) {
    state = {
      ...state,
      factorId: weight.clamp(minWeight, maxWeight).toDouble(),
    };
  }

  void reset() {
    if (state.isNotEmpty) state = const {};
  }
}

final weightsProvider =
    NotifierProvider<WeightsNotifier, Map<String, double>>(
  WeightsNotifier.new,
);
