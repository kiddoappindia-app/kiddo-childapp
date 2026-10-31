import 'package:flutter/material.dart';

class AvatarCategory {
  final String id;
  final String name;
  final int iconCodePoint;
  final int sortOrder;
  final bool isRequired;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AvatarCategory({
    required this.id,
    required this.name,
    required this.iconCodePoint,
    this.sortOrder = 0,
    this.isRequired = false,
    required this.createdAt,
    required this.updatedAt,
  });

  IconData get icon => Icons.circle;

  factory AvatarCategory.fromJson(Map<String, dynamic> json) {
    return AvatarCategory(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      iconCodePoint: _parseIconCodePoint(json['icon']),
      sortOrder: json['sortOrder'] ?? 0,
      isRequired: json['isRequired'] ?? false,
      createdAt: _parseDate(json['createdAt']),
      updatedAt: _parseDate(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id': id,
    'name': name,
    'icon': iconCodePoint,
    'sortOrder': sortOrder,
    'isRequired': isRequired,
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
  };

  static int _parseIconCodePoint(dynamic icon) {
    if (icon is String) {
      return int.tryParse(icon) ?? Icons.circle.codePoint;
    }
    if (icon is int) {
      return icon;
    }
    return Icons.circle.codePoint;
  }

  static DateTime _parseDate(dynamic date) {
    if (date == null) return DateTime.now();
    if (date is String) return DateTime.tryParse(date) ?? DateTime.now();
    if (date is int) return DateTime.fromMillisecondsSinceEpoch(date);
    return DateTime.now();
  }
}
