import '../../../domain/entities/entities.dart';

/// A neighborhood's area profile, before per-site variation.
///
/// All figures are sample data: ballpark values in the spirit of American
/// Community Survey estimates, not real statistics.
class NeighborhoodSeed {
  const NeighborhoodSeed({
    required this.name,
    required this.center,
    required this.medianIncome,
    required this.density,
    required this.crimeIndex,
    required this.rentPerSqFtYear,
    required this.footTraffic,
    required this.ageMix,
    required this.households,
    required this.streets,
    this.zoningBias = const {},
  });

  /// Derives a profile from two hidden traits, so the numbers stay coherent:
  /// affluence drives income, rent and (inversely) crime; urbanity drives
  /// density, foot traffic and a younger age mix.
  factory NeighborhoodSeed.fromTraits({
    required String name,
    required GeoPoint center,
    required double affluence,
    required double urbanity,
    required List<String> streets,
    double students = 0,
    double incomeScale = 1,
    double rentScale = 1,
    Map<ZoningType, double> zoningBias = const {},
  }) {
    return NeighborhoodSeed(
      name: name,
      center: center,
      medianIncome: (38000 + 125000 * affluence) * incomeScale,
      density: 2500 + 12500 * urbanity,
      crimeIndex: (68 - 52 * affluence + 12 * urbanity).clamp(5, 95),
      rentPerSqFtYear: (15 + 24 * affluence + 12 * urbanity) * rentScale,
      footTraffic: 28 + 58 * urbanity,
      ageMix: AgeMix.normalized(
        0.30 + 0.30 * urbanity - 0.08 * affluence + 0.5 * students,
        0.36 + 0.04 * affluence,
        0.16 + 0.20 * affluence - 0.10 * urbanity,
      ),
      households: HouseholdMix(
        familiesWithKids: 0.42 - 0.26 * urbanity + 0.04 * affluence,
        students: 0.04 + 0.08 * urbanity + students,
        retirees: 0.08 + 0.16 * affluence - 0.04 * urbanity,
      ),
      streets: streets,
      zoningBias: zoningBias,
    );
  }

  final String name;
  final GeoPoint center;
  final double medianIncome;

  /// Residents per square mile.
  final double density;
  final double crimeIndex;
  final double rentPerSqFtYear;
  final double footTraffic;
  final AgeMix ageMix;
  final HouseholdMix households;

  /// Real street names in the neighborhood (house numbers are made up).
  final List<String> streets;

  /// Multiplies the default zoning mix, e.g. more light industrial in EaDo.
  final Map<ZoningType, double> zoningBias;
}

/// A city and its neighborhoods.
class CitySeed {
  const CitySeed({required this.city, required this.neighborhoods});

  final City city;
  final List<NeighborhoodSeed> neighborhoods;
}

/// Sample cities. Houston comes first and is hand-tuned neighborhood by
/// neighborhood; the other cities are derived from affluence/urbanity
/// traits. Coordinates are real approximate neighborhood centers.
abstract final class CityCatalog {
  static const houston = City(
    id: 'houston',
    name: 'Houston',
    state: 'TX',
    center: GeoPoint(29.7604, -95.3698),
  );
  static const dallas = City(
    id: 'dallas',
    name: 'Dallas',
    state: 'TX',
    center: GeoPoint(32.7767, -96.7970),
  );
  static const austin = City(
    id: 'austin',
    name: 'Austin',
    state: 'TX',
    center: GeoPoint(30.2672, -97.7431),
  );
  static const sanAntonio = City(
    id: 'san_antonio',
    name: 'San Antonio',
    state: 'TX',
    center: GeoPoint(29.4241, -98.4936),
  );
  static const atlanta = City(
    id: 'atlanta',
    name: 'Atlanta',
    state: 'GA',
    center: GeoPoint(33.7490, -84.3880),
  );

  static List<City> get cities => [for (final s in all) s.city];

  static CitySeed? byId(String id) {
    for (final s in all) {
      if (s.city.id == id) return s;
    }
    return null;
  }

  static final List<CitySeed> all = [
    const CitySeed(city: houston, neighborhoods: _houston),
    CitySeed(city: dallas, neighborhoods: _dallas),
    CitySeed(city: austin, neighborhoods: _austin),
    CitySeed(city: sanAntonio, neighborhoods: _sanAntonio),
    CitySeed(city: atlanta, neighborhoods: _atlanta),
  ];

