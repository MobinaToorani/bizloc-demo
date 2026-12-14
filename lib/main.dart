import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  // Show pushed screens (detail, compare) in the address bar, so whatever
  // the user is looking at can be copied and shared.
  GoRouter.optionURLReflectsImperativeAPIs = true;
  runApp(const ProviderScope(child: BizlocApp()));
}
