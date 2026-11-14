class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    this.body = '',
    this.data = const {},
    this.readAt,
    required this.createdAt,
  });

  final String id;
  final String category;
  final String title;
  final String body;
  final Map<String, dynamic> data;
  final DateTime? readAt;
  final DateTime createdAt;

  bool get isRead => readAt != null;

  String? get deepLink {
    final value = data['deep_link'];
    return value is String && value.trim().isNotEmpty ? value : null;
  }

  AppNotification copyWith({DateTime? readAt}) => AppNotification(
    id: id,
    category: category,
    title: title,
    body: body,
    data: data,
    readAt: readAt ?? this.readAt,
    createdAt: createdAt,
  );

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    final created = DateTime.tryParse('${json['createdAt'] ?? ''}');
    return AppNotification(
      id: '${json['id'] ?? ''}',
      category: '${json['category'] ?? 'system'}',
      title: '${json['title'] ?? ''}',
      body: '${json['body'] ?? ''}',
      data: rawData is Map
          ? Map<String, dynamic>.from(rawData)
          : const <String, dynamic>{},
      readAt: DateTime.tryParse('${json['readAt'] ?? ''}'),
      createdAt:
          created ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }
}

class NotificationPage {
  const NotificationPage({
    required this.items,
    this.nextCursor,
    this.unreadCount = 0,
  });

  final List<AppNotification> items;
  final String? nextCursor;
  final int unreadCount;
}
