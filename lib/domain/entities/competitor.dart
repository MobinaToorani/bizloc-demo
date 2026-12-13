import 'geo_point.dart';

/// A nearby business of the same type (mock Google Places style data).
class Competitor {
  const Competitor({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviewCount,
    required this.location,
    required this.distanceMiles,
  });

  final String id;
  final String name;

  /// Star rating from 1.0 to 5.0.
  final double rating;
  final int reviewCount;
  final GeoPoint location;
  final double distanceMiles;
}