  // Houston: hand-tuned. Houston has no zoning code, so the zoning values
  // here model deed restrictions and land-use patterns.
  static const _houston = <NeighborhoodSeed>[
    NeighborhoodSeed(
      name: 'Montrose',
      center: GeoPoint(29.7440, -95.3900),
      medianIncome: 78000,
      density: 9500,
      crimeIndex: 45,
      rentPerSqFtYear: 34,
      footTraffic: 76,
      ageMix: AgeMix(young: 0.52, middle: 0.30, senior: 0.18),
      households: HouseholdMix(
        familiesWithKids: 0.14,
        students: 0.12,
        retirees: 0.12,
      ),
      streets: ['Westheimer Rd', 'Montrose Blvd', 'Fairview St', 'Lovett Blvd'],
      zoningBias: {ZoningType.mixedUse: 1.6},
    ),
    NeighborhoodSeed(
      name: 'The Heights',
      center: GeoPoint(29.7980, -95.3980),
      medianIncome: 105000,
      density: 7000,
      crimeIndex: 32,
      rentPerSqFtYear: 36,
      footTraffic: 70,
      ageMix: AgeMix(young: 0.42, middle: 0.38, senior: 0.20),
      households: HouseholdMix(
        familiesWithKids: 0.30,
        students: 0.06,
        retirees: 0.14,
      ),
      streets: ['W 19th St', 'Heights Blvd', 'Yale St', 'White Oak Dr'],
      zoningBias: {ZoningType.neighborhoodCommercial: 1.8},
    ),
    NeighborhoodSeed(
      name: 'Midtown',
      center: GeoPoint(29.7400, -95.3770),
      medianIncome: 82000,
      density: 14000,
      crimeIndex: 52,
      rentPerSqFtYear: 32,
      footTraffic: 80,
      ageMix: AgeMix(young: 0.65, middle: 0.25, senior: 0.10),
      households: HouseholdMix(
        familiesWithKids: 0.08,
        students: 0.18,
        retirees: 0.06,
      ),
      streets: ['Main St', 'Bagby St', 'W Gray St', 'Travis St'],
      zoningBias: {ZoningType.mixedUse: 1.8},
    ),
    NeighborhoodSeed(
      name: 'EaDo',
      center: GeoPoint(29.7520, -95.3500),
      medianIncome: 70000,
      density: 6000,
      crimeIndex: 55,
      rentPerSqFtYear: 26,
      footTraffic: 60,
      ageMix: AgeMix(young: 0.58, middle: 0.30, senior: 0.12),
      households: HouseholdMix(
        familiesWithKids: 0.12,
        students: 0.10,
        retirees: 0.08,
      ),
      streets: ['St Emanuel St', 'Navigation Blvd', 'Leeland St', 'Polk St'],
      zoningBias: {ZoningType.lightIndustrial: 2.5},
    ),
    NeighborhoodSeed(
      name: 'Rice Village',
      center: GeoPoint(29.7160, -95.4130),
      medianIncome: 115000,
      density: 8000,
      crimeIndex: 22,
      rentPerSqFtYear: 40,
      footTraffic: 72,
      ageMix: AgeMix(young: 0.48, middle: 0.27, senior: 0.25),
      households: HouseholdMix(
        familiesWithKids: 0.22,
        students: 0.30,
        retirees: 0.16,
      ),
      streets: ['University Blvd', 'Kirby Dr', 'Morningside Dr', 'Rice Blvd'],
    ),
    NeighborhoodSeed(
      name: 'Upper Kirby',
      center: GeoPoint(29.7370, -95.4170),
      medianIncome: 120000,
      density: 9000,
      crimeIndex: 28,
      rentPerSqFtYear: 42,
      footTraffic: 68,
      ageMix: AgeMix(young: 0.45, middle: 0.33, senior: 0.22),
      households: HouseholdMix(
        familiesWithKids: 0.18,
        students: 0.08,
        retirees: 0.18,
      ),
      streets: ['Kirby Dr', 'W Alabama St', 'Richmond Ave', 'Westheimer Rd'],
    ),
    NeighborhoodSeed(
      name: 'River Oaks',
      center: GeoPoint(29.7560, -95.4150),
      medianIncome: 230000,
      density: 4000,
      crimeIndex: 15,
      rentPerSqFtYear: 48,
      footTraffic: 45,
      ageMix: AgeMix(young: 0.20, middle: 0.38, senior: 0.42),
      households: HouseholdMix(
        familiesWithKids: 0.32,
        students: 0.03,
        retirees: 0.30,
      ),
      streets: ['W Gray St', 'S Shepherd Dr', 'Westheimer Rd', 'San Felipe St'],
      zoningBias: {ZoningType.neighborhoodCommercial: 2.0},
    ),
    NeighborhoodSeed(
      name: 'Galleria/Uptown',
      center: GeoPoint(29.7400, -95.4630),
      medianIncome: 95000,
      density: 11000,
      crimeIndex: 40,
      rentPerSqFtYear: 44,
      footTraffic: 85,
      ageMix: AgeMix(young: 0.42, middle: 0.35, senior: 0.23),
      households: HouseholdMix(
        familiesWithKids: 0.16,
        students: 0.06,
        retirees: 0.18,
      ),
      streets: ['Post Oak Blvd', 'Westheimer Rd', 'San Felipe St', 'Sage Rd'],
      zoningBias: {ZoningType.office: 1.8, ZoningType.generalCommercial: 1.4},
    ),
    NeighborhoodSeed(
      name: 'Spring Branch',
      center: GeoPoint(29.8030, -95.4900),
      medianIncome: 62000,
      density: 7500,
      crimeIndex: 42,
      rentPerSqFtYear: 22,
      footTraffic: 50,
      ageMix: AgeMix(young: 0.35, middle: 0.38, senior: 0.27),
      households: HouseholdMix(
        familiesWithKids: 0.40,
        students: 0.05,
        retirees: 0.16,
      ),
      streets: ['Long Point Rd', 'Gessner Rd', 'Campbell Rd', 'Hammerly Blvd'],
      zoningBias: {ZoningType.generalCommercial: 1.5},
    ),
    NeighborhoodSeed(
      name: 'Third Ward',
      center: GeoPoint(29.7290, -95.3600),
      medianIncome: 32000,
      density: 6500,
      crimeIndex: 68,
      rentPerSqFtYear: 18,
      footTraffic: 48,
      ageMix: AgeMix(young: 0.50, middle: 0.25, senior: 0.25),
      households: HouseholdMix(
        familiesWithKids: 0.24,
        students: 0.28,
        retirees: 0.18,
      ),
      streets: ['Almeda Rd', 'Emancipation Ave', 'Holman St', 'Scott St'],
    ),
    NeighborhoodSeed(
      name: 'Gulfton',
      center: GeoPoint(29.7230, -95.4750),
      medianIncome: 30000,
      density: 22000,
      crimeIndex: 70,
      rentPerSqFtYear: 17,
      footTraffic: 55,
      ageMix: AgeMix(young: 0.48, middle: 0.37, senior: 0.15),
      households: HouseholdMix(
        familiesWithKids: 0.46,
        students: 0.06,
        retirees: 0.07,
      ),
      streets: ['Bellaire Blvd', 'Hillcroft Ave', 'Renwick Dr', 'Gulfton St'],
      zoningBias: {ZoningType.generalCommercial: 1.6},
    ),
    NeighborhoodSeed(
      name: 'Westchase',
      center: GeoPoint(29.7290, -95.5600),
      medianIncome: 58000,
      density: 6500,
      crimeIndex: 48,
      rentPerSqFtYear: 21,
      footTraffic: 52,
      ageMix: AgeMix(young: 0.45, middle: 0.38, senior: 0.17),
      households: HouseholdMix(
        familiesWithKids: 0.30,
        students: 0.05,
        retirees: 0.10,
      ),
      streets: [
        'Westheimer Rd',
        'Richmond Ave',
        'Briar Forest Dr',
        'Wilcrest Dr',
      ],
      zoningBias: {ZoningType.office: 2.0, ZoningType.lightIndustrial: 1.5},
    ),
    NeighborhoodSeed(
      name: 'Memorial',
      center: GeoPoint(29.7700, -95.5300),
      medianIncome: 160000,
      density: 3800,
      crimeIndex: 14,
      rentPerSqFtYear: 34,
      footTraffic: 40,
      ageMix: AgeMix(young: 0.22, middle: 0.40, senior: 0.38),
      households: HouseholdMix(
        familiesWithKids: 0.42,
        students: 0.03,
        retirees: 0.24,
      ),
      streets: ['Memorial Dr', 'Voss Rd', 'Woodway Dr', 'Bunker Hill Rd'],
      zoningBias: {ZoningType.neighborhoodCommercial: 2.0},
    ),
    NeighborhoodSeed(
      name: 'Downtown',
      center: GeoPoint(29.7580, -95.3650),
      medianIncome: 90000,
      density: 10000,
      crimeIndex: 60,
      rentPerSqFtYear: 38,
      footTraffic: 82,
      ageMix: AgeMix(young: 0.58, middle: 0.32, senior: 0.10),
      households: HouseholdMix(
        familiesWithKids: 0.05,
        students: 0.08,
        retirees: 0.05,
      ),
      streets: ['Main St', 'Travis St', 'Prairie St', 'Preston St'],
      zoningBias: {ZoningType.office: 2.2, ZoningType.mixedUse: 1.4},
    ),
    NeighborhoodSeed(
      name: 'Energy Corridor',
      center: GeoPoint(29.7820, -95.6200),
      medianIncome: 110000,
      density: 5200,
      crimeIndex: 24,
      rentPerSqFtYear: 30,
      footTraffic: 46,
      ageMix: AgeMix(young: 0.33, middle: 0.42, senior: 0.25),
      households: HouseholdMix(
        familiesWithKids: 0.38,
        students: 0.04,
        retirees: 0.18,
      ),
      streets: ['Eldridge Pkwy', 'Memorial Dr', 'Park Row', 'Briar Forest Dr'],
      zoningBias: {ZoningType.office: 2.2},
    ),
  ];

