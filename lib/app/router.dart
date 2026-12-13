import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/entities/entities.dart';
import '../presentation/screens/compare_screen.dart';
import '../presentation/screens/location_detail_screen.dart';
import '../presentation/screens/results_screen.dart';
import '../presentation/screens/search_screen.dart';

/// App routes. go_router's default hash URLs (`/#/results?...`) are kept so
/// a page refresh on GitHub Pages never requests a missing server path.
/// Search criteria live in the query string, so refreshed and shared links
/// restore the same results.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/results',
        builder: (context, state) => ResultsScreen(
          criteria: SearchCriteria.fromQuery(state.uri.queryParameters),
        ),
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
