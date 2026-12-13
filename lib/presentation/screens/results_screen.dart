import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';

class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.criteria});

  final SearchCriteria? criteria;

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Results')));
}
