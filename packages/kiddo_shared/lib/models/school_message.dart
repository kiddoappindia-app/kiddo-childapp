class SchoolMessage {
  final String id;
  final String schoolId;
  final String senderId;
  final String senderName;
  final String senderAvatar;
  final String receiverId;
  final String receiverName;
  final String? studentId;
  final String? classId;
  final String? subjectId;
  final String? assignmentId;
  final String content;
  final List<MessageAttachment> attachments;
  final String type;
  final bool isRead;
  final DateTime? readAt;
  final DateTime createdAt;

  SchoolMessage({
    required this.id,
    required this.schoolId,
    required this.senderId,
    this.senderName = '',
    this.senderAvatar = '',
    required this.receiverId,
    this.receiverName = '',
    this.studentId,
    this.classId,
    this.subjectId,
    this.assignmentId,
    required this.content,
    this.attachments = const [],
    this.type = 'text',
    this.isRead = false,
    this.readAt,
    required this.createdAt,
  });

  factory SchoolMessage.fromJson(Map<String, dynamic> json) {
    final sender = json['senderId'] is Map ? json['senderId'] : null;
    final receiver = json['receiverId'] is Map ? json['receiverId'] : null;
    return SchoolMessage(
      id: json['_id'] ?? json['id'] ?? '',
      schoolId: json['schoolId'] ?? '',
      senderId: json['senderId'] is String ? json['senderId'] : json['senderId']?['_id'] ?? '',
      senderName: sender != null ? '${sender['firstName'] ?? ''} ${sender['lastName'] ?? ''}'.trim() : '',
      senderAvatar: sender?['avatar'] ?? '',
      receiverId: json['receiverId'] is String ? json['receiverId'] : json['receiverId']?['_id'] ?? '',
      receiverName: receiver != null ? '${receiver['firstName'] ?? ''} ${receiver['lastName'] ?? ''}'.trim() : '',
      studentId: json['studentId'],
      classId: json['classId'],
      subjectId: json['subjectId'],
      assignmentId: json['assignmentId'],
      content: json['content'] ?? '',
      attachments: (json['attachments'] as List? ?? []).map((a) => MessageAttachment.fromJson(a)).toList(),
      type: json['type'] ?? 'text',
      isRead: json['isRead'] ?? false,
      readAt: json['readAt'] != null ? DateTime.parse(json['readAt']) : null,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class MessageAttachment {
  final String url;
  final String name;
  final String type;

  MessageAttachment({required this.url, required this.name, this.type = ''});

  factory MessageAttachment.fromJson(Map<String, dynamic> json) => MessageAttachment(
    url: json['url'] ?? '',
    name: json['name'] ?? '',
    type: json['type'] ?? '',
  );
}

class MessageConversation {
  final String userId;
  final String userName;
  final String userAvatar;
  final SchoolMessage lastMessage;
  final int unreadCount;

  MessageConversation({
    required this.userId,
    this.userName = '',
    this.userAvatar = '',
    required this.lastMessage,
    this.unreadCount = 0,
  });

  factory MessageConversation.fromJson(Map<String, dynamic> json) => MessageConversation(
    userId: json['_id'] ?? '',
    userName: json['_id'] is Map ? '${json['_id']['firstName'] ?? ''} ${json['_id']['lastName'] ?? ''}'.trim() : '',
    userAvatar: json['_id'] is Map ? json['_id']['avatar'] ?? '' : '',
    lastMessage: SchoolMessage.fromJson(json['lastMessage']),
    unreadCount: json['unreadCount'] ?? 0,
  );
}