  static final _dallas = <NeighborhoodSeed>[
    _t('Uptown', 32.8000, -96.8010, 0.78, 0.92, [
      'McKinney Ave',
      'Cedar Springs Rd',
      'Routh St',
    ], rent: 1.05),
    _t('Deep Ellum', 32.7840, -96.7830, 0.45, 0.78, [
      'Elm St',
      'Main St',
      'Commerce St',
    ], rent: 1.05),
    _t('Bishop Arts', 32.7480, -96.8280, 0.45, 0.55, [
      'W Davis St',
      'N Bishop Ave',
      'W 7th St',
    ], rent: 1.05),
    _t('Lower Greenville', 32.8140, -96.7700, 0.58, 0.70, [
      'Greenville Ave',
      'Belmont Ave',
      'Lewis St',
    ], rent: 1.05),
    _t('Lakewood', 32.8180, -96.7510, 0.80, 0.35, [
      'Abrams Rd',
      'Gaston Ave',
      'La Vista Dr',
    ], rent: 1.05),
    _t('Oak Lawn', 32.8090, -96.8150, 0.65, 0.82, [
      'Oak Lawn Ave',
      'Lemmon Ave',
      'Cedar Springs Rd',
    ], rent: 1.05),
    _t(
      'Design District',
      32.7960,
      -96.8250,
      0.60,
      0.48,
      ['Dragon St', 'Oak Lawn Ave', 'Slocum St'],
      rent: 1.05,
      bias: {ZoningType.lightIndustrial: 2.5},
    ),
  ];

