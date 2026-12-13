import '../domain/entities/entities.dart';

/// Builds app locations. Search criteria travel in the query string so a
/// refreshed or shared link restores the same results.
abstract final class AppRoutes {
  static const search = '/';

  static String results(SearchCriteria c) =>
      Uri(path: '/results', queryParameters: c.toQuery()).toString();

  static String location(String id, SearchCriteria c) =>
      Uri(path: '/location/$id', queryParameters: c.toQuery()).toString();

  static String compare(SearchCriteria c, List<String> ids) => Uri(
        path: '/compare',
        queryParameters: {...c.toQuery(), 'ids': ids.join(',')},
      ).toString();
}
