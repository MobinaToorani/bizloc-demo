import '../../domain/entities/entities.dart';
import '../../domain/repositories/location_repository.dart';

/// Where real data sources plug in. Swap it in for the mock with one
/// provider override; nothing in the UI or scoring engine changes.
///
/// Planned sources:
/// * Demographics, income, density: U.S. Census Bureau ACS 5-year API
///   (tract or block-group level, aggregated to a 1 mile buffer).
/// * Competitors and ratings: Google Places API (Nearby Search by type,
///   `rating`, `user_ratings_total`).
/// * Crime: city open-data portals or the FBI Crime Data API.
/// * Zoning: municipal zoning GIS layers (Houston: deed restrictions).
/// * Space and rent: commercial listing feeds.
///
/// API keys belong on a backend, not in the app; this class would call
/// that backend.
class ApiLocationRepository implements LocationRepository {
  const ApiLocationRepository({required this.baseUrl});

  final Uri baseUrl;

  @override
  Future<List<City>> fetchCities() =>
      throw UnimplementedError('GET $baseUrl/cities');

  @override
  Future<List<BusinessProfile>> fetchBusinessTypes() =>
      throw UnimplementedError('GET $baseUrl/business-types');

  @override
  Future<List<CandidateLocation>> fetchCandidates({
    required String cityId,
    required String businessTypeId,
  }) =>
      throw UnimplementedError(
        'GET $baseUrl/cities/$cityId/candidates?type=$businessTypeId',
      );
}
