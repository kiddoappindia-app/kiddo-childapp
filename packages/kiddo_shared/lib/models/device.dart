class DeviceInfo {
  final String id;
  final String childId;
  final String familyId;
  final String deviceId;
  final String name;
  final String platform;
  final String osVersion;
  final String appVersion;
  final bool isOnline;
  final DateTime? lastActiveAt;
  final DateTime? lastSyncAt;
  final bool isActive;
  final bool isPrimary;

  DeviceInfo({
    required this.id,
    required this.childId,
    required this.familyId,
    required this.deviceId,
    required this.name,
    required this.platform,
    this.osVersion = '',
    this.appVersion = '',
    this.isOnline = false,
    this.lastActiveAt,
    this.lastSyncAt,
    this.isActive = true,
    this.isPrimary = false,
  });

  factory DeviceInfo.fromJson(Map<String, dynamic> json) {
    return DeviceInfo(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      familyId: json['familyId'] ?? '',
      deviceId: json['deviceId'] ?? '',
      name: json['name'] ?? '',
      platform: json['platform'] ?? 'android',
      osVersion: json['osVersion'] ?? '',
      appVersion: json['appVersion'] ?? '',
      isOnline: json['isOnline'] ?? false,
      lastActiveAt: json['lastActiveAt'] != null
          ? DateTime.parse(json['lastActiveAt'])
          : null,
      lastSyncAt: json['lastSyncAt'] != null
          ? DateTime.parse(json['lastSyncAt'])
          : null,
      isActive: json['isActive'] ?? true,
      isPrimary: json['isPrimary'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'deviceId': deviceId,
      'name': name,
      'platform': platform,
      'osVersion': osVersion,
      'appVersion': appVersion,
    };
  }

  String get platformIcon {
    switch (platform) {
      case 'android':
        return 'phone_android';
      case 'ios':
        return 'phone_iphone';
      case 'web':
        return 'web';
      default:
        return 'devices';
    }
  }

  String get lastActiveDisplay {
    if (lastActiveAt == null) return 'Never';
    final diff = DateTime.now().difference(lastActiveAt!);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}
