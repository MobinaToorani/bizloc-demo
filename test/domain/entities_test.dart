import 'package:bizloc_demo/domain/entities/entities.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  test('AgeMix.normalized sums to 1 and handles zero input', () {
    final m = AgeMix.normalized(2, 1, 1);
    expect(m.young + m.middle + m.senior, closeTo(1, 1e-12));
    expect(m.young, 0.5);
    final even = AgeMix.normalized(0, 0, 0);
    expect(even.young, closeTo(1 / 3, 1e-12));
  });

  test('total variation distance', () {
    const a = AgeMix(young: 1, middle: 0, senior: 0);
    const b = AgeMix(young: 0, middle: 0, senior: 1);
    expect(a.totalVariationDistance(b), 1);
    expect(a.totalVariationDistance(a), 0);
  });

  test('GeoPoint distance is about right (Montrose to Downtown Houston)', () {
    const montrose = GeoPoint(29.7440, -95.3900);
    const downtown = GeoPoint(29.7580, -95.3650);
    expect(montrose.distanceMilesTo(downtown), closeTo(1.8, 0.3));
    expect(montrose.distanceMilesTo(montrose), 0);
    expect(montrose, const GeoPoint(29.7440, -95.3900));
  });

  test('metrics derive competitor stats and monthly rent', () {
    final m = testMetrics(
      competitors: [
        testCompetitor(1, rating: 4.0),
        testCompetitor(2, rating: 4.6),
      ],
      availableSqFt: 1200,
      rentPerSqFtYear: 30,
    );
    expect(m.competitorCount, 2);
    expect(m.averageCompetitorRating, closeTo(4.3, 1e-9));
    expect(m.monthlyRent, 3000);
    expect(testMetrics(competitorCount: 0).averageCompetitorRating, isNull);
  });

  test('SearchCriteria round-trips through URL query parameters', () {
    const c = SearchCriteria(
      cityId: 'houston',
      businessTypeId: 'coffee_shop',
      requiredSqFt: 1800,
      monthlyBudget: 7500,
    );
    expect(SearchCriteria.fromQuery(c.toQuery()), c);
    expect(SearchCriteria.fromQuery(const {'city': 'houston'}), isNull);
    expect(c.hashCode, SearchCriteria.fromQuery(c.toQuery()).hashCode);
  });

  test('driver labels show sign and rounded points', () {
    const up = SurvivalDriver(
      factorId: 'a',
      summary: 'Low competition',
      points: 6.4,
    );
    const down = SurvivalDriver(
      factorId: 'b',
      summary: 'High rent',
      points: -3.6,
    );
    expect(up.label, 'Low competition +6 pts');
    expect(down.label, 'High rent −4 pts');
  });

  test('city display name', () {
    const city = City(
      id: 'houston',
      name: 'Houston',
      state: 'TX',
      center: GeoPoint(29.76, -95.37),
    );
    expect(city.displayName, 'Houston, TX');
  });
}
