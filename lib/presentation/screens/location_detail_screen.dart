import 'package:material_ui/material_ui.dart';

class LocationDetailScreen extends StatelessWidget {
  const LocationDetailScreen({super.key, required this.locationId});

  final String locationId;

  @override
  Widget build(BuildContext context) =>
      Scaffold(body: Center(child: Text('Location $locationId')));
}
