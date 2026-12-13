import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';

class LocationDetailScreen extends StatelessWidget {
  const LocationDetailScreen({
    super.key,
    required this.locationId,
    required this.criteria,
  });

  final String locationId;
  final SearchCriteria? criteria;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text('Location $locationId')));
}
