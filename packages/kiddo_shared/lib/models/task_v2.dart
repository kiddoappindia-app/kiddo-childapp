import 'task_status.dart';

class TaskV2 {
  final String id;
  final String familyId;
  final String createdBy;
  final String assignedTo;
  final String? templateId;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String difficulty;
  final int estimatedMinutes;
  final int actualMinutes;
  final int points;
  final int basePoints;
  final String status;
  final List<String> proofRequired;
  final bool _explicitRequiresPhoto;
  final bool parentApproval;
  final bool teacherApproval;
  final DateTime? dueDate;
  final DateTime? startDate;
  final DateTime? expiryDate;
  final DateTime? completedAt;
  final DateTime? approvedAt;
  final DateTime? rejectedAt;
  final String? rejectionReason;
  final String? proofUrl;
  final String skillTag;
  final bool isRecurring;
  final String recurrenceType;
  final Map<String, dynamic>? recurrenceConfig;
  final bool autoCreate;
  final bool autoArchive;
  final bool autoReschedule;
  final bool autoSkip;
  final bool autoExpire;
  final int order;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Phase 6 — Source fields
  final String source; // 'home' or 'school'
  final String? schoolId;
  final String? classId;
  final String? subjectId;
  final String? subjectName;
  final String? subjectColor;
  final String? subjectIcon;
  final String? assignmentId;
  final String? teacherName;

  TaskV2({
    required this.id,
    required this.familyId,
    required this.createdBy,
    required this.assignedTo,
    this.templateId,
    required this.title,
    this.description = '',
    this.category = 'General',
    this.priority = 'medium',
    this.difficulty = 'medium',
    this.estimatedMinutes = 15,
    this.actualMinutes = 0,
    required this.points,
    required this.basePoints,
    this.status = 'todo',
    this.proofRequired = const [],
    bool requiresPhoto = false,
    this.parentApproval = false,
    this.teacherApproval = false,
    this.dueDate,
    this.startDate,
    this.expiryDate,
    this.completedAt,
    this.approvedAt,
    this.rejectedAt,
    this.rejectionReason,
    this.proofUrl,
    this.skillTag = '',
    this.isRecurring = false,
    this.recurrenceType = 'none',
    this.recurrenceConfig,
    this.autoCreate = true,
    this.autoArchive = false,
    this.autoReschedule = false,
    this.autoSkip = false,
    this.autoExpire = true,
    this.order = 0,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
    this.source = 'home',
    this.schoolId,
    this.classId,
    this.subjectId,
    this.subjectName,
    this.subjectColor,
    this.subjectIcon,
    this.assignmentId,
    this.teacherName,
  }) : _explicitRequiresPhoto = requiresPhoto;

