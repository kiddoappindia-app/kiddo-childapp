import 'child_permissions.dart';

class User {
  final String id;
  final String role;
  final String? familyId;
  final String firstName;
  final String? lastName;
  final String? email;
  final String? username;
  final String? childLoginCode;
  final String? avatar;
  final String? school;
  final String? schoolName;
  final String? teacherId;
  final String? classId;
  final int standard;
  final int points;
  final int streak;
  final int xp;
  final int level;
  final SkillXP skillXP;
  final DateTime? lastScrollAt;
  final int? chessWins;
  final int? chessGamesPlayed;
  final int? memoryWins;
  final int? memoryGamesPlayed;
  final int? mathWins;
  final int? mathGamesPlayed;
  final int? patternWins;
  final int? patternGamesPlayed;
  final int? puzzleWins;
  final int? puzzleGamesPlayed;
  final bool isActive;
  final String? gender;
  final UserSettings settings;
  final List<ObtainedReward> obtainedRewards;
  final List<String> inventory;
  final EquippedItems equipped;
  // Child-specific
  final int? age;
  final DateTime? birthday;
  final ChildPermissions? permissions;
  final bool? loginDisabled;

  User({
    required this.id,
    required this.role,
    this.familyId,
    required this.firstName,
    this.lastName,
    this.email,
    this.username,
    this.childLoginCode,
    this.avatar,
    this.school,
    this.schoolName,
    this.teacherId,
    this.classId,
    this.standard = 1,
    this.points = 0,
    this.streak = 0,
    this.xp = 0,
    this.level = 1,
    this.skillXP = const SkillXP(),
    this.lastScrollAt,
    this.chessWins,
    this.chessGamesPlayed,
    this.memoryWins,
    this.memoryGamesPlayed,
    this.mathWins,
    this.mathGamesPlayed,
    this.patternWins,
    this.patternGamesPlayed,
    this.puzzleWins,
    this.puzzleGamesPlayed,
    this.isActive = true,
    this.gender,
    UserSettings? settings,
    this.obtainedRewards = const [],
    this.inventory = const [],
    EquippedItems? equipped,
    this.age,
    this.birthday,
    this.permissions,
    this.loginDisabled,
  }) : settings = settings ?? UserSettings(),
       equipped = equipped ?? EquippedItems();

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['_id'] ?? json['id'] ?? '',
      role: json['role'] ?? '',
      familyId: json['familyId'],
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'],
      email: json['email'],
      username: json['username'],
      childLoginCode: json['childLoginCode'],
      avatar: json['avatar'],
      school: json['school'],
      schoolName: json['schoolName'],
      teacherId: json['teacherId'],
      classId: json['classId'],
      standard: json['standard'] ?? 1,
      points: json['points'] ?? 0,
      streak: json['streak'] ?? 0,
      xp: json['xp'] ?? 0,
      level: json['level'] ?? 1,
      skillXP: json['skillXP'] != null ? SkillXP.fromJson(json['skillXP']) : const SkillXP(),
      lastScrollAt: json['lastScrollAt'] != null ? DateTime.parse(json['lastScrollAt']) : null,
      chessWins: json['chessWins'],
      chessGamesPlayed: json['chessGamesPlayed'],
      memoryWins: json['memoryWins'],
      memoryGamesPlayed: json['memoryGamesPlayed'],
      mathWins: json['mathWins'],
      mathGamesPlayed: json['mathGamesPlayed'],
      patternWins: json['patternWins'],
      patternGamesPlayed: json['patternGamesPlayed'],
      puzzleWins: json['puzzleWins'],
      puzzleGamesPlayed: json['puzzleGamesPlayed'],
      isActive: json['isActive'] ?? true,
      gender: json['gender'],
      settings: json['settings'] != null ? UserSettings.fromJson(json['settings']) : UserSettings(),
      inventory: json['inventory'] != null 
          ? List<String>.from(json['inventory'].map((i) => i is Map ? (i['_id'] ?? i['id'] ?? '') : i.toString()))
          : [],
      obtainedRewards: json['obtainedRewards'] != null
          ? (json['obtainedRewards'] as List).map((r) => ObtainedReward.fromJson(r)).toList()
          : [],
      equipped: json['equipped'] != null 
          ? EquippedItems.fromJson(json['equipped']) 
          : EquippedItems(),
      age: json['age'],
      birthday: json['birthday'] != null ? DateTime.parse(json['birthday']) : null,
      permissions: json['permissions'] != null ? ChildPermissions.fromJson(json['permissions']) : null,
      loginDisabled: json['loginDisabled'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'role': role,
      'familyId': familyId,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'username': username,
      'childLoginCode': childLoginCode,
      'avatar': avatar,
      'school': school,
      'schoolName': schoolName,
      'teacherId': teacherId,
      'classId': classId,
      'standard': standard,
      'points': points,
      'streak': streak,
      'xp': xp,
      'level': level,
      'skillXP': skillXP.toJson(),
      'lastScrollAt': lastScrollAt?.toIso8601String(),
      'chessWins': chessWins,
      'chessGamesPlayed': chessGamesPlayed,
      'memoryWins': memoryWins,
      'memoryGamesPlayed': memoryGamesPlayed,
      'mathWins': mathWins,
      'mathGamesPlayed': mathGamesPlayed,
      'patternWins': patternWins,
      'patternGamesPlayed': patternGamesPlayed,
      'puzzleWins': puzzleWins,
      'puzzleGamesPlayed': puzzleGamesPlayed,
      'isActive': isActive,
      'gender': gender,
      'settings': settings.toJson(),
      'obtainedRewards': obtainedRewards.map((r) => r.toJson()).toList(),
      'inventory': inventory,
      'equipped': equipped.toJson(),
      'age': age,
      'birthday': birthday?.toIso8601String(),
      'permissions': permissions?.toJson(),
      'loginDisabled': loginDisabled,
    };
  }

  bool get isParent => role == 'parent';
  bool get isChild => role == 'child';
  bool get isTeacher => role == 'teacher';
}

