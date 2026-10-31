import 'task_status.dart';

class Task {
  final String id;
  final String? assignedTo;
  final String title;
  final String description;
  final String category;
  final int points;
  String status; // todo, in_progress, completed, approved
  final DateTime? dueDate;
  final DateTime? createdAt;
  final DateTime? completedAt;
  final DateTime? approvedAt;
  final int rewardUnlockThreshold;
  final bool _explicitRequiresPhoto;

  /// Raw backend proof requirements (e.g. `photo`, `video`, `voice`).
  final List<String> proofRequired;
  final String? proofUrl;
  final String? skillTag;
  final bool isRecurring;
  final String recurrenceInterval;

  Task({
    required this.id,
    this.assignedTo,
    required this.title,
    required this.description,
    required this.category,
    required this.points,
    required this.status,
    this.dueDate,
    this.createdAt,
    this.completedAt,
    this.approvedAt,
    this.rewardUnlockThreshold = 0,
    bool requiresPhoto = false,
    this.proofRequired = const [],
    this.proofUrl,
    this.skillTag,
    this.isRecurring = false,
    this.recurrenceInterval = 'daily',
  }) : _explicitRequiresPhoto = requiresPhoto;

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static List<String> _stringList(dynamic value) {
    if (value is List) {
      return value
          .where((item) => item != null && item.toString().trim().isNotEmpty)
          .map((item) => item.toString().trim().toLowerCase())
          .toList();
    }
    if (value is String && value.trim().isNotEmpty) {
      return [value.trim().toLowerCase()];
    }
    return const [];
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    String? assignedId;
    if (json['assignedTo'] != null) {
      if (json['assignedTo'] is Map) {
        assignedId = json['assignedTo']['_id'] ?? json['assignedTo']['id'];
      } else {
        assignedId = json['assignedTo'].toString();
      }
    }

    final proofRequired = _stringList(json['proofRequired']);

    return Task(
      id: json['_id'] ?? json['id'] ?? '',
      assignedTo: assignedId,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'General',
      points: json['points'] is int ? json['points'] : (int.tryParse(json['points'].toString()) ?? 0),
      status: json['status'] ?? 'todo',
      dueDate: _parseDate(json['dueDate']),
      createdAt: _parseDate(json['createdAt']),
      completedAt: _parseDate(json['completedAt']),
      approvedAt: _parseDate(json['approvedAt']),
      rewardUnlockThreshold: json['rewardUnlockThreshold'] ?? 0,
      requiresPhoto: json['requiresPhoto'] == true || proofRequired.contains('photo'),
      proofRequired: proofRequired,
      proofUrl: json['proofUrl'],
      skillTag: json['skillTag'],
      isRecurring: json['isRecurring'] ?? false,
      recurrenceInterval: json['recurrenceInterval'] ?? 'daily',
    );
  }

  /// True when the backend requires a photo, either through the legacy
  /// boolean flag or the canonical `proofRequired` array.
  bool get requiresPhoto =>
      _explicitRequiresPhoto || proofRequired.contains('photo');

  /// Active / Pending (draft, scheduled, todo, in_progress, rejected).
  bool get isActive => TaskStatusGroups.isActive(status);
  bool get isPending => isActive;

  /// Child submitted and waiting for a parent/teacher (raw `completed`).
  bool get isReview => TaskStatusGroups.isReview(status);
  bool get isAwaitingReview => isReview;

  /// Submitted or approved. Matches [TaskV2.isCompleted] so "finished" checks
  /// mean the same thing on both task models.
  bool get isCompleted => isReview || isDone;

  /// Approved; the reward has been granted.
  bool get isDone => TaskStatusGroups.isDone(status);
  bool get isApproved => isDone;

  bool get isArchived => TaskStatusGroups.isArchived(status);

  String get statusLabel => TaskStatusGroups.labelOf(status);
}
