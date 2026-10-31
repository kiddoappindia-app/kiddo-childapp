class StoreItem {
  final String id;
  final String familyId;
  final String createdBy;
  final String title;
  final String description;
  final String type;
  final String icon;
  final String? image;
  final int coinsCost;
  final int xpReward;
  final int stock;
  final int maxPerChild;
  final int totalRedeemed;
  final String status;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final List<String> tags;
  final DateTime createdAt;

  StoreItem({
    required this.id,
    required this.familyId,
    required this.createdBy,
    required this.title,
    this.description = '',
    required this.type,
    this.icon = '🎁',
    this.image,
    required this.coinsCost,
    this.xpReward = 0,
    this.stock = -1,
    this.maxPerChild = -1,
    this.totalRedeemed = 0,
    this.status = 'active',
    this.validFrom,
    this.validUntil,
    this.tags = const [],
    required this.createdAt,
  });

  factory StoreItem.fromJson(Map<String, dynamic> json) {
    return StoreItem(
      id: json['_id'] ?? json['id'] ?? '',
      familyId: json['familyId'] ?? '',
      createdBy: json['createdBy'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      type: json['type'] ?? 'custom',
      icon: json['icon'] ?? '🎁',
      image: json['image'],
      coinsCost: json['coinsCost'] ?? 0,
      xpReward: json['xpReward'] ?? 0,
      stock: json['stock'] ?? -1,
      maxPerChild: json['maxPerChild'] ?? -1,
      totalRedeemed: json['totalRedeemed'] ?? 0,
      status: json['status'] ?? 'active',
      validFrom: json['validFrom'] != null ? DateTime.parse(json['validFrom']) : null,
      validUntil: json['validUntil'] != null ? DateTime.parse(json['validUntil']) : null,
      tags: List<String>.from(json['tags'] ?? []),
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  bool get isInStock => stock == -1 || stock > 0;
  bool get isAvailable => status == 'active' && isInStock;
  bool get isExpired => validUntil != null && validUntil!.isBefore(DateTime.now());

  String get typeLabel {
    switch (type) {
      case 'physical': return 'Physical Reward';
      case 'digital': return 'Digital Reward';
      case 'privilege': return 'Privilege';
      case 'coupon': return 'Coupon';
      case 'experience': return 'Experience';
      case 'custom': return 'Custom';
      default: return type;
    }
  }
}

class StoreRedemption {
  final String id;
  final String storeItemId;
  final String childId;
  final String familyId;
  final int coinsCost;
  final String status;
  final DateTime requestedAt;
  final DateTime? reviewedAt;
  final String? reviewedBy;
  final DateTime? fulfilledAt;
  final String? rejectionReason;
  final StoreItem? storeItem;
  final DateTime createdAt;

  StoreRedemption({
    required this.id,
    required this.storeItemId,
    required this.childId,
    required this.familyId,
    required this.coinsCost,
    this.status = 'pending',
    required this.requestedAt,
    this.reviewedAt,
    this.reviewedBy,
    this.fulfilledAt,
    this.rejectionReason,
    this.storeItem,
    required this.createdAt,
  });

  factory StoreRedemption.fromJson(Map<String, dynamic> json) {
    return StoreRedemption(
      id: json['_id'] ?? json['id'] ?? '',
      storeItemId: json['storeItemId'] is Map
          ? json['storeItemId']['_id'] ?? ''
          : json['storeItemId'] ?? '',
      childId: json['childId'] is Map
          ? json['childId']['_id'] ?? ''
          : json['childId'] ?? '',
      familyId: json['familyId'] ?? '',
      coinsCost: json['coinsCost'] ?? 0,
      status: json['status'] ?? 'pending',
      requestedAt: DateTime.parse(json['requestedAt'] ?? DateTime.now().toIso8601String()),
      reviewedAt: json['reviewedAt'] != null ? DateTime.parse(json['reviewedAt']) : null,
      reviewedBy: json['reviewedBy'],
      fulfilledAt: json['fulfilledAt'] != null ? DateTime.parse(json['fulfilledAt']) : null,
      rejectionReason: json['rejectionReason'],
      storeItem: json['storeItemId'] is Map
          ? StoreItem.fromJson(json['storeItemId'])
          : null,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isFulfilled => status == 'fulfilled';
  bool get isRejected => status == 'rejected';
}
