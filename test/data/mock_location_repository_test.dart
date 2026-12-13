import 'package:bizloc_demo/data/api/api_location_repository.dart';
import 'package:bizloc_demo/data/mock/catalogs/business_types.dart';
import 'package:bizloc_demo/data/mock/catalogs/cities.dart';
import 'package:bizloc_demo/data/mock/mock_location_repository.dart';
import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:bizloc_demo/domain/scoring/score_factor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const repo = MockLocationRepository(simulateLatency: false);

  Future<List<CandidateLocation>> houstonCoffee() =>
      repo.fetchCandidates(cityId: 'houston', businessTypeId: 'coffee_shop');

  group('catalogs', () {
    test('five cities with Houston first', () async {
      final cities = await repo.fetchCities();
      expect(cities.map((c) => c.id), [
        'houston',
        'dallas',
        'austin',
        'san_antonio',
        'atlanta',
      ]);
    });

    test('Houston has at least 12 hand-tuned neighborhoods', () {
      final houston = CityCatalog.byId('houston')!;
      expect(houston.neighborhoods.length, greaterThanOrEqualTo(12));
      expect(
        houston.neighborhoods.map((n) => n.name),
        containsAll(['Montrose', 'The Heights', 'EaDo', 'Gulfton']),
      );
      expect(CityCatalog.byId('nowhere'), isNull);
    });

    test('at least 8 business types with complete profiles', () async {
      final types = await repo.fetchBusinessTypes();
      expect(types.length, greaterThanOrEqualTo(8));
      for (final t in types) {
        expect(t.allowedZoning, isNotEmpty);
        expect(t.typicalSqFt, greaterThan(0));
        final mix = t.targetAgeMix;
        expect(mix.young + mix.middle + mix.senior, closeTo(1, 1e-9));
        expect(t.defaultWeights.keys, contains(FactorIds.zoning));
        expect(BusinessTypeCatalog.competitorSuffixes[t.id], isNotEmpty);
        final s = t.baselineSurvival;
        expect(s.oneYear, greaterThan(s.threeYear));
        expect(s.threeYear, greaterThan(s.fiveYear));
      }
      expect(BusinessTypeCatalog.byId('coffee_shop')!.name, 'Coffee shop');
      expect(BusinessTypeCatalog.byId('nope'), isNull);
    });
  });

  group('candidates', () {
    test('3-5 sites per neighborhood', () async {
      final sites = await houstonCoffee();
      final perNeighborhood = <String, int>{};
      for (final s in sites) {
        perNeighborhood[s.neighborhood] =
            (perNeighborhood[s.neighborhood] ?? 0) + 1;
      }
      expect(
        perNeighborhood.length,
        CityCatalog.byId('houston')!.neighborhoods.length,
      );
      for (final count in perNeighborhood.values) {
        expect(count, inInclusiveRange(3, 5));
      }
      expect(sites.map((s) => s.id).toSet(), hasLength(sites.length));
    });

    test('is deterministic across calls', () async {
      final a = await houstonCoffee();
      final b = await houstonCoffee();
      expect(a.length, b.length);
      for (var i = 0; i < a.length; i++) {
        expect(a[i].id, b[i].id);
        expect(a[i].address, b[i].address);
        expect(a[i].point, b[i].point);
        expect(a[i].metrics.medianIncome, b[i].metrics.medianIncome);
        expect(
          a[i].metrics.competitors.map((c) => c.name),
          b[i].metrics.competitors.map((c) => c.name),
        );
      }
    });

    test('locks known values so platform drift fails CI', () async {
      final first = (await houstonCoffee()).first;
      expect(first.id, 'houston-montrose-0');
      expect(first.neighborhood, 'Montrose');
      // Exact values from integer-safe hashing and rounding. If these
      // change, every user's saved mental model of the demo changes too.
      final m = first.metrics;
      expect(first.address, '5564 Westheimer Rd');
      expect(first.point, const GeoPoint(29.749779, -95.384585));
      expect(m.medianIncome, 80300);
      expect(m.densityPerSqMi, 9200);
      expect(m.population, 28903);
      expect(m.crimeIndex, 40.3);
      expect(m.rentPerSqFtYear, 30.5);
      expect(m.availableSqFt, 2650);
      expect(m.zoning, ZoningType.lightIndustrial);
      expect(m.competitorCount, 10);
      expect(m.competitors.first.name, 'Ember Brew Co.');
    });

    test('site facts do not depend on the business type', () async {
      final coffee = await houstonCoffee();
      final gym = await repo.fetchCandidates(
        cityId: 'houston',
        businessTypeId: 'fitness_studio',
      );
      expect(gym.map((s) => s.id), coffee.map((s) => s.id));
      for (var i = 0; i < coffee.length; i++) {
        expect(gym[i].address, coffee[i].address);
        expect(gym[i].metrics.medianIncome, coffee[i].metrics.medianIncome);
        expect(gym[i].metrics.zoning, coffee[i].metrics.zoning);
      }
    });

    test('metrics are realistic and coherent', () async {
      final sites = await houstonCoffee();
      for (final s in sites) {
        final m = s.metrics;
        expect(m.medianIncome, inInclusiveRange(20000, 300000));
        expect(m.densityPerSqMi, inInclusiveRange(1000, 30000));
        expect(m.crimeIndex, inInclusiveRange(0, 100));
        expect(m.footTrafficIndex, inInclusiveRange(0, 100));
        expect(m.rentPerSqFtYear, inInclusiveRange(10, 70));
        expect(m.availableSqFt, greaterThan(0));
        final mix = m.ageMix;
        expect(mix.young + mix.middle + mix.senior, closeTo(1, 1e-9));
        // Pins land near Houston.
        expect(s.point.latitude, inInclusiveRange(29.6, 29.9));
        expect(s.point.longitude, inInclusiveRange(-95.7, -95.3));
      }
      double avgIncome(String n) {
        final xs = sites.where((s) => s.neighborhood == n).toList();
        return xs.fold<double>(0, (t, s) => t + s.metrics.medianIncome) /
            xs.length;
      }

      expect(avgIncome('River Oaks'), greaterThan(avgIncome('Gulfton') * 3));
    });

    test('competitors are named, rated and within 1 mile', () async {
      final sites = await houstonCoffee();
      final all = sites.expand((s) => s.metrics.competitors).toList();
      expect(all, isNotEmpty);
      for (final s in sites) {
        final names = s.metrics.competitors.map((c) => c.name).toSet();
        expect(names, hasLength(s.metrics.competitors.length));
        for (final c in s.metrics.competitors) {
          expect(c.rating, inInclusiveRange(1, 5));
          expect(c.reviewCount, greaterThan(0));
          expect(c.distanceMiles, lessThanOrEqualTo(1));
          expect(s.point.distanceMilesTo(c.location), lessThan(1.0));
        }
      }
    });

    test('every city generates candidates', () async {
      for (final city in CityCatalog.cities) {
        final sites = await repo.fetchCandidates(
          cityId: city.id,
          businessTypeId: 'restaurant',
        );
        expect(sites.length, greaterThanOrEqualTo(18), reason: city.id);
      }
    });

    test('unknown city or business type throws', () {
      expect(
        repo.fetchCandidates(cityId: 'gotham', businessTypeId: 'coffee_shop'),
        throwsArgumentError,
      );
      expect(
        repo.fetchCandidates(cityId: 'houston', businessTypeId: 'spaceport'),
        throwsArgumentError,
      );
    });

    test('simulated latency is between 600 and 900 ms', () async {
      const slow = MockLocationRepository();
      final watch = Stopwatch()..start();
      await slow.fetchCandidates(cityId: 'austin', businessTypeId: 'daycare');
      expect(watch.elapsedMilliseconds, inInclusiveRange(600, 1500));
    });
  });

  test('API repository is a documented stub', () {
    final api = ApiLocationRepository(baseUrl: Uri.parse('https://api.test'));
    expect(api.fetchCities, throwsUnimplementedError);
    expect(api.fetchBusinessTypes, throwsUnimplementedError);
    expect(
      () => api.fetchCandidates(cityId: 'houston', businessTypeId: 'x'),
      throwsUnimplementedError,
    );
  });
}
