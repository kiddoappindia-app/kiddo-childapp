import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiddo_shared/api/api_service.dart';

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=http://127.0.0.1:1/api/v1');
  });

  tearDown(() {
    ApiService.onUnauthorized = null;
    ApiService.onRefreshToken = null;
    ApiService.setToken(null);
  });

  test('403 is a permission error and never logs the child out', () async {
    var loggedOut = false;
    ApiService.onUnauthorized = () => loggedOut = true;

    await http.runWithClient(
      () async {
        await expectLater(
          ApiService.get('/forbidden'),
          throwsA(
            isA<ApiException>()
                .having((e) => e.statusCode, 'statusCode', 403)
                .having((e) => e.code, 'code', 'PERMISSION_DENIED'),
          ),
        );
      },
      () => MockClient(
        (_) async => http.Response(
          '{"code":"PERMISSION_DENIED","message":"You do not have access"}',
          403,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );

    expect(loggedOut, isFalse);
  });

  test('401 session expiry refreshes once and retries the request', () async {
    ApiService.setToken('old-token');
    var refreshes = 0;
    final authorizations = <String?>[];

    ApiService.onRefreshToken = () async {
      refreshes++;
      return 'new-token';
    };

    await http.runWithClient(
      () async {
        final result = await ApiService.get('/protected');
        expect(result, {'ok': true});
      },
      () => MockClient((request) async {
        authorizations.add(request.headers['Authorization']);
        if (request.headers['Authorization'] == 'Bearer old-token') {
          return http.Response(
            '{"code":"AUTH_TOKEN_EXPIRED","message":"expired"}',
            401,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          '{"ok":true}',
          200,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    expect(refreshes, 1);
    expect(authorizations, ['Bearer old-token', 'Bearer new-token']);
  });

  test('a failed child login is never treated as an expired session', () async {
    var refreshes = 0;
    ApiService.onRefreshToken = () async {
      refreshes++;
      return 'unexpected';
    };

    await http.runWithClient(
      () async {
        await expectLater(
          ApiService.post('/auth/children/login', body: {'code': 'BAD'}),
          throwsA(isA<ApiException>()),
        );
      },
      () => MockClient(
        (_) async => http.Response(
          '{"code":"AUTH_INVALID_CREDENTIALS","message":"Invalid code"}',
          401,
          headers: {'content-type': 'application/json'},
        ),
      ),
    );

    expect(refreshes, 0);
  });
}