  static final _austin = <NeighborhoodSeed>[
    _t(
      'Downtown',
      30.2680,
      -97.7430,
      0.75,
      0.95,
      ['Congress Ave', 'W 6th St', 'Colorado St'],
      income: 1.1,
      rent: 1.2,
      bias: {ZoningType.office: 2.0},
    ),
    _t(
      'South Congress',
      30.2480,
      -97.7500,
      0.65,
      0.70,
      ['S Congress Ave', 'S 1st St', 'W Elizabeth St'],
      income: 1.1,
      rent: 1.2,
    ),
    _t(
      'East Austin',
      30.2640,
      -97.7200,
      0.50,
      0.65,
      ['E 6th St', 'E Cesar Chavez St', 'Manor Rd'],
      income: 1.1,
      rent: 1.2,
    ),
    _t(
      'Hyde Park',
      30.3060,
      -97.7280,
      0.55,
      0.60,
      ['Duval St', 'Guadalupe St', 'E 43rd St'],
      students: 0.22,
      income: 1.1,
      rent: 1.2,
    ),
    _t(
      'Mueller',
      30.2980,
      -97.7050,
      0.70,
      0.50,
      ['Aldrich St', 'Berkman Dr', 'Philomena St'],
      income: 1.1,
      rent: 1.2,
      bias: {ZoningType.mixedUse: 2.0},
    ),
    _t(
      'The Domain',
      30.4020,
      -97.7250,
      0.75,
      0.62,
      ['Domain Dr', 'Burnet Rd', 'Braker Ln'],
      income: 1.1,
      rent: 1.2,
    ),
    _t(
      'Zilker',
      30.2600,
      -97.7700,
      0.80,
      0.45,
      ['Barton Springs Rd', 'S Lamar Blvd', 'Kinney Ave'],
      income: 1.1,
      rent: 1.2,
    ),
  ];

