/// Simplified land-use categories.
///
/// Houston famously has no zoning code; there, these categories stand in for
/// deed restrictions and land-use rules. Other cities map to their real
/// zoning districts in a production data source.
enum ZoningType {
  neighborhoodCommercial('C-1', 'Neighborhood commercial'),
  generalCommercial('C-2', 'General commercial'),
  mixedUse('MU', 'Mixed use'),
  office('O', 'Office'),
  lightIndustrial('M-1', 'Light industrial');

  const ZoningType(this.code, this.label);

  final String code;
  final String label;
}