  static List<String> _proofList(dynamic value) {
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

  static DateTime? _parseDate(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  static DateTime _parseRequiredDate(dynamic value) =>
      _parseDate(value) ?? DateTime.now();

  factory TaskV2.fromJson(Map<String, dynamic> json) {
    return TaskV2(
      id: json['_id'] ?? json['id'] ?? '',
      familyId: json['familyId'] ?? '',
      createdBy: json['createdBy'] ?? '',
      assignedTo: json['assignedTo'] ?? '',
      templateId: json['templateId'],
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'General',
      priority: json['priority'] ?? 'medium',
      difficulty: json['difficulty'] ?? 'medium',
      estimatedMinutes: json['estimatedMinutes'] ?? 15,
      actualMinutes: json['actualMinutes'] ?? 0,
      points: json['points'] ?? 0,
      basePoints: json['basePoints'] ?? 0,
      status: json['status'] ?? 'todo',
      proofRequired: _proofList(json['proofRequired']),
      requiresPhoto: json['requiresPhoto'] == true,
      parentApproval: json['parentApproval'] ?? false,
      teacherApproval: json['teacherApproval'] ?? false,
      dueDate: _parseDate(json['dueDate']),
      startDate: _parseDate(json['startDate']),
      expiryDate: _parseDate(json['expiryDate']),
      completedAt: _parseDate(json['completedAt']),
      approvedAt: _parseDate(json['approvedAt']),
      rejectedAt: _parseDate(json['rejectedAt']),
      rejectionReason: json['rejectionReason'],
      proofUrl: json['proofUrl'],
      skillTag: json['skillTag'] ?? '',
      isRecurring: json['isRecurring'] ?? false,
      recurrenceType: json['recurrenceType'] ?? 'none',
      recurrenceConfig: json['recurrenceConfig'],
      autoCreate: json['autoCreate'] ?? true,
      autoArchive: json['autoArchive'] ?? false,
      autoReschedule: json['autoReschedule'] ?? false,
      autoSkip: json['autoSkip'] ?? false,
      autoExpire: json['autoExpire'] ?? true,
      order: json['order'] ?? 0,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: _parseRequiredDate(json['createdAt']),
      updatedAt: _parseRequiredDate(json['updatedAt']),
      source: json['source'] ?? 'home',
      schoolId: json['schoolId'],
      classId: json['classId'],
      subjectId: json['subjectId'],
      subjectName: json['subjectName'],
      subjectColor: json['subjectColor'],
      subjectIcon: json['subjectIcon'],
      assignmentId: json['assignmentId'],
      teacherName: json['teacherName'],
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'familyId': familyId,
    'createdBy': createdBy,
    'assignedTo': assignedTo,
    'templateId': templateId,
    'title': title,
    'description': description,
    'category': category,
    'priority': priority,
    'difficulty': difficulty,
    'estimatedMinutes': estimatedMinutes,
    'actualMinutes': actualMinutes,
    'points': points,
    'basePoints': basePoints,
    'status': status,
    'proofRequired': proofRequired,
    'requiresPhoto': requiresPhoto,
    'parentApproval': parentApproval,
    'teacherApproval': teacherApproval,
    'dueDate': dueDate?.toIso8601String(),
    'startDate': startDate?.toIso8601String(),
    'expiryDate': expiryDate?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'approvedAt': approvedAt?.toIso8601String(),
    'rejectedAt': rejectedAt?.toIso8601String(),
    'rejectionReason': rejectionReason,
    'proofUrl': proofUrl,
    'skillTag': skillTag,
    'isRecurring': isRecurring,
    'recurrenceType': recurrenceType,
    'recurrenceConfig': recurrenceConfig,
    'autoCreate': autoCreate,
    'autoArchive': autoArchive,
    'autoReschedule': autoReschedule,
    'autoSkip': autoSkip,
    'autoExpire': autoExpire,
    'order': order,
    'tags': tags,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'source': source,
    'schoolId': schoolId,
    'classId': classId,
    'subjectId': subjectId,
    'subjectName': subjectName,
    'subjectColor': subjectColor,
    'subjectIcon': subjectIcon,
    'assignmentId': assignmentId,
    'teacherName': teacherName,
  };

  /// True when the backend requires a photo, either through the legacy
  /// boolean flag or the canonical `proofRequired` array.
  bool get requiresPhoto =>
      _explicitRequiresPhoto || proofRequired.contains('photo');

  /// Submitted or approved (kept for existing "finished" UI checks).
  bool get isCompleted => isReview || isDone;

  /// Child submitted and waiting for approval (raw `completed`).
  bool get isReview => TaskStatusGroups.isReview(status);

  /// Fully approved and rewarded (raw `approved`).
  bool get isDone => TaskStatusGroups.isDone(status);

  /// Active / Pending (draft, scheduled, todo, in_progress, rejected).
  bool get isActive => TaskStatusGroups.isActive(status);
  bool get isPending => isActive;
  bool get isArchived => TaskStatusGroups.isArchived(status);

  String get statusLabel => TaskStatusGroups.labelOf(status);

  bool get isOverdue => dueDate != null && dueDate!.isBefore(DateTime.now()) && !isCompleted;
  bool get needsApproval => parentApproval || teacherApproval;
  bool get isHome => source == 'home';
  bool get isSchool => source == 'school';

  String get priorityLabel {
    switch (priority) {
      case 'low': return 'Low';
      case 'medium': return 'Medium';
      case 'high': return 'High';
      case 'urgent': return 'Urgent';
      default: return 'Medium';
    }
  }

  String get difficultyLabel {
    switch (difficulty) {
      case 'easy': return 'Easy';
      case 'medium': return 'Medium';
      case 'hard': return 'Hard';
      case 'expert': return 'Expert';
      default: return 'Medium';
    }
  }
}

class TaskTemplateV2 {
  final String id;
  final String familyId;
  final String createdBy;
  final String title;
  final String description;
  final String category;
  final String priority;
  final String difficulty;
  final int estimatedMinutes;
  final int basePoints;
  final List<String> proofRequired;
  final bool parentApproval;
  final bool teacherApproval;
  final bool isRecurring;
  final String recurrenceType;
  final Map<String, dynamic>? recurrenceConfig;
  final String skillTag;
  final List<String> tags;
  final int usageCount;
  final bool isPublic;
  final DateTime createdAt;

  TaskTemplateV2({
    required this.id,
    required this.familyId,
    required this.createdBy,
    required this.title,
    this.description = '',
    this.category = 'General',
    this.priority = 'medium',
    this.difficulty = 'medium',
    this.estimatedMinutes = 15,
    required this.basePoints,
    this.proofRequired = const [],
    this.parentApproval = false,
    this.teacherApproval = false,
    this.isRecurring = false,
    this.recurrenceType = 'none',
    this.recurrenceConfig,
    this.skillTag = '',
    this.tags = const [],
    this.usageCount = 0,
    this.isPublic = false,
    required this.createdAt,
  });

  factory TaskTemplateV2.fromJson(Map<String, dynamic> json) {
    return TaskTemplateV2(
      id: json['_id'] ?? json['id'] ?? '',
      familyId: json['familyId'] ?? '',
      createdBy: json['createdBy'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'General',
      priority: json['priority'] ?? 'medium',
      difficulty: json['difficulty'] ?? 'medium',
      estimatedMinutes: json['estimatedMinutes'] ?? 15,
      basePoints: json['basePoints'] ?? 0,
      proofRequired: List<String>.from(json['proofRequired'] ?? []),
      parentApproval: json['parentApproval'] ?? false,
      teacherApproval: json['teacherApproval'] ?? false,
      isRecurring: json['isRecurring'] ?? false,
      recurrenceType: json['recurrenceType'] ?? 'none',
      recurrenceConfig: json['recurrenceConfig'],
      skillTag: json['skillTag'] ?? '',
      tags: List<String>.from(json['tags'] ?? []),
      usageCount: json['usageCount'] ?? 0,
      isPublic: json['isPublic'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'familyId': familyId,
    'createdBy': createdBy,
    'title': title,
    'description': description,
    'category': category,
    'priority': priority,
    'difficulty': difficulty,
    'estimatedMinutes': estimatedMinutes,
    'basePoints': basePoints,
    'proofRequired': proofRequired,
    'parentApproval': parentApproval,
    'teacherApproval': teacherApproval,
    'isRecurring': isRecurring,
    'recurrenceType': recurrenceType,
    'recurrenceConfig': recurrenceConfig,
    'skillTag': skillTag,
    'tags': tags,
    'usageCount': usageCount,
    'isPublic': isPublic,
    'createdAt': createdAt.toIso8601String(),
  };
}