  static final _sanAntonio = <NeighborhoodSeed>[
    _t(
      'Pearl',
      29.4430,
      -98.4800,
      0.65,
      0.70,
      ['E Grayson St', 'Broadway', 'Avenue A'],
      income: 0.85,
      rent: 0.8,
    ),
    _t(
      'Southtown',
      29.4120,
      -98.4950,
      0.45,
      0.55,
      ['S Alamo St', "S St Mary's St", 'Probandt St'],
      income: 0.85,
      rent: 0.8,
    ),
    _t(
      'Alamo Heights',
      29.4850,
      -98.4650,
      0.85,
      0.35,
      ['Broadway', 'Austin Hwy', 'Olmos Dr'],
      income: 0.85,
      rent: 0.8,
    ),
    _t(
      'Stone Oak',
      29.6400,
      -98.4890,
      0.75,
      0.25,
      ['Stone Oak Pkwy', 'Sonterra Blvd', 'Evans Rd'],
      income: 0.85,
      rent: 0.8,
    ),
    _t(
      'Medical Center',
      29.5080,
      -98.5750,
      0.50,
      0.60,
      ['Babcock Rd', 'Medical Dr', 'Wurzbach Rd'],
      income: 0.85,
      rent: 0.8,
      bias: {ZoningType.office: 2.0},
    ),
    _t(
      'Downtown',
      29.4250,
      -98.4890,
      0.40,
      0.85,
      ['Houston St', 'Commerce St', 'Navarro St'],
      income: 0.85,
      rent: 0.8,
    ),
  ];

  static final _atlanta = <NeighborhoodSeed>[
    _t(
      'Midtown',
      33.7840,
      -84.3830,
      0.70,
      0.95,
      ['Peachtree St NE', '10th St NE', 'Juniper St NE'],
      students: 0.12,
      rent: 1.05,
    ),
    _t('Old Fourth Ward', 33.7650, -84.3700, 0.60, 0.80, [
      'Edgewood Ave SE',
      'Ponce de Leon Ave NE',
      'Boulevard NE',
    ], rent: 1.05),
    _t('Buckhead', 33.8400, -84.3800, 0.90, 0.60, [
      'Peachtree Rd NE',
      'Roswell Rd',
      'Pharr Rd NE',
    ], rent: 1.05),
    _t('Virginia-Highland', 33.7810, -84.3530, 0.75, 0.55, [
      'N Highland Ave NE',
      'Virginia Ave NE',
      'Monroe Dr NE',
    ], rent: 1.05),
    _t('Inman Park', 33.7570, -84.3530, 0.75, 0.50, [
      'Euclid Ave NE',
      'Elizabeth St NE',
      'Edgewood Ave NE',
    ], rent: 1.05),
    _t(
      'West Midtown',
      33.7850,
      -84.4150,
      0.60,
      0.55,
      ['Howell Mill Rd NW', 'Marietta St NW', '14th St NW'],
      rent: 1.05,
      bias: {ZoningType.lightIndustrial: 2.5},
    ),
    _t('Decatur', 33.7750, -84.2960, 0.70, 0.35, [
      'W Ponce de Leon Ave',
      'Church St',
      'E Court Sq',
    ], rent: 1.05),
  ];

  static NeighborhoodSeed _t(
    String name,
    double lat,
    double lng,
    double affluence,
    double urbanity,
    List<String> streets, {
    double students = 0,
    double income = 1,
    double rent = 1,
    Map<ZoningType, double> bias = const {},
  }) => NeighborhoodSeed.fromTraits(
    name: name,
    center: GeoPoint(lat, lng),
    affluence: affluence,
    urbanity: urbanity,
    streets: streets,
    students: students,
    incomeScale: income,
    rentScale: rent,
    zoningBias: bias,
  );
}
