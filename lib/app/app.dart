import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/theme_mode_notifier.dart';
import 'router.dart';
import 'theme.dart';

/// Root widget: router, themes and the Material compatibility bridge.
class BizlocApp extends ConsumerWidget {
  const BizlocApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      scrollBehavior: const _AppScrollBehavior(),
      title: 'Bizloc Demo',
      debugShowCheckedModeBanner: false,
      theme: BizlocTheme.light(),
      darkTheme: BizlocTheme.dark(),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: router,
      // flutter_map, fl_chart and the cluster plugin still import
      // package:flutter/material.dart, which is a separate copy of Material.
      // The bridge exposes our material_ui theme and localizations to those
      // widgets. It is deprecated on purpose (a temporary migration aid, per
      // the material_ui README); remove it once those packages migrate.
      builder: (context, child) =>
          // ignore: deprecated_member_use
          MaterialUiCompatibilityBridge(child: child ?? const SizedBox()),
    );
  }
}

/// Lets a mouse drag lists and the results sheet the way a finger does, so
/// the app feels the same in a desktop browser as on a phone.
class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
  };
}
