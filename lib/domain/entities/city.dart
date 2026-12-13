import 'geo_point.dart';

/// A city the user can search in.
class City {
  const City({
    required this.id,
    required this.name,
    required this.state,
    required this.center,
  });

  final String id;
  final String name;

  /// Two-letter state code, e.g. `TX`.
  final String state;
  final GeoPoint center;

  String get displayName => '$name, $state';

  @override
  bool operator ==(Object other) => other is City && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
