class School {
  final String id;
  final String name;
  final String code;
  final SchoolAddress? address;
  final SchoolContact? contact;
  final String logo;
  final String timezone;
  final int academicYearStartMonth;
  final String status;
  final int maxStudents;
  final int maxTeachers;
  final SchoolFeatures features;
  final SchoolSettings settings;

  School({
    required this.id,
    required this.name,
    required this.code,
    this.address,
    this.contact,
    this.logo = '',
    this.timezone = 'Asia/Kolkata',
    this.academicYearStartMonth = 4,
    this.status = 'active',
    this.maxStudents = 10000,
    this.maxTeachers = 500,
    SchoolFeatures? features,
    SchoolSettings? settings,
  })  : features = features ?? SchoolFeatures(),
        settings = settings ?? SchoolSettings();

  factory School.fromJson(Map<String, dynamic> json) {
    return School(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      code: json['code'] ?? '',
      address: json['address'] != null ? SchoolAddress.fromJson(json['address']) : null,
      contact: json['contact'] != null ? SchoolContact.fromJson(json['contact']) : null,
      logo: json['logo'] ?? '',
      timezone: json['timezone'] ?? 'Asia/Kolkata',
      academicYearStartMonth: json['academicYearStartMonth'] ?? 4,
      status: json['status'] ?? 'active',
      maxStudents: json['maxStudents'] ?? 10000,
      maxTeachers: json['maxTeachers'] ?? 500,
      features: json['features'] != null ? SchoolFeatures.fromJson(json['features']) : null,
      settings: json['settings'] != null ? SchoolSettings.fromJson(json['settings']) : null,
    );
  }
}

class SchoolAddress {
  final String street;
  final String city;
  final String state;
  final String zip;
  final String country;

  SchoolAddress({this.street = '', this.city = '', this.state = '', this.zip = '', this.country = 'IN'});

  factory SchoolAddress.fromJson(Map<String, dynamic> json) => SchoolAddress(
    street: json['street'] ?? '',
    city: json['city'] ?? '',
    state: json['state'] ?? '',
    zip: json['zip'] ?? '',
    country: json['country'] ?? 'IN',
  );
}

class SchoolContact {
  final String phone;
  final String email;
  final String website;

  SchoolContact({this.phone = '', this.email = '', this.website = ''});

  factory SchoolContact.fromJson(Map<String, dynamic> json) => SchoolContact(
    phone: json['phone'] ?? '',
    email: json['email'] ?? '',
    website: json['website'] ?? '',
  );
}

class SchoolFeatures {
  final bool attendance;
  final bool assignments;
  final bool announcements;
  final bool messaging;
  final bool reports;

  SchoolFeatures({this.attendance = true, this.assignments = true, this.announcements = true, this.messaging = true, this.reports = true});

  factory SchoolFeatures.fromJson(Map<String, dynamic> json) => SchoolFeatures(
    attendance: json['attendance'] ?? true,
    assignments: json['assignments'] ?? true,
    announcements: json['announcements'] ?? true,
    messaging: json['messaging'] ?? true,
    reports: json['reports'] ?? true,
  );
}

class SchoolSettings {
  final bool allowParentMessaging;
  final bool requireAssignmentApproval;
  final int attendanceGracePeriodMinutes;

  SchoolSettings({this.allowParentMessaging = true, this.requireAssignmentApproval = false, this.attendanceGracePeriodMinutes = 15});

  factory SchoolSettings.fromJson(Map<String, dynamic> json) => SchoolSettings(
    allowParentMessaging: json['allowParentMessaging'] ?? true,
    requireAssignmentApproval: json['requireAssignmentApproval'] ?? false,
    attendanceGracePeriodMinutes: json['attendanceGracePeriodMinutes'] ?? 15,
  );
}

class AcademicYear {
  final String id;
  final String schoolId;
  final String name;
  final DateTime startDate;
  final DateTime endDate;
  final String status;
  final List<AcademicTerm> terms;

  AcademicYear({
    required this.id,
    required this.schoolId,
    required this.name,
    required this.startDate,
    required this.endDate,
    this.status = 'upcoming',
    this.terms = const [],
  });

  factory AcademicYear.fromJson(Map<String, dynamic> json) => AcademicYear(
    id: json['_id'] ?? json['id'] ?? '',
    schoolId: json['schoolId'] ?? '',
    name: json['name'] ?? '',
    startDate: DateTime.parse(json['startDate']),
    endDate: DateTime.parse(json['endDate']),
    status: json['status'] ?? 'upcoming',
    terms: (json['terms'] as List? ?? []).map((t) => AcademicTerm.fromJson(t)).toList(),
  );
}

class AcademicTerm {
  final String name;
  final DateTime startDate;
  final DateTime endDate;

  AcademicTerm({required this.name, required this.startDate, required this.endDate});

  factory AcademicTerm.fromJson(Map<String, dynamic> json) => AcademicTerm(
    name: json['name'] ?? '',
    startDate: DateTime.parse(json['startDate']),
    endDate: DateTime.parse(json['endDate']),
  );
}

class Grade {
  final String id;
  final String schoolId;
  final String name;
  final int level;
  final String description;
  final List<String> sectionIds;

  Grade({required this.id, required this.schoolId, required this.name, required this.level, this.description = '', this.sectionIds = const []});

  factory Grade.fromJson(Map<String, dynamic> json) => Grade(
    id: json['_id'] ?? json['id'] ?? '',
    schoolId: json['schoolId'] ?? '',
    name: json['name'] ?? '',
    level: json['level'] ?? 1,
    description: json['description'] ?? '',
    sectionIds: List<String>.from(json['sectionIds'] ?? []),
  );
}

class Section {
  final String id;
  final String schoolId;
  final String gradeId;
  final String name;
  final int capacity;
  final int currentStrength;
  final String? classTeacherId;

  Section({required this.id, required this.schoolId, required this.gradeId, required this.name, this.capacity = 40, this.currentStrength = 0, this.classTeacherId});

  factory Section.fromJson(Map<String, dynamic> json) => Section(
    id: json['_id'] ?? json['id'] ?? '',
    schoolId: json['schoolId'] ?? '',
    gradeId: json['gradeId'] ?? '',
    name: json['name'] ?? '',
    capacity: json['capacity'] ?? 40,
    currentStrength: json['currentStrength'] ?? 0,
    classTeacherId: json['classTeacherId'],
  );
}

class Subject {
  final String id;
  final String schoolId;
  final String name;
  final String code;
  final String description;
  final String color;
  final String icon;

  Subject({required this.id, required this.schoolId, required this.name, required this.code, this.description = '', this.color = '#4CAF50', this.icon = '📚'});

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
    id: json['_id'] ?? json['id'] ?? '',
    schoolId: json['schoolId'] ?? '',
    name: json['name'] ?? '',
    code: json['code'] ?? '',
    description: json['description'] ?? '',
    color: json['color'] ?? '#4CAF50',
    icon: json['icon'] ?? '📚',
  );
}
