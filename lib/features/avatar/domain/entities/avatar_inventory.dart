import 'package:kiddo_child/features/avatar/domain/entities/avatar_inventory_item.dart';

class AvatarInventory {
  final String id;
  final String childId;
  final List<AvatarInventoryItem> items;
  final DateTime updatedAt;

  const AvatarInventory({
    required this.id,
    required this.childId,
    this.items = const [],
    required this.updatedAt,
  });

  factory AvatarInventory.fromJson(Map<String, dynamic> json) {
    return AvatarInventory(
      id: json['_id'] ?? json['id'] ?? '',
      childId: json['childId']?.toString() ?? '',
      items: json['items'] != null
          ? (json['items'] as List)
                .map((e) => AvatarInventoryItem.fromJson(e))
                .toList()
          : [],
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'childId': childId,
    'items': items.map((e) => e.toJson()).toList(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  List<String> get ownedItemIds => items.map((e) => e.itemId).toList();

  bool owns(String itemId) => items.any((e) => e.itemId == itemId);

  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now();
    if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
    if (date is int) return DateTime.fromMillisecondsSinceEpoch(date);
    return DateTime.now();
  }
}
