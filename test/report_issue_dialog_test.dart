import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_shared/dialogs/report_issue_dialog.dart';
import 'package:kiddo_shared/theme/theme_manager.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

Widget _host() {
  return ChangeNotifierProvider(
    create: (_) => ThemeManager(),
    child: MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showDialog(
              context: context,
              builder: (_) => const ReportIssueDialog(),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
}

Future<void> _openDialog(WidgetTester tester) async {
  await tester.pumpWidget(_host());
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() {
    // The app bootstrap loads .env from assets; widget tests must provide it.
    dotenv.testLoad(fileInput: 'API_BASE_URL=https://example.test/api/v1');
  });

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'KidDo Child',
      packageName: 'com.kiddo.child',
      version: '1.3.3',
      buildNumber: '20',
      buildSignature: '',
    );
  });

  testWidgets('a valid report is posted and confirmed', (tester) async {
    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response(
        jsonEncode({'_id': 'abc', 'status': 'open', 'category': 'bug'}),
        201,
        headers: {'content-type': 'application/json'},
      );
    });

    await http.runWithClient(() async {
      await _openDialog(tester);

      expect(find.text('Report an Issue'), findsOneWidget);
      expect(find.text('SUBMIT REPORT'), findsOneWidget);

      await tester.enterText(
        find.byType(TextField),
        'The victory dialog overflows on my phone.',
      );
      await tester.tap(find.text('SUBMIT REPORT'));
      await tester.pumpAndSettle();

      expect(find.text('Report an Issue'), findsNothing);
      expect(
        find.text('Issue reported successfully! Thank you.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      expect(captured, isNotNull);
      expect(captured!.method, 'POST');
      expect(captured!.url.path, endsWith('/api/v1/issues'));
      final body = jsonDecode(captured!.body) as Map<String, dynamic>;
      expect(body['category'], 'bug');
      expect(
        body['description'],
        'The victory dialog overflows on my phone.',
      );
      expect(body.containsKey('deviceInfo'), isTrue);
      expect(body.containsKey('appVersion'), isTrue);
      expect(body['appVersion'], '1.3.3+20');
    }, () => client);
  });

  testWidgets('a too-short description never hits the network', (tester) async {
    http.Request? captured;
    final client = MockClient((request) async {
      captured = request;
      return http.Response('{}', 201);
    });

    await http.runWithClient(() async {
      await _openDialog(tester);

      await tester.enterText(find.byType(TextField), 'short');
      await tester.tap(find.text('SUBMIT REPORT'));
      await tester.pumpAndSettle();

      expect(
        find.text('Please describe the issue in at least 10 characters.'),
        findsOneWidget,
      );
      expect(captured, isNull);
      expect(tester.takeException(), isNull);
    }, () => client);
  });

  testWidgets('a server failure keeps the dialog open and explains it',
      (tester) async {
    final client = MockClient((request) async {
      return http.Response(
        jsonEncode({'success': false, 'message': 'Server is busy'}),
        500,
        headers: {'content-type': 'application/json'},
      );
    });

    await http.runWithClient(() async {
      await _openDialog(tester);

      await tester.enterText(
        find.byType(TextField),
        'Something went wrong when I submitted this.',
      );
      await tester.tap(find.text('SUBMIT REPORT'));
      await tester.pumpAndSettle();

      expect(find.text('Report an Issue'), findsOneWidget);
      expect(find.textContaining('Failed to submit'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, () => client);
  });
}
