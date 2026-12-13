import 'dart:math' as math;

import '../../domain/entities/entities.dart';
import 'catalogs/business_types.dart';
import 'catalogs/cities.dart';
import 'seeded_random.dart';

/// Turns the city catalog into specific candidate sites with competitors.
///
/// Seeding:
/// * Site facts (address, space, rent, zoning, local stats) are seeded by
///   `city|neighborhood|site`, so a site looks the same whatever business
///   type you search for.
/// * Competitors are seeded by `city|neighborhood|site|businessType`.
///
/// Every value is derived from the neighborhood profile plus bounded noise,
/// so the data stays coherent: affluent areas have higher income, higher
/// rent, lower crime and better-rated competitors.
class MockDataGenerator {
  const MockDataGenerator();

  static const minSitesPerNeighborhood = 3;
  static const maxSitesPerNeighborhood = 5;
  static const maxCompetitors = 18;

  /// Default zoning mix before neighborhood bias.
  static const _baseZoning = <ZoningType, double>{
    ZoningType.generalCommercial: 0.40,
    ZoningType.mixedUse: 0.25,
    ZoningType.neighborhoodCommercial: 0.17,
    ZoningType.office: 0.10,
    ZoningType.lightIndustrial: 0.08,
  };

  /// Local flavor for competitor names.
  static const _cityPrefixes = <String, List<String>>{
    'houston': ['Bayou', 'Space City', 'Third Coast', 'Heights & Main'],
    'dallas': ['Trinity', 'Big D', 'Lone Star', 'White Rock'],
    'austin': ['Lady Bird', 'Barton', 'Hill Country', 'Congress'],
    'san_antonio': ['Riverwalk', 'Alamo City', 'Mission', 'Pearl Street'],
    'atlanta': ['Peachtree', 'Piedmont', 'Chattahoochee', 'Ponce'],
  };

  List<CandidateLocation> candidates(CitySeed city, BusinessProfile profile) {
    final cityId = city.city.id;
    final result = <CandidateLocation>[];
    for (final n in city.neighborhoods) {
      final count =
          minSitesPerNeighborhood +
          SeededRandom.fromKey('$cityId|${n.name}|sites')
              .nextInt(maxSitesPerNeighborhood - minSitesPerNeighborhood + 1);
      for (var site = 0; site < count; site++) {
        result.add(_site(cityId, n, site, profile));
      }
    }
    return result;
  }

  CandidateLocation _site(
    String cityId,
    NeighborhoodSeed n,
    int site,
    BusinessProfile profile,
  ) {
    final key = '$cityId|${n.name}|$site';
    final r = SeededRandom.fromKey(key);

    final point = GeoPoint(
      _round(n.center.latitude + r.jitter(0.007), 6),
      _round(n.center.longitude + r.jitter(0.008), 6),
    );
    final street = r.pick(n.streets);
    final number = 100 + r.nextInt(5800);

    final income = _roundTo(n.medianIncome * (1 + r.jitter(0.08)), 100);
    final density = _roundTo(n.density * (1 + r.jitter(0.12)), 10);
    // Population within a 1 mile radius: density * pi square miles.
    final population = (density * math.pi).round();
    final crime = _round((n.crimeIndex + r.jitter(6)).clamp(2, 98), 1);
    final traffic = _round((n.footTraffic + r.jitter(10)).clamp(5, 98), 0);

    final age = n.ageMix;
    final ageMix = AgeMix.normalized(
      age.young * (1 + r.jitter(0.08)),
      age.middle * (1 + r.jitter(0.08)),
      age.senior * (1 + r.jitter(0.08)),
    );
    final hh = n.households;
    final households = HouseholdMix(
      familiesWithKids: _share(hh.familiesWithKids + r.jitter(0.03)),
      students: _share(hh.students + r.jitter(0.02)),
      retirees: _share(hh.retirees + r.jitter(0.03)),
    );

    // Unit size is drawn per site, relative to the typical size for the
    // business, so most results are plausible matches.
    final sizeFactor = r.range(0.75, 1.6);
    final available = _roundTo(profile.typicalSqFt * sizeFactor, 50).toInt();
    final rent = _roundTo(n.rentPerSqFtYear * (1 + r.jitter(0.15)), 0.5);

    final zoning = r.weighted({
      for (final e in _baseZoning.entries)
        e.key: e.value * (n.zoningBias[e.key] ?? 1),
    });

    final id = '$cityId-${_slug(n.name)}-$site';
    final competitors = _competitors(
      SeededRandom.fromKey('$key|${profile.id}'),
      cityId: cityId,
      siteId: id,
      site: point,
      profile: profile,
      population: population,
      income: income,
      traffic: traffic,
    );

    return CandidateLocation(
      id: id,
      cityId: cityId,
      neighborhood: n.name,
      address: '$number $street',
      point: point,
      metrics: LocationMetrics(
        population: population,
        densityPerSqMi: density,
        medianIncome: income,
        ageMix: ageMix,
        householdMix: households,
        crimeIndex: crime,
        footTrafficIndex: traffic,
        competitors: competitors,
        availableSqFt: available,
        rentPerSqFtYear: rent,
        zoning: zoning,
      ),
    );
  }

