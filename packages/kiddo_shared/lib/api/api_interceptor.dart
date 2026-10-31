typedef TokenRefreshCallback = Future<String?> Function();

/// Centralized HTTP header / token / unauthorized handling used by [ApiService].
///
/// - same `Content-Type` default header
/// - same `Authorization: Bearer <token>` semantics
/// - `onUnauthorized` is only for a real session failure (401)
/// - `onRefreshToken` performs a single-flight refresh and returns a new token
class ApiInterceptor {
  ApiInterceptor._();

  /// Invoked when the backend returns a 401 session failure.
  static Function()? onUnauthorized;

  /// Returns a fresh access token, or null when the session cannot be saved.
  static TokenRefreshCallback? onRefreshToken;

  static final Map<String, String> _headers = {
    'Content-Type': 'application/json',
  };

  static Map<String, String> get headers => _headers;

  static void setToken(String? token) {
    if (token != null) {
      _headers['Authorization'] = 'Bearer $token';
    } else {
      _headers.remove('Authorization');
    }
  }

  static void handleUnauthorized() {
    onUnauthorized?.call();
  }
}
