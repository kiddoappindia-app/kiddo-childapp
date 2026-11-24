import 'dart:convert';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/services/task_service.dart';

void main() {
  setUpAll(() {
    dotenv.testLoad(fileInput: 'API_BASE_URL=http://127.0.0.1:1/api/v1');
  });

  tearDown(() {
    ApiService.onUnauthorized = null;
    ApiService.onRefreshToken = null;
    ApiService.setToken(null);
  });

  test(
    'completeTask sends the photo proof with the completed transition',
    () async {
      ApiService.setToken('token');
      Map<String, dynamic>? sentBody;
      String? sentMethod;

      await http.runWithClient(
        () async {
          await TaskService.completeTask(
            'task-1',
            proofUrl: 'data:image/jpeg;base64,abc',
          );
        },
        () => MockClient((request) async {
          sentMethod = request.method;
          sentBody = jsonDecode(request.body) as Map<String, dynamic>;
          return http.Response(
            '{}',
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      expect(sentMethod, 'PATCH');
      expect(sentBody?['status'], 'completed');
      expect(sentBody?['proofUrl'], 'data:image/jpeg;base64,abc');
    },
  );
}
