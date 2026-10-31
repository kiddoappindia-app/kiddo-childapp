import 'package:kiddo_shared/api/api_service.dart';
import 'package:kiddo_shared/api/endpoints.dart';

/// Issue reporting datasource used by `ReportIssueDialog` (and shake-to-report).
class IssueService {
  IssueService._();

  static Future<dynamic> submit(Map<String, dynamic> body) =>
      ApiService.post(Endpoints.issues, body: body);
}