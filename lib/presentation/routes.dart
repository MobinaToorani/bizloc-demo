import '../domain/entities/entities.dart';

/// Builds app locations. Search criteria travel in the query string so a
/// refreshed or shared link restores the same results.
abstract final class AppRoutes {
  /// The "New analysis" screen, shown as a full-screen modal.
  static const search = '/search';

  /// Home: the map and ranked list for [c], or for the last or default
  /// search when [c] is null.
  static String home([SearchCriteria? c]) =>
      c == null ? '/' : Uri(path: '/', queryParameters: c.toQuery()).toString();

  static String results(SearchCriteria c) => home(c);

  static String location(String id, SearchCriteria c) =>
      Uri(path: '/location/$id', queryParameters: c.toQuery()).toString();

  static String compare(SearchCriteria c, List<String> ids) => Uri(
    path: '/compare',
    queryParameters: {...c.toQuery(), 'ids': ids.join(',')},
  ).toString();
}
