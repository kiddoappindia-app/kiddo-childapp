class AttendanceRecord {
  final String id;
  final String schoolId;
  final String classId;
  final String className;
  final String teacherId;
  final DateTime date;
  final List<AttendanceEntry> records;
  final int totalPresent;
  final int totalLate;
  final int totalAbsent;
  final int totalExcused;
  final String status;

  AttendanceRecord({
    required this.id,
    required this.schoolId,
    required this.classId,
    this.className = '',
    required this.teacherId,
    required this.date,
    this.records = const [],
    this.totalPresent = 0,
    this.totalLate = 0,
    this.totalAbsent = 0,
    this.totalExcused = 0,
    this.status = 'draft',
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) => AttendanceRecord(
    id: json['_id'] ?? json['id'] ?? '',
    schoolId: json['schoolId'] ?? '',
    classId: json['classId'] ?? '',
    className: json['className'] ?? '',
    teacherId: json['teacherId'] ?? '',
    date: DateTime.parse(json['date']),
    records: (json['records'] as List? ?? []).map((r) => AttendanceEntry.fromJson(r)).toList(),
    totalPresent: json['totalPresent'] ?? 0,
    totalLate: json['totalLate'] ?? 0,
    totalAbsent: json['totalAbsent'] ?? 0,
    totalExcused: json['totalExcused'] ?? 0,
    status: json['status'] ?? 'draft',
  );

  double get attendanceRate {
    final total = totalPresent + totalLate + totalAbsent + totalExcused;
    return total > 0 ? (totalPresent / total) * 100 : 0;
  }
}

class AttendanceEntry {
  final String studentId;
  final String studentName;
  final String studentAvatar;
  final String status;
  final int minutesLate;
  final String note;

  AttendanceEntry({
    required this.studentId,
    this.studentName = '',
    this.studentAvatar = '',
    required this.status,
    this.minutesLate = 0,
    this.note = '',
  });

  factory AttendanceEntry.fromJson(Map<String, dynamic> json) => AttendanceEntry(
    studentId: json['studentId'] is String ? json['studentId'] : json['studentId']?['_id'] ?? '',
    studentName: json['studentId'] is Map ? '${json['studentId']['firstName'] ?? ''} ${json['studentId']['lastName'] ?? ''}'.trim() : '',
    studentAvatar: json['studentId'] is Map ? json['studentId']['avatar'] ?? '' : '',
    status: json['status'] ?? 'absent',
    minutesLate: json['minutesLate'] ?? 0,
    note: json['note'] ?? '',
  );
}

class StudentAttendanceHistory {
  final DateTime date;
  final String status;
  final int minutesLate;

  StudentAttendanceHistory({required this.date, required this.status, this.minutesLate = 0});

  factory StudentAttendanceHistory.fromJson(Map<String, dynamic> json) => StudentAttendanceHistory(
    date: DateTime.parse(json['date']),
    status: json['status'] ?? 'absent',
    minutesLate: json['minutesLate'] ?? 0,
  );
}
