class Teacher {
  final String id;
  final String teacherCode;
  final String fullName;
  final String email;
  final String phone;
  final String schoolName;
  final String status;
  final String role;
  final int totalStudents;
  final int totalClasses;
  final int totalTasksCreated;
  final String? createdByAdmin;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Teacher({
    required this.id,
    required this.teacherCode,
    required this.fullName,
    required this.email,
    this.phone = '',
    required this.schoolName,
    this.status = 'pending',
    this.role = 'teacher',
    this.totalStudents = 0,
    this.totalClasses = 0,
    this.totalTasksCreated = 0,
    this.createdByAdmin,
    this.createdAt,
    this.updatedAt,
  });

  factory Teacher.fromJson(Map<String, dynamic> json) {
    return Teacher(
      id: json['_id'] ?? json['id'] ?? '',
      teacherCode: json['teacherCode'] ?? '',
      fullName: json['fullName'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'] ?? '',
      schoolName: json['schoolName'] ?? '',
      status: json['status'] ?? 'pending',
      role: json['role'] ?? 'teacher',
      totalStudents: json['totalStudents'] ?? 0,
      totalClasses: json['totalClasses'] ?? 0,
      totalTasksCreated: json['totalTasksCreated'] ?? 0,
      createdByAdmin: json['createdByAdmin'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'teacherCode': teacherCode,
      'fullName': fullName,
      'email': email,
      'phone': phone,
      'schoolName': schoolName,
      'status': status,
      'role': role,
      'totalStudents': totalStudents,
      'totalClasses': totalClasses,
      'totalTasksCreated': totalTasksCreated,
    };
  }

  bool get isPending => status == 'pending';
  bool get isActive => status == 'active';
  bool get isDisabled => status == 'disabled';
}

class TeacherClass {
  final String id;
  final String teacherId;
  final String className;
  final int grade;
  final String classCode;
  final String description;
  final int totalStudents;
  final bool isArchived;
  final DateTime? createdAt;

  TeacherClass({
    required this.id,
    required this.teacherId,
    required this.className,
    required this.grade,
    required this.classCode,
    this.description = '',
    this.totalStudents = 0,
    this.isArchived = false,
    this.createdAt,
  });

  factory TeacherClass.fromJson(Map<String, dynamic> json) {
    return TeacherClass(
      id: json['_id'] ?? json['id'] ?? '',
      teacherId: json['teacherId'] ?? '',
      className: json['className'] ?? '',
      grade: json['grade'] ?? 1,
      classCode: json['classCode'] ?? '',
      description: json['description'] ?? '',
      totalStudents: json['totalStudents'] ?? 0,
      isArchived: json['isArchived'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'teacherId': teacherId,
      'className': className,
      'grade': grade,
      'classCode': classCode,
      'description': description,
      'totalStudents': totalStudents,
    };
  }
}

class ClassStudent {
  final String id;
  final String classId;
  final String childId;
  final DateTime joinedAt;
  final String status;

  ClassStudent({
    required this.id,
    required this.classId,
    required this.childId,
    required this.joinedAt,
    this.status = 'active',
  });

  factory ClassStudent.fromJson(Map<String, dynamic> json) {
    return ClassStudent(
      id: json['_id'] ?? '',
      classId: json['classId'] ?? '',
      childId: json['childId'] ?? '',
      joinedAt: json['joinedAt'] != null ? DateTime.parse(json['joinedAt']) : DateTime.now(),
      status: json['status'] ?? 'active',
    );
  }
}

class StudentInfo {
  final String id;
  final String firstName;
  final String? lastName;
  final String? email;
  final String? avatar;
  final int points;
  final int streak;
  final int standard;
  final String? childLoginCode;
  final String? schoolName;

  StudentInfo({
    required this.id,
    required this.firstName,
    this.lastName,
    this.email,
    this.avatar,
    this.points = 0,
    this.streak = 0,
    this.standard = 1,
    this.childLoginCode,
    this.schoolName,
  });

  factory StudentInfo.fromJson(Map<String, dynamic> json) {
    return StudentInfo(
      id: json['_id'] ?? json['id'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'],
      email: json['email'],
      avatar: json['avatar'],
      points: json['points'] ?? 0,
      streak: json['streak'] ?? 0,
      standard: json['standard'] ?? 1,
      childLoginCode: json['childLoginCode'],
      schoolName: json['schoolName'],
    );
  }
}

class TeacherDashboard {
  final Map<String, dynamic> teacher;
  final int totalClasses;
  final int totalStudents;
  final int activeTasks;
  final int completedTasks;
  final List<TeacherClass> classes;

  TeacherDashboard({
    required this.teacher,
    required this.totalClasses,
    required this.totalStudents,
    required this.activeTasks,
    required this.completedTasks,
    required this.classes,
  });

  factory TeacherDashboard.fromJson(Map<String, dynamic> json) {
    return TeacherDashboard(
      teacher: json['teacher'] ?? {},
      totalClasses: json['totalClasses'] ?? 0,
      totalStudents: json['totalStudents'] ?? 0,
      activeTasks: json['activeTasks'] ?? 0,
      completedTasks: json['completedTasks'] ?? 0,
      classes: (json['classes'] as List?)?.map((e) => TeacherClass.fromJson(e)).toList() ?? [],
    );
  }
}

class LeaderboardEntry {
  final int rank;
  final String childId;
  final String firstName;
  final String? lastName;
  final int points;
  final int streak;
  final int level;
  final int xp;
  final String? avatar;

  LeaderboardEntry({
    required this.rank,
    required this.childId,
    required this.firstName,
    this.lastName,
    this.points = 0,
    this.streak = 0,
    this.level = 1,
    this.xp = 0,
    this.avatar,
  });

  factory LeaderboardEntry.fromJson(Map<String, dynamic> json) {
    return LeaderboardEntry(
      rank: json['rank'] ?? 0,
      childId: json['childId'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'],
      points: json['points'] ?? 0,
      streak: json['streak'] ?? 0,
      level: json['level'] ?? 1,
      xp: json['xp'] ?? 0,
      avatar: json['avatar'],
    );
  }
}
