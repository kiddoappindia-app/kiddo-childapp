import 'package:kiddo_shared/api/api_service.dart';

class ApiClient {
  /// Most shared services were written with a full `/api/v1/...` path while
  /// [ApiService] already prepends the configured base URL (which ends in
  /// `/api/v1`). Strip the duplicate prefix so those calls resolve.
  static String _normalize(String endpoint) {
    if (endpoint == '/api/v1') return '/';
    if (endpoint.startsWith('/api/v1/')) {
      return endpoint.substring('/api/v1'.length);
    }
    return endpoint;
  }

  Future<dynamic> get(String endpoint, {Map<String, dynamic>? queryParams}) async {
    var uri = _normalize(endpoint);
    if (queryParams != null && queryParams.isNotEmpty) {
      final query = Uri(
        queryParameters: queryParams.map((k, v) => MapEntry(k, v.toString())),
      ).query;
      uri = '$uri?$query';
    }
    return ApiService.get(uri);
  }

  Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? data,
  }) =>
      ApiService.post(_normalize(endpoint), body: data ?? body);

  Future<dynamic> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? data,
  }) =>
      ApiService.patch(_normalize(endpoint), body: data ?? body);

  Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, dynamic>? data,
  }) =>
      ApiService.put(_normalize(endpoint), body: data ?? body);

  Future<dynamic> delete(String endpoint) => ApiService.delete(_normalize(endpoint));
}
