import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/screens/compare_screen.dart';
import '../presentation/screens/location_detail_screen.dart';
import '../presentation/screens/results_screen.dart';
import '../presentation/screens/search_screen.dart';

/// App routes. go_router's default hash URLs (`/#/results`) are kept so a
/// page refresh on GitHub Pages never hits a missing server path.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SearchScreen(),
      ),
      GoRoute(
        path: '/results',
        builder: (context, state) => const ResultsScreen(),
      ),
      GoRoute(
        path: '/location/:id',
        builder: (context, state) =>
            LocationDetailScreen(locationId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/compare',
        builder: (context, state) => const CompareScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
