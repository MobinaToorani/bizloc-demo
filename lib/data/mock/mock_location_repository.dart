import '../../domain/entities/entities.dart';
import '../../domain/repositories/location_repository.dart';
import 'catalogs/business_types.dart';
import 'catalogs/cities.dart';
import 'mock_data_generator.dart';
import 'seeded_random.dart';

/// Sample-data implementation of [LocationRepository].
///
/// Results are deterministic: the same search returns the same sites on
/// every platform. Candidate searches wait 600-900 ms to mimic a network
/// call, so loading states are visible.
class MockLocationRepository implements LocationRepository {
  const MockLocationRepository({
    this.simulateLatency = true,
    this.generator = const MockDataGenerator(),
  });

  final bool simulateLatency;
  final MockDataGenerator generator;

  @override
  Future<List<City>> fetchCities() async => CityCatalog.cities;

  @override
  Future<List<BusinessProfile>> fetchBusinessTypes() async =>
      BusinessTypeCatalog.all;

  @override
  Future<List<CandidateLocation>> fetchCandidates({
    required String cityId,
    required String businessTypeId,
  }) async {
    if (simulateLatency) {
      final jitter = StableHash.fnv1a32('$cityId|$businessTypeId') % 301;
      await Future<void>.delayed(Duration(milliseconds: 600 + jitter));
    }
    final city = CityCatalog.byId(cityId);
    final profile = BusinessTypeCatalog.byId(businessTypeId);
    if (city == null) {
      throw ArgumentError.value(cityId, 'cityId', 'Unknown city');
    }
    if (profile == null) {
      throw ArgumentError.value(
        businessTypeId,
        'businessTypeId',
        'Unknown business type',
      );
    }
    return generator.candidates(city, profile);
  }
}
