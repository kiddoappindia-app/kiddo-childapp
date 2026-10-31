import 'package:kiddo_shared/api/api_client.dart';
import 'package:kiddo_shared/models/school_message.dart';
import 'package:kiddo_shared/services/logger.dart';

class MessageService {
  final ApiClient _api = ApiClient();

  Future<SchoolMessage?> sendMessage(Map<String, dynamic> data) async {
    try {
      final resp = await _api.post('/api/v1/messages', data: data);
      return SchoolMessage.fromJson(resp['data']);
    } catch (e) {
      Logger.error('Failed to send message: $e');
      return null;
    }
  }

  Future<List<SchoolMessage>> getConversation(String userId, {int page = 1, int limit = 50}) async {
    try {
      final resp = await _api.get('/api/v1/messages/$userId', queryParams: {
        'page': page,
        'limit': limit,
      });
      return (resp['data'] as List).map((m) => SchoolMessage.fromJson(m)).toList();
    } catch (e) {
      Logger.error('Failed to get conversation: $e');
      return [];
    }
  }

  Future<List<MessageConversation>> getConversations() async {
    try {
      final resp = await _api.get('/api/v1/messages/conversations');
      return (resp['data'] as List).map((c) => MessageConversation.fromJson(c)).toList();
    } catch (e) {
      Logger.error('Failed to get conversations: $e');
      return [];
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final resp = await _api.get('/api/v1/messages/unread');
      return resp['data']['count'] ?? 0;
    } catch (e) {
      Logger.error('Failed to get unread count: $e');
      return 0;
    }
  }

  Future<void> markAsRead(String messageId) async {
    try {
      await _api.post('/api/v1/messages/$messageId/read');
    } catch (e) {
      Logger.error('Failed to mark as read: $e');
    }
  }

  Future<void> markConversationAsRead(String userId) async {
    try {
      await _api.post('/api/v1/messages/read/$userId');
    } catch (e) {
      Logger.error('Failed to mark conversation as read: $e');
    }
  }
}