  List<Competitor> _competitors(
    SeededRandom r, {
    required String cityId,
    required String siteId,
    required GeoPoint site,
    required BusinessProfile profile,
    required int population,
    required double income,
    required double traffic,
  }) {
    final busy = traffic / 100;
    final per10k = profile.competitionTolerance * r.range(0.15, 0.6 + busy);
    final count = (per10k * population / 10000).round().clamp(
      0,
      maxCompetitors,
    );

    final prefixes = [
      ...?_cityPrefixes[cityId],
      ...BusinessTypeCatalog.genericPrefixes,
    ];
    final suffixes =
        BusinessTypeCatalog.competitorSuffixes[profile.id] ?? const ['Co.'];
    final affluence = ((income - 30000) / 150000).clamp(0.0, 1.0);
    final usedNames = <String>{};
    final latRad = site.latitude * math.pi / 180;

    final result = <Competitor>[];
    for (var i = 0; i < count; i++) {
      var name = '${r.pick(prefixes)} ${r.pick(suffixes)}';
      for (
        var attempt = 0;
        usedNames.contains(name) && attempt < 8;
        attempt++
      ) {
        name = '${r.pick(prefixes)} ${r.pick(suffixes)}';
      }
      if (usedNames.contains(name)) name = '$name #${i + 1}';
      usedNames.add(name);

      final rating = _round(
        (3.55 + 0.9 * affluence + r.jitter(0.55)).clamp(2.6, 4.9),
        1,
      );
      final reviews = 12 + r.nextInt(40 + (traffic * 8).round());
      final miles = r.range(0.12, 0.95);
      final bearing = r.range(0, 2 * math.pi);
      final point = GeoPoint(
        _round(site.latitude + miles * math.cos(bearing) / 69.0, 6),
        _round(
          site.longitude +
              miles * math.sin(bearing) / (69.0 * math.cos(latRad)),
          6,
        ),
      );
      result.add(
        Competitor(
          id: '$siteId-c$i',
          name: name,
          rating: rating,
          reviewCount: reviews,
          location: point,
          distanceMiles: _round(miles, 2),
        ),
      );
    }
    result.sort((a, b) => a.distanceMiles.compareTo(b.distanceMiles));
    return result;
  }

  static double _round(num value, int decimals) {
    final f = math.pow(10, decimals);
    return (value * f).round() / f;
  }

  static double _roundTo(double value, double step) =>
      (value / step).round() * step;

  static double _share(double v) => _round(v.clamp(0.01, 0.8), 3);

  static String _slug(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-|-$'), '');
}
