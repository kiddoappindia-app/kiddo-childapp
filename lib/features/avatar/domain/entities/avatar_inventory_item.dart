import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';

class AvatarInventoryItem {
  final String itemId;
  final DateTime purchasedAt;
  final String source;
  final bool isGift;
  final bool limitedEdition;
  AvatarItem? itemData;

  AvatarInventoryItem({
    required this.itemId,
    required this.purchasedAt,
    this.source = 'shop',
    this.isGift = false,
    this.limitedEdition = false,
    this.itemData,
  });

  factory AvatarInventoryItem.fromJson(Map<String, dynamic> json) {
    return AvatarInventoryItem(
      itemId: json['itemId'] ?? '',
      purchasedAt: _parseDate(json['purchasedAt']),
      source: json['source'] ?? 'shop',
      isGift: json['isGift'] ?? false,
      limitedEdition: json['limitedEdition'] ?? false,
      itemData: json['itemData'] != null
          ? AvatarItem.fromJson(json['itemData'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'purchasedAt': purchasedAt.toIso8601String(),
    'source': source,
    'isGift': isGift,
    'limitedEdition': limitedEdition,
    if (itemData != null) 'itemData': itemData!.toJson(),
  };

  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now();
    if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
    if (date is int) return DateTime.fromMillisecondsSinceEpoch(date);
    return DateTime.now();
  }
}
