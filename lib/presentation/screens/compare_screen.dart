import 'package:material_ui/material_ui.dart';

import '../../domain/entities/entities.dart';

class CompareScreen extends StatelessWidget {
  const CompareScreen({super.key, required this.criteria, required this.ids});

  final SearchCriteria? criteria;
  final List<String> ids;

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('Compare')));
}
