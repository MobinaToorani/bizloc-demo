import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../application/search_form_notifier.dart';
import '../domain/entities/entities.dart';
import '../presentation/screens/compare_screen.dart';
import '../presentation/screens/location_detail_screen.dart';
import '../presentation/screens/results_screen.dart';
import '../presentation/screens/search_screen.dart';

/// App routes. go_router's default hash URLs (`/#/?city=...`) are kept so a
/// page refresh on GitHub Pages never requests a missing server path.
///
/// The app opens straight onto the map and ranked list. Without criteria in
/// the URL it shows the last search, or the Houston coffee shop example.
final routerProvider = Provider<GoRouter>((ref) {
  SearchCriteria homeCriteria(GoRouterState state) =>
      SearchCriteria.fromQuery(state.uri.queryParameters) ??
      ref.read(searchFormProvider).toCriteria() ??
      SearchFormNotifier.quickStartCriteria;

  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => ResultsScreen(
          criteria: homeCriteria(state),
          tour: state.uri.queryParameters['tour'] == '1',
        ),
      ),
      // Old links: /results?city=... now lives at /?city=...
      GoRoute(
        path: '/results',
        redirect: (context, state) => Uri(
          path: '/',
          queryParameters: state.uri.queryParameters,
        ).toString(),
      ),
      GoRoute(
        path: '/search',
        pageBuilder: (context, state) =>
            const MaterialPage(fullscreenDialog: true, child: SearchScreen()),
      ),
      GoRoute(
        path: '/location/:id',
        builder: (context, state) => LocationDetailScreen(
          locationId: state.pathParameters['id']!,
          criteria: SearchCriteria.fromQuery(state.uri.queryParameters),
        ),
      ),
      GoRoute(
        path: '/compare',
        builder: (context, state) => CompareScreen(
          criteria: SearchCriteria.fromQuery(state.uri.queryParameters),
          ids: (state.uri.queryParameters['ids'] ?? '')
              .split(',')
              .where((id) => id.isNotEmpty)
              .toList(),
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
