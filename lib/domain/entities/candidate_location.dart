import 'geo_point.dart';
import 'location_metrics.dart';

/// A specific site (address) that could host the new business.
class CandidateLocation {
  const CandidateLocation({
    required this.id,
    required this.cityId,
    required this.neighborhood,
    required this.address,
    required this.point,
    required this.metrics,
  });

  /// Stable id, unique across all cities.
  final String id;
  final String cityId;
  final String neighborhood;
  final String address;
  final GeoPoint point;
  final LocationMetrics metrics;

  String get title => '$neighborhood: $address';
}
