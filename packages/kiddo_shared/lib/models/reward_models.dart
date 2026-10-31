class Wallet {
  final String id;
  final int rewardPoints;
  final int redeemCoins;
  final int lifetimeRewardPoints;
  final int lifetimeRedeemCoins;
  final int totalCoinsSpent;
  final int totalRewardPointsConverted;
  final int currentLevel;
  final int experiencePoints;
  final String walletStatus;
  final DateTime lastUpdated;

  Wallet({
    required this.id,
    this.rewardPoints = 0,
    this.redeemCoins = 0,
    this.lifetimeRewardPoints = 0,
    this.lifetimeRedeemCoins = 0,
    this.totalCoinsSpent = 0,
    this.totalRewardPointsConverted = 0,
    this.currentLevel = 1,
    this.experiencePoints = 0,
    this.walletStatus = 'active',
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['_id'] ?? json['id'] ?? '',
      rewardPoints: json['rewardPoints'] ?? 0,
      redeemCoins: json['redeemCoins'] ?? 0,
      lifetimeRewardPoints: json['lifetimeRewardPoints'] ?? 0,
      lifetimeRedeemCoins: json['lifetimeRedeemCoins'] ?? 0,
      totalCoinsSpent: json['totalCoinsSpent'] ?? 0,
      totalRewardPointsConverted: json['totalRewardPointsConverted'] ?? 0,
      currentLevel: json['currentLevel'] ?? 1,
      experiencePoints: json['experiencePoints'] ?? 0,
      walletStatus: json['walletStatus'] ?? 'active',
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rewardPoints': rewardPoints,
      'redeemCoins': redeemCoins,
      'lifetimeRewardPoints': lifetimeRewardPoints,
      'lifetimeRedeemCoins': lifetimeRedeemCoins,
      'totalCoinsSpent': totalCoinsSpent,
      'totalRewardPointsConverted': totalRewardPointsConverted,
      'currentLevel': currentLevel,
      'experiencePoints': experiencePoints,
      'walletStatus': walletStatus,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  Wallet copyWith({
    String? id,
    int? rewardPoints,
    int? redeemCoins,
    int? lifetimeRewardPoints,
    int? lifetimeRedeemCoins,
    int? totalCoinsSpent,
    int? totalRewardPointsConverted,
    int? currentLevel,
    int? experiencePoints,
    String? walletStatus,
    DateTime? lastUpdated,
  }) {
    return Wallet(
      id: id ?? this.id,
      rewardPoints: rewardPoints ?? this.rewardPoints,
      redeemCoins: redeemCoins ?? this.redeemCoins,
      lifetimeRewardPoints: lifetimeRewardPoints ?? this.lifetimeRewardPoints,
      lifetimeRedeemCoins: lifetimeRedeemCoins ?? this.lifetimeRedeemCoins,
      totalCoinsSpent: totalCoinsSpent ?? this.totalCoinsSpent,
      totalRewardPointsConverted: totalRewardPointsConverted ?? this.totalRewardPointsConverted,
      currentLevel: currentLevel ?? this.currentLevel,
      experiencePoints: experiencePoints ?? this.experiencePoints,
      walletStatus: walletStatus ?? this.walletStatus,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  bool get isActive => walletStatus == 'active';
  bool get isFrozen => walletStatus == 'frozen';
  bool get isSuspended => walletStatus == 'suspended';
}

class RewardRule {
  final String id;
  final String action;
  final int points;
  final bool enabled;
  final int? minAge;
  final int? maxAge;
  final bool requiresApproval;
  final int? dailyLimit;
  final int? weeklyLimit;
  final int? monthlyLimit;
  final int? cooldown;
  final double eventMultiplier;
  final int priority;

  RewardRule({
    required this.id,
    required this.action,
    this.points = 0,
    this.enabled = true,
    this.minAge,
    this.maxAge,
    this.requiresApproval = false,
    this.dailyLimit,
    this.weeklyLimit,
    this.monthlyLimit,
    this.cooldown,
    this.eventMultiplier = 1.0,
    this.priority = 0,
  });

  factory RewardRule.fromJson(Map<String, dynamic> json) {
    return RewardRule(
      id: json['_id'] ?? json['id'] ?? '',
      action: json['action'] ?? '',
      points: json['points'] ?? 0,
      enabled: json['enabled'] ?? true,
      minAge: json['minAge'],
      maxAge: json['maxAge'],
      requiresApproval: json['requiresApproval'] ?? false,
      dailyLimit: json['dailyLimit'],
      weeklyLimit: json['weeklyLimit'],
      monthlyLimit: json['monthlyLimit'],
      cooldown: json['cooldown'],
      eventMultiplier: (json['eventMultiplier'] ?? 1.0).toDouble(),
      priority: json['priority'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'action': action,
      'points': points,
      'enabled': enabled,
      'minAge': minAge,
      'maxAge': maxAge,
      'requiresApproval': requiresApproval,
      'dailyLimit': dailyLimit,
      'weeklyLimit': weeklyLimit,
      'monthlyLimit': monthlyLimit,
      'cooldown': cooldown,
      'eventMultiplier': eventMultiplier,
      'priority': priority,
    };
  }
}

class RewardEvent {
  final String id;
  final String childId;
  final String action;
  final int points;
  final String? ruleId;
  final String source;
  final String? sourceId;
  final double multiplier;
  final int totalPoints;
  final DateTime createdAt;

  RewardEvent({
    required this.id,
    required this.childId,
    required this.action,
    this.points = 0,
    this.ruleId,
    this.source = 'system',
    this.sourceId,
    this.multiplier = 1.0,
    this.totalPoints = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory RewardEvent.fromJson(Map<String, dynamic> json) {
    return RewardEvent(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      action: json['action'] ?? '',
      points: json['points'] ?? 0,
      ruleId: json['ruleId'],
      source: json['source'] ?? 'system',
      sourceId: json['sourceId'],
      multiplier: (json['multiplier'] ?? 1.0).toDouble(),
      totalPoints: json['totalPoints'] ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'childId': childId,
      'action': action,
      'points': points,
      'ruleId': ruleId,
      'source': source,
      'sourceId': sourceId,
      'multiplier': multiplier,
      'totalPoints': totalPoints,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class RewardTransaction {
  final String id;
  final String childId;
  final String type;
  final int amount;
  final String currency;
  final int balanceBefore;
  final int balanceAfter;
  final String? referenceType;
  final String? referenceId;
  final String? description;
  final String? createdBy;
  final String status;
  final DateTime createdAt;

  RewardTransaction({
    required this.id,
    required this.childId,
    required this.type,
    required this.amount,
    required this.currency,
    required this.balanceBefore,
    required this.balanceAfter,
    this.referenceType,
    this.referenceId,
    this.description,
    this.createdBy,
    this.status = 'completed',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory RewardTransaction.fromJson(Map<String, dynamic> json) {
    return RewardTransaction(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      type: json['type'] ?? '',
      amount: json['amount'] ?? 0,
      currency: json['currency'] ?? 'RP',
      balanceBefore: json['balanceBefore'] ?? 0,
      balanceAfter: json['balanceAfter'] ?? 0,
      referenceType: json['referenceType'],
      referenceId: json['referenceId'],
      description: json['description'],
      createdBy: json['createdBy'],
      status: json['status'] ?? 'completed',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'childId': childId,
      'type': type,
      'amount': amount,
      'currency': currency,
      'balanceBefore': balanceBefore,
      'balanceAfter': balanceAfter,
      'referenceType': referenceType,
      'referenceId': referenceId,
      'description': description,
      'createdBy': createdBy,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  bool get isCompleted => status == 'completed';
  bool get isPending => status == 'pending';
  bool get isFailed => status == 'failed';
  bool get isReversed => status == 'reversed';
}

class RewardConversionRequest {
  final String id;
  final String childId;
  final int rewardPointsUsed;
  final int redeemCoinsRequested;
  final double conversionRate;
  final String status;
  final DateTime requestedAt;
  final DateTime? approvedAt;
  final String? approvedBy;
  final String? rejectionReason;

  RewardConversionRequest({
    required this.id,
    required this.childId,
    required this.rewardPointsUsed,
    required this.redeemCoinsRequested,
    this.conversionRate = 1000.0,
    this.status = 'pending',
    DateTime? requestedAt,
    this.approvedAt,
    this.approvedBy,
    this.rejectionReason,
  }) : requestedAt = requestedAt ?? DateTime.now();

  factory RewardConversionRequest.fromJson(Map<String, dynamic> json) {
    return RewardConversionRequest(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId'] ?? '',
      rewardPointsUsed: json['rewardPointsUsed'] ?? 0,
      redeemCoinsRequested: json['redeemCoinsRequested'] ?? 0,
      conversionRate: (json['conversionRate'] ?? 1000.0).toDouble(),
      status: json['status'] ?? 'pending',
      requestedAt: json['requestedAt'] != null
          ? DateTime.parse(json['requestedAt'])
          : DateTime.now(),
      approvedAt: json['approvedAt'] != null
          ? DateTime.parse(json['approvedAt'])
          : null,
      approvedBy: json['approvedBy'],
      rejectionReason: json['rejectionReason'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'childId': childId,
      'rewardPointsUsed': rewardPointsUsed,
      'redeemCoinsRequested': redeemCoinsRequested,
      'conversionRate': conversionRate,
      'status': status,
      'requestedAt': requestedAt.toIso8601String(),
      'approvedAt': approvedAt?.toIso8601String(),
      'approvedBy': approvedBy,
      'rejectionReason': rejectionReason,
    };
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isRejected => status == 'rejected';
  bool get isCancelled => status == 'cancelled';
}

class RewardCampaign {
  final String id;
  final String name;
  final String description;
  final String type;
  final double multiplier;
  final String? targetAction;
  final DateTime startDate;
  final DateTime endDate;
  final bool enabled;

  RewardCampaign({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    this.multiplier = 1.0,
    this.targetAction,
    required this.startDate,
    required this.endDate,
    this.enabled = true,
  });

  factory RewardCampaign.fromJson(Map<String, dynamic> json) {
    return RewardCampaign(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? '',
      multiplier: (json['multiplier'] ?? 1.0).toDouble(),
      targetAction: json['targetAction'],
      startDate: json['startDate'] != null
          ? DateTime.parse(json['startDate'])
          : DateTime.now(),
      endDate: json['endDate'] != null
          ? DateTime.parse(json['endDate'])
          : DateTime.now(),
      enabled: json['enabled'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'type': type,
      'multiplier': multiplier,
      'targetAction': targetAction,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'enabled': enabled,
    };
  }

  bool get isActive => enabled && DateTime.now().isAfter(startDate) && DateTime.now().isBefore(endDate);
}

class GiftReward {
  final String id;
  final String senderId;
  final String senderRole;
  final String receiverId;
  final int amount;
  final String currency;
  final String? message;
  final String status;
  final DateTime createdAt;

  GiftReward({
    required this.id,
    required this.senderId,
    required this.senderRole,
    required this.receiverId,
    required this.amount,
    required this.currency,
    this.message,
    this.status = 'completed',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory GiftReward.fromJson(Map<String, dynamic> json) {
    return GiftReward(
      id: json['_id'] ?? json['id'] ?? '',
      senderId: json['senderId'] ?? '',
      senderRole: json['senderRole'] ?? '',
      receiverId: json['receiverId'] ?? '',
      amount: json['amount'] ?? 0,
      currency: json['currency'] ?? 'RP',
      message: json['message'],
      status: json['status'] ?? 'completed',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'senderId': senderId,
      'senderRole': senderRole,
      'receiverId': receiverId,
      'amount': amount,
      'currency': currency,
      'message': message,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}
