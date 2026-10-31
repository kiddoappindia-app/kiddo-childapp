class Announcement {
  final String id;
  final String schoolId;
  final String teacherId;
  final String teacherName;
  final String? classId;
  final String className;
  final String title;
  final String content;
  final String type;
  final String priority;
  final List<String> targetAudience;
  final List<AnnouncementAttachment> attachments;
  final bool requiresAcknowledgement;
  final List<AnnouncementAcknowledgement> acknowledgements;
  final DateTime publishAt;
  final DateTime? expiresAt;
  final bool isPublished;
  final int viewCount;

  Announcement({
    required this.id,
    required this.schoolId,
    required this.teacherId,
    this.teacherName = '',
    this.classId,
    this.className = '',
    required this.title,
    required this.content,
    this.type = 'general',
    this.priority = 'normal',
    this.targetAudience = const ['all'],
    this.attachments = const [],
    this.requiresAcknowledgement = false,
    this.acknowledgements = const [],
    required this.publishAt,
    this.expiresAt,
    this.isPublished = true,
    this.viewCount = 0,
  });

  factory Announcement.fromJson(Map<String, dynamic> json) {
    return Announcement(
      id: json['_id'] ?? json['id'] ?? '',
      schoolId: json['schoolId'] ?? '',
      teacherId: json['teacherId'] is String ? json['teacherId'] : json['teacherId']?['_id'] ?? '',
      teacherName: json['teacherId'] is Map ? '${json['teacherId']['firstName'] ?? ''} ${json['teacherId']['lastName'] ?? ''}'.trim() : '',
      classId: json['classId'],
      className: json['className'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      type: json['type'] ?? 'general',
      priority: json['priority'] ?? 'normal',
      targetAudience: List<String>.from(json['targetAudience'] ?? ['all']),
      attachments: (json['attachments'] as List? ?? []).map((a) => AnnouncementAttachment.fromJson(a)).toList(),
      requiresAcknowledgement: json['requiresAcknowledgement'] ?? false,
      acknowledgements: (json['acknowledgements'] as List? ?? []).map((a) => AnnouncementAcknowledgement.fromJson(a)).toList(),
      publishAt: DateTime.parse(json['publishAt'] ?? json['createdAt']),
      expiresAt: json['expiresAt'] != null ? DateTime.parse(json['expiresAt']) : null,
      isPublished: json['isPublished'] ?? true,
      viewCount: json['viewCount'] ?? 0,
    );
  }

  String get typeEmoji {
    switch (type) {
      case 'homework_reminder': return '📝';
      case 'exam_notice': return '📋';
      case 'school_event': return '🎉';
      case 'holiday': return '🏖️';
      case 'urgent': return '🚨';
      default: return '📢';
    }
  }
}

class AnnouncementAttachment {
  final String url;
  final String name;
  final String type;

  AnnouncementAttachment({required this.url, required this.name, this.type = ''});

  factory AnnouncementAttachment.fromJson(Map<String, dynamic> json) => AnnouncementAttachment(
    url: json['url'] ?? '',
    name: json['name'] ?? '',
    type: json['type'] ?? '',
  );
}

class AnnouncementAcknowledgement {
  final String userId;
  final DateTime acknowledgedAt;

  AnnouncementAcknowledgement({required this.userId, required this.acknowledgedAt});

  factory AnnouncementAcknowledgement.fromJson(Map<String, dynamic> json) => AnnouncementAcknowledgement(
    userId: json['userId'] ?? '',
    acknowledgedAt: DateTime.parse(json['acknowledgedAt']),
  );
}
