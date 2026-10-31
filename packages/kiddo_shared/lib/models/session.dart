class UserSession {
  final String id;
  final String userId;
  final String? deviceId;
  final String? platform;
  final String? ip;
  final String? userAgent;
  final bool isActive;
  final DateTime? lastActiveAt;
  final DateTime createdAt;

  UserSession({
    required this.id,
    required this.userId,
    this.deviceId,
    this.platform,
    this.ip,
    this.userAgent,
    this.isActive = true,
    this.lastActiveAt,
    required this.createdAt,
  });

  factory UserSession.fromJson(Map<String, dynamic> json) {
    return UserSession(
      id: json['_id'] ?? json['id'] ?? '',
      userId: json['userId'] ?? '',
      deviceId: json['deviceId'],
      platform: json['platform'],
      ip: json['ip'],
      userAgent: json['userAgent'],
      isActive: json['isActive'] ?? true,
      lastActiveAt: json['lastActiveAt'] != null
          ? DateTime.parse(json['lastActiveAt'])
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  String get platformDisplay {
    switch (platform) {
      case 'android':
        return 'Android';
      case 'ios':
        return 'iOS';
      case 'web':
        return 'Web';
      default:
        return 'Unknown';
      }
  }

  String get deviceDisplay {
    if (userAgent != null && userAgent!.contains('/')) {
      return userAgent!.split('/').first;
    }
    return platformDisplay;
  }

  String get lastActiveDisplay {
    if (lastActiveAt == null) return 'Never';
    final diff = DateTime.now().difference(lastActiveAt!);
    if (diff.inMinutes < 1) return 'Active now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
