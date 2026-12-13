import '../entities/entities.dart';

/// Source of cities, business types and candidate sites.
///
/// The mock implementation generates deterministic sample data; a real
/// implementation would call Census, Places, zoning and listings APIs.
abstract interface class LocationRepository {
  Future<List<City>> fetchCities();

  Future<List<BusinessProfile>> fetchBusinessTypes();

  /// Candidate sites in [cityId], with competitors of [businessTypeId].
  Future<List<CandidateLocation>> fetchCandidates({
    required String cityId,
    required String businessTypeId,
  });
}
