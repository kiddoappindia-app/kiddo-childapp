import 'package:flutter/foundation.dart';
import '../api/api_service.dart';
import '../api/endpoints.dart';
import '../models/app_notification.dart';
import 'logger.dart';

class NotificationInboxService {
  NotificationInboxService._();
  static final NotificationInboxService instance = NotificationInboxService._();

  final ValueNotifier<int> unreadCount = ValueNotifier<int>(0);

  void reset() => unreadCount.value = 0;

  Future<NotificationPage?> fetch({int limit = 30, String? cursor}) async {
    if (!ApiService.hasToken) return const NotificationPage(items: []);
    try {
      final cursorQuery = cursor == null || cursor.isEmpty
          ? ''
          : '&cursor=${Uri.encodeQueryComponent(cursor)}';
      final response = await ApiService.get(
        '${Endpoints.notificationsInbox}?limit=$limit$cursorQuery',
      );
      final data = ApiService.unwrap(response);
      if (data is! Map) return null;
      final rawItems = data['items'];
      final items = rawItems is List
          ? rawItems
                .whereType<Map>()
                .map(
                  (item) => AppNotification.fromJson(
                    Map<String, dynamic>.from(item),
                  ),
                )
                .toList()
          : <AppNotification>[];
      final count = data['unreadCount'];
      if (count is num) unreadCount.value = count.toInt();
      return NotificationPage(
        items: items,
        nextCursor: data['nextCursor'] as String?,
        unreadCount: unreadCount.value,
      );
    } catch (e) {
      Logger.warning('[NotificationInbox] fetch failed: $e');
      return null;
    }
  }

  Future<int> refreshUnreadCount() async {
    if (!ApiService.hasToken) return unreadCount.value;
    try {
      final response = await ApiService.get(
        Endpoints.notificationsUnreadCount,
      );
      final data = ApiService.unwrap(response);
      final count = data is Map ? data['unreadCount'] : null;
      if (count is num) unreadCount.value = count.toInt();
      return unreadCount.value;
    } catch (e) {
      Logger.warning('[NotificationInbox] unread count failed: $e');
      return unreadCount.value;
    }
  }

  Future<int?> markRead(String id) async {
    if (!ApiService.hasToken) return null;
    try {
      final response = await ApiService.patch(
        Endpoints.notificationRead(id),
      );
      final data = ApiService.unwrap(response);
      final count = data is Map ? data['unreadCount'] : null;
      if (count is num) unreadCount.value = count.toInt();
      return unreadCount.value;
    } catch (e) {
      Logger.warning('[NotificationInbox] mark read failed: $e');
      return null;
    }
  }

  Future<int?> markAllRead() async {
    if (!ApiService.hasToken) return null;
    try {
      final response = await ApiService.patch(
        Endpoints.notificationsReadAll,
      );
      final data = ApiService.unwrap(response);
      final count = data is Map ? data['unreadCount'] : 0;
      unreadCount.value = count is num ? count.toInt() : 0;
      return unreadCount.value;
    } catch (e) {
      Logger.warning('[NotificationInbox] mark all read failed: $e');
      return null;
    }
  }
}
