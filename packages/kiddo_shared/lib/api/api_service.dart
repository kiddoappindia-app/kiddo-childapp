import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:kiddo_shared/api/api_interceptor.dart';
import 'package:kiddo_shared/config/app_config.dart';

class ApiService {
  /// Unwraps the backend `{ success, data }` envelope when present.
  static dynamic unwrap(dynamic body) {
    if (body is Map && body.containsKey('data')) return body['data'];
    return body;
  }

  static String get baseUrl => _resolveBaseUrl();

  static Function()? get onUnauthorized => ApiInterceptor.onUnauthorized;
  static set onUnauthorized(Function()? callback) =>
      ApiInterceptor.onUnauthorized = callback;

  static TokenRefreshCallback? get onRefreshToken =>
      ApiInterceptor.onRefreshToken;
  static set onRefreshToken(TokenRefreshCallback? callback) =>
      ApiInterceptor.onRefreshToken = callback;

  static String _resolveBaseUrl() {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) {
      return configured;
    }

    return AppConfig.apiBaseUrl;
  }

  static void setToken(String? token) => ApiInterceptor.setToken(token);

  /// True when an authenticated request can be made (used by push token
  /// registration to avoid calling protected endpoints from the login screen).
  static bool get hasToken =>
      (ApiInterceptor.headers['Authorization'] ?? '').isNotEmpty;

  static Future<dynamic> get(String endpoint, {bool allowRefresh = true}) {
    final url = '$baseUrl$endpoint';
    final auth = ApiInterceptor.headers['Authorization'] ?? '';
    final key = '$url|$auth';

    final existing = _inFlightGets[key];
    if (existing != null) {
      return _send(() => existing, allowRefresh: allowRefresh);
    }

    final request = _getWithRetry(url);
    _inFlightGets[key] = request;
    request.whenComplete(() {
      if (identical(_inFlightGets[key], request)) {
        _inFlightGets.remove(key);
      }
    }).ignore();

    // The first attempt shares the in-flight request; a retry after a token
    // refresh must issue a fresh request with the new Authorization header.
    var firstAttempt = true;
    return _send(() {
      if (firstAttempt) {
        firstAttempt = false;
        return request;
      }
      return _getWithRetry(url);
    }, allowRefresh: allowRefresh);
  }

  static Future<dynamic> post(
    String endpoint, {
    Map<String, dynamic>? body,
    bool allowRefresh = true,
  }) => _send(
    () => http.post(
      Uri.parse('$baseUrl$endpoint'),
      headers: ApiInterceptor.headers,
      body: body != null ? jsonEncode(body) : null,
    ),
    allowRefresh: allowRefresh,
  );

  static Future<dynamic> patch(
    String endpoint, {
    Map<String, dynamic>? body,
    bool allowRefresh = true,
  }) => _send(
    () => http.patch(
      Uri.parse('$baseUrl$endpoint'),
      headers: ApiInterceptor.headers,
      body: body != null ? jsonEncode(body) : null,
    ),
    allowRefresh: allowRefresh,
  );

  static Future<dynamic> put(
    String endpoint, {
    Map<String, dynamic>? body,
    bool allowRefresh = true,
  }) => _send(
    () => http.put(
      Uri.parse('$baseUrl$endpoint'),
      headers: ApiInterceptor.headers,
      body: body != null ? jsonEncode(body) : null,
    ),
    allowRefresh: allowRefresh,
  );

  static Future<dynamic> delete(String endpoint, {bool allowRefresh = true}) =>
      _send(
        () => http.delete(
          Uri.parse('$baseUrl$endpoint'),
          headers: ApiInterceptor.headers,
        ),
        allowRefresh: allowRefresh,
      );

  static const Duration _requestTimeout = Duration(seconds: 30);
  static const int _maxGetRetries = 2;
  static const Set<int> _retryableStatusCodes = {408, 429, 500, 502, 503, 504};
  static const Duration _maxRetryAfterWait = Duration(seconds: 10);

  /// In-flight GET requests keyed by URL + auth token. Concurrent identical
  /// reads share one network call instead of each issuing their own.
  static final Map<String, Future<http.Response>> _inFlightGets = {};

  /// Bounded retry for idempotent GETs only (never mutations). Retries network
  /// failures and transient status codes with exponential backoff and respects
  /// Retry-After. Non-transient 4xx responses are returned as-is.
  static Future<http.Response> _getWithRetry(String url) async {
    var attempt = 0;

    while (true) {
      try {
        final response = await http
            .get(Uri.parse(url), headers: ApiInterceptor.headers)
            .timeout(_requestTimeout);

        if (attempt < _maxGetRetries &&
            _retryableStatusCodes.contains(response.statusCode)) {
          final delay = _retryDelay(response, attempt);
          attempt++;
          await Future.delayed(delay);
          continue;
        }
        return response;
      } catch (error) {
        if (attempt >= _maxGetRetries || !_isTransientError(error)) rethrow;
        await Future.delayed(_backoffDelay(attempt));
        attempt++;
      }
    }
  }

  static Duration _retryDelay(http.Response response, int attempt) {
    final retryAfter = response.headers['retry-after']?.trim();
    if (retryAfter != null) {
      final seconds = int.tryParse(retryAfter);
      if (seconds != null && seconds > 0) {
        final capped = seconds > _maxRetryAfterWait.inSeconds
            ? _maxRetryAfterWait.inSeconds
            : seconds;
        return Duration(seconds: capped);
      }
    }
    return _backoffDelay(attempt);
  }

  static Duration _backoffDelay(int attempt) =>
      Duration(milliseconds: 500 * (1 << attempt));

  static bool _isTransientError(Object error) {
    if (error is TimeoutException || error is http.ClientException) return true;
    final text = error.toString();
    return text.contains('SocketException') ||
        text.contains('Failed host lookup');
  }

  static Future<dynamic> _send(
    Future<http.Response> Function() request, {
    bool allowRefresh = true,
  }) async {
    try {
      var response = await request().timeout(const Duration(seconds: 30));

      // A real expired access token is recoverable: refresh once and replay
      // the request with the new header. Login-flow 401s are not refreshed.
      if (allowRefresh &&
          response.statusCode == 401 &&
          onRefreshToken != null &&
          !_isLoginFlowResponse(response)) {
        final refreshedToken = await onRefreshToken!();
        if (refreshedToken != null && refreshedToken.isNotEmpty) {
          ApiInterceptor.setToken(refreshedToken);
          response = await request().timeout(const Duration(seconds: 30));
        }
      }

      return _handleResponse(response);
    } on TimeoutException {
      throw const ApiNetworkException(
        "We're having trouble connecting. Please check your internet connection and try again.",
      );
    } on http.ClientException {
      throw const ApiNetworkException(
        'No internet connection. Please check your connection and try again.',
      );
    } catch (error) {
      final text = error.toString();
      if (text.contains('SocketException') ||
          text.contains('Failed host lookup')) {
        throw const ApiNetworkException(
          'No internet connection. Please check your connection and try again.',
        );
      }
      rethrow;
    }
  }

  /// Error codes that are expected during sign-in and must never trigger the
  /// global "session expired" logout.
  static const Set<String> _loginFlowCodes = {
    'AUTH_INVALID_CREDENTIALS',
    'AUTH_ACCOUNT_NOT_FOUND',
    'AUTH_PARENT_REGISTRATION_REQUIRED',
    'AUTH_ACCOUNT_DISABLED',
    'AUTH_EMAIL_NOT_VERIFIED',
    'AUTH_PROVIDER_NOT_AVAILABLE',
    'ADMIN_ACCESS_DENIED',
    'ADMIN_ACCOUNT_MOBILE_ACCESS_DENIED',
    'MOBILE_ACCESS_DENIED',
    'MOBILE_ACCOUNT_WEB_ACCESS_DENIED',
  };

  static Map<String, dynamic>? _decodeBody(http.Response response) {
    if (response.body.isEmpty) return null;
    try {
      final parsed = jsonDecode(response.body);
      return parsed is Map<String, dynamic> ? parsed : null;
    } catch (_) {
      return null;
    }
  }

  static bool _isLoginFlowResponse(http.Response response) {
    final code = _decodeBody(response)?['code'];
    return code is String && _loginFlowCodes.contains(code);
  }

  static dynamic _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return jsonDecode(response.body);
    }

    final decoded = _decodeBody(response);
    final code = decoded?['code'] as String?;
    final message =
        (decoded?['message'] as String?) ??
        (decoded?['error'] is String ? decoded!['error'] as String : null);
    final fields = decoded?['fields'] as Map<String, dynamic>?;

    if (response.statusCode == 401) {
      final isLoginFlow = code != null && _loginFlowCodes.contains(code);

      if (!isLoginFlow) {
        // Genuine session failure: notify the app so it can log out.
        ApiInterceptor.handleUnauthorized();
        throw AuthException(
          message ?? 'Your session has expired. Please sign in again.',
          code: code,
        );
      }

      throw ApiException(
        message ?? 'Sign in failed. Please check your details and try again.',
        code: code,
        statusCode: response.statusCode,
        fields: fields,
      );
    }

    if (response.statusCode == 403) {
      // Authorization failure, not an expired session. Never log the user out.
      throw ApiException(
        message ?? "You don't have permission to perform this action.",
        code: code,
        statusCode: response.statusCode,
        fields: fields,
      );
    }

    throw ApiException(
      message ?? 'Something went wrong. Please try again.',
      code: code ?? 'HTTP_${response.statusCode}',
      statusCode: response.statusCode,
      fields: fields,
    );
  }
}

/// Thrown for business/authorization errors. Carries a stable `code` so the UI
/// can show a specific message (e.g. ADMIN_ACCOUNT_MOBILE_ACCESS_DENIED).
class ApiException implements Exception {
  final String message;
  final String? code;
  final int? statusCode;
  final Map<String, dynamic>? fields;

  const ApiException(this.message, {this.code, this.statusCode, this.fields});

  @override
  String toString() => message;
}

/// Thrown when the session is no longer valid (401 on a protected call).
class AuthException implements Exception {
  final String message;
  final String? code;

  const AuthException(this.message, {this.code});

  @override
  String toString() => message;
}

/// Thrown for connectivity problems. Message is already user-friendly.
class ApiNetworkException implements Exception {
  final String message;

  const ApiNetworkException(this.message);

  @override
  String toString() => message;
}