class SkillXP {
  final int intelligence;
  final int strength;
  final int kindness;

  const SkillXP({
    this.intelligence = 0,
    this.strength = 0,
    this.kindness = 0,
  });

  factory SkillXP.fromJson(Map<String, dynamic> json) {
    return SkillXP(
      intelligence: json['intelligence'] ?? 0,
      strength: json['strength'] ?? 0,
      kindness: json['kindness'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'intelligence': intelligence,
      'strength': strength,
      'kindness': kindness,
    };
  }
}

class UserSettings {
  final bool animationsEnabled;
  final bool badgesEnabled;
  final bool avatarCustomization;
  final bool taskAlerts;
  final bool weeklySummary;
  final bool reminderNotifications;
  final bool quietHours;
  final bool lockAppAccess;
  final bool whatsappSummary;
  final bool emailSummary;
  final String language;
  final String currentTheme;

  UserSettings({
    this.animationsEnabled = true,
    this.badgesEnabled = true,
    this.avatarCustomization = true,
    this.taskAlerts = true,
    this.weeklySummary = true,
    this.reminderNotifications = true,
    this.quietHours = false,
    this.lockAppAccess = false,
    this.whatsappSummary = false,
    this.emailSummary = false,
    this.language = 'English (India)',
    this.currentTheme = 'space',
  });

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      animationsEnabled: json['animationsEnabled'] ?? true,
      badgesEnabled: json['badgesEnabled'] ?? true,
      avatarCustomization: json['avatarCustomization'] ?? true,
      taskAlerts: json['taskAlerts'] ?? true,
      weeklySummary: json['weeklySummary'] ?? true,
      reminderNotifications: json['reminderNotifications'] ?? true,
      quietHours: json['quietHours'] ?? false,
      lockAppAccess: json['lockAppAccess'] ?? false,
      whatsappSummary: json['whatsappSummary'] ?? false,
      emailSummary: json['emailSummary'] ?? false,
      language: json['language'] ?? 'English (India)',
      currentTheme: json['currentTheme'] ?? 'space',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'animationsEnabled': animationsEnabled,
      'badgesEnabled': badgesEnabled,
      'avatarCustomization': avatarCustomization,
      'taskAlerts': taskAlerts,
      'weeklySummary': weeklySummary,
      'reminderNotifications': reminderNotifications,
      'quietHours': quietHours,
      'lockAppAccess': lockAppAccess,
      'whatsappSummary': whatsappSummary,
      'emailSummary': emailSummary,
      'language': language,
      'currentTheme': currentTheme,
    };
  }

  UserSettings copyWith({
    bool? animationsEnabled,
    bool? badgesEnabled,
    bool? avatarCustomization,
    bool? taskAlerts,
    bool? weeklySummary,
    bool? reminderNotifications,
    bool? quietHours,
    bool? lockAppAccess,
    bool? whatsappSummary,
    bool? emailSummary,
    String? language,
    String? currentTheme,
  }) {
    return UserSettings(
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      badgesEnabled: badgesEnabled ?? this.badgesEnabled,
      avatarCustomization: avatarCustomization ?? this.avatarCustomization,
      taskAlerts: taskAlerts ?? this.taskAlerts,
      weeklySummary: weeklySummary ?? this.weeklySummary,
      reminderNotifications: reminderNotifications ?? this.reminderNotifications,
      quietHours: quietHours ?? this.quietHours,
      lockAppAccess: lockAppAccess ?? this.lockAppAccess,
      whatsappSummary: whatsappSummary ?? this.whatsappSummary,
      emailSummary: emailSummary ?? this.emailSummary,
      language: language ?? this.language,
      currentTheme: currentTheme ?? this.currentTheme,
    );
  }
}

class ObtainedReward {
  final String rewardId;
  final String title;
  final DateTime redeemedAt;
  final int pointsSpent;

  ObtainedReward({
    required this.rewardId,
    required this.title,
    required this.redeemedAt,
    required this.pointsSpent,
  });

  factory ObtainedReward.fromJson(Map<String, dynamic> json) {
    return ObtainedReward(
      rewardId: json['rewardId']?.toString() ?? '',
      title: json['title'] ?? '',
      redeemedAt: json['redeemedAt'] != null ? DateTime.parse(json['redeemedAt']) : DateTime.now(),
      pointsSpent: json['pointsSpent'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'rewardId': rewardId,
      'title': title,
      'redeemedAt': redeemedAt.toIso8601String(),
      'pointsSpent': pointsSpent,
    };
  }
}

class EquippedItems {
  final String? background;
  final String? frame;
  final String? pet;

  EquippedItems({this.background, this.frame, this.pet});

  factory EquippedItems.fromJson(Map<String, dynamic> json) {
    return EquippedItems(
      background: json['background'],
      frame: json['frame'],
      pet: json['pet'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'background': background,
      'frame': frame,
      'pet': pet,
    };
  }
}
