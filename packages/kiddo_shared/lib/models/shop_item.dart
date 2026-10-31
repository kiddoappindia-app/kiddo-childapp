import 'package:flutter/material.dart';

enum ShopItemCategory { hat, cape, glasses, pet, suit, background }

enum ShopItemRarity { common, rare, epic, legendary }

class ShopItem {
  final String id;
  final String name;
  final String description;
  final ShopItemCategory category;
  final int price;
  final String imageUrl;
  final String assetId;
  final ShopItemRarity rarity;
  final bool isAvailable;

  ShopItem({
    required this.id,
    required this.name,
    this.description = '',
    required this.category,
    required this.price,
    required this.imageUrl,
    required this.assetId,
    this.rarity = ShopItemRarity.common,
    this.isAvailable = true,
  });

  factory ShopItem.fromJson(Map<String, dynamic> json) {
    return ShopItem(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: _parseCategory(json['category']),
      price: json['price'] ?? 0,
      imageUrl: json['imageUrl'] ?? '',
      assetId: json['assetId'] ?? '',
      rarity: _parseRarity(json['rarity']),
      isAvailable: json['isAvailable'] ?? true,
    );
  }

  static ShopItemCategory _parseCategory(String? category) {
    switch (category) {
      case 'hat': return ShopItemCategory.hat;
      case 'cape': return ShopItemCategory.cape;
      case 'glasses': return ShopItemCategory.glasses;
      case 'pet': return ShopItemCategory.pet;
      case 'suit': return ShopItemCategory.suit;
      case 'background': return ShopItemCategory.background;
      default: return ShopItemCategory.hat;
    }
  }

  static ShopItemRarity _parseRarity(String? rarity) {
    switch (rarity) {
      case 'common': return ShopItemRarity.common;
      case 'rare': return ShopItemRarity.rare;
      case 'epic': return ShopItemRarity.epic;
      case 'legendary': return ShopItemRarity.legendary;
      default: return ShopItemRarity.common;
    }
  }

  Color get rarityColor {
    switch (rarity) {
      case ShopItemRarity.common: return Colors.white60;
      case ShopItemRarity.rare: return Colors.blueAccent;
      case ShopItemRarity.epic: return Colors.purpleAccent;
      case ShopItemRarity.legendary: return Color(0xFFF3C44C);
    }
  }
}
