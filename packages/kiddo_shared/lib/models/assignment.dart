class Assignment {
  final String id;
  final String schoolId;
  final String classId;
  final String className;
  final String classCode;
  final String subjectId;
  final String subjectName;
  final String subjectColor;
  final String teacherId;
  final String teacherName;
  final String title;
  final String description;
  final String instructions;
  final List<AssignmentAttachment> attachments;
  final DateTime dueDate;
  final int estimatedMinutes;
  final String difficulty;
  final int points;
  final List<String> submissionTypes;
  final bool allowLateSubmission;
  final int latePenaltyPercent;
  final int maxAttempts;
  final String status;
  final DateTime? publishedAt;
  final List<AssignmentSubmission> submissions;
  final List<AssignmentRubric> rubric;
  final List<String> tags;

  Assignment({
    required this.id,
    required this.schoolId,
    required this.classId,
    this.className = '',
    this.classCode = '',
    required this.subjectId,
    this.subjectName = '',
    this.subjectColor = '#4CAF50',
    required this.teacherId,
    this.teacherName = '',
    required this.title,
    this.description = '',
    this.instructions = '',
    this.attachments = const [],
    required this.dueDate,
    this.estimatedMinutes = 30,
    this.difficulty = 'medium',
    this.points = 10,
    this.submissionTypes = const ['text'],
    this.allowLateSubmission = true,
    this.latePenaltyPercent = 10,
    this.maxAttempts = 3,
    this.status = 'draft',
    this.publishedAt,
    this.submissions = const [],
    this.rubric = const [],
    this.tags = const [],
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['_id'] ?? json['id'] ?? '',
      schoolId: json['schoolId'] ?? '',
      classId: _extractId(json['classId']),
      className: json['classId'] is Map ? json['classId']['name'] ?? '' : '',
      classCode: json['classId'] is Map ? json['classId']['classCode'] ?? '' : '',
      subjectId: _extractId(json['subjectId']),
      subjectName: json['subjectId'] is Map ? json['subjectId']['name'] ?? '' : '',
      subjectColor: json['subjectId'] is Map ? json['subjectId']['color'] ?? '#4CAF50' : '#4CAF50',
      teacherId: _extractId(json['teacherId']),
      teacherName: json['teacherId'] is Map ? '${json['teacherId']['firstName'] ?? ''} ${json['teacherId']['lastName'] ?? ''}'.trim() : '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      instructions: json['instructions'] ?? '',
      attachments: (json['attachments'] as List? ?? []).map((a) => AssignmentAttachment.fromJson(a)).toList(),
      dueDate: DateTime.parse(json['dueDate']),
      estimatedMinutes: json['estimatedMinutes'] ?? 30,
      difficulty: json['difficulty'] ?? 'medium',
      points: json['points'] ?? 10,
      submissionTypes: List<String>.from(json['submissionTypes'] ?? ['text']),
      allowLateSubmission: json['allowLateSubmission'] ?? true,
      latePenaltyPercent: json['latePenaltyPercent'] ?? 10,
      maxAttempts: json['maxAttempts'] ?? 3,
      status: json['status'] ?? 'draft',
      publishedAt: json['publishedAt'] != null ? DateTime.parse(json['publishedAt']) : null,
      submissions: (json['submissions'] as List? ?? []).map((s) => AssignmentSubmission.fromJson(s)).toList(),
      rubric: (json['rubric'] as List? ?? []).map((r) => AssignmentRubric.fromJson(r)).toList(),
      tags: List<String>.from(json['tags'] ?? []),
    );
  }

  static String _extractId(dynamic value) {
    if (value is String) return value;
    if (value is Map) return value['_id'] ?? value['id'] ?? '';
    return '';
  }

  bool get isOverdue => dueDate.isBefore(DateTime.now()) && status != 'archived';
  bool get isPending => status == 'active' || status == 'published';
  bool get isCompleted => status == 'graded' || status == 'returned';
}

class AssignmentAttachment {
  final String url;
  final String name;
  final String type;
  final int? size;

  AssignmentAttachment({required this.url, required this.name, this.type = '', this.size});

  factory AssignmentAttachment.fromJson(Map<String, dynamic> json) => AssignmentAttachment(
    url: json['url'] ?? '',
    name: json['name'] ?? '',
    type: json['type'] ?? '',
    size: json['size'],
  );
}

class AssignmentSubmission {
  final String studentId;
  final DateTime submittedAt;
  final String content;
  final List<AssignmentAttachment> attachments;
  final int? grade;
  final String feedback;
  final String status;
  final int attemptNumber;

  AssignmentSubmission({
    required this.studentId,
    required this.submittedAt,
    this.content = '',
    this.attachments = const [],
    this.grade,
    this.feedback = '',
    this.status = 'pending',
    this.attemptNumber = 1,
  });

  factory AssignmentSubmission.fromJson(Map<String, dynamic> json) => AssignmentSubmission(
    studentId: Assignment._extractId(json['studentId']),
    submittedAt: DateTime.parse(json['submittedAt']),
    content: json['content'] ?? '',
    attachments: (json['attachments'] as List? ?? []).map((a) => AssignmentAttachment.fromJson(a)).toList(),
    grade: json['grade'],
    feedback: json['feedback'] ?? '',
    status: json['status'] ?? 'pending',
    attemptNumber: json['attemptNumber'] ?? 1,
  );
}

class AssignmentRubric {
  final String criterion;
  final int maxPoints;
  final String description;

  AssignmentRubric({required this.criterion, required this.maxPoints, this.description = ''});

  factory AssignmentRubric.fromJson(Map<String, dynamic> json) => AssignmentRubric(
    criterion: json['criterion'] ?? '',
    maxPoints: json['maxPoints'] ?? 0,
    description: json['description'] ?? '',
  );
}
