import 'package:flutter/material.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';

/// Which part of the design canvas a preview should show.
enum PlushFocus { full, head, torso, feet, pet }

extension PlushFocusX on PlushFocus {
  Rect get rect {
    switch (this) {
      case PlushFocus.full:
        return const Rect.fromLTWH(0, 0, 240, 280);
      case PlushFocus.head:
        return const Rect.fromLTWH(44, 16, 152, 128);
      case PlushFocus.torso:
        return const Rect.fromLTWH(30, 112, 180, 124);
      case PlushFocus.feet:
        return const Rect.fromLTWH(58, 190, 124, 84);
      case PlushFocus.pet:
        return const Rect.fromLTWH(148, 196, 88, 82);
    }
  }
}

PlushFocus focusForCategory(AvatarItemCategory category) {
  switch (category.canonical) {
    case AvatarItemCategory.hair:
    case AvatarItemCategory.eyes:
    case AvatarItemCategory.eyebrows:
    case AvatarItemCategory.mouth:
    case AvatarItemCategory.skin:
    case AvatarItemCategory.hat:
    case AvatarItemCategory.glasses:
      return PlushFocus.head;
    case AvatarItemCategory.shirt:
    case AvatarItemCategory.pants:
    case AvatarItemCategory.accessory:
    case AvatarItemCategory.backpack:
      return PlushFocus.torso;
    case AvatarItemCategory.shoes:
      return PlushFocus.feet;
    case AvatarItemCategory.pet:
      return PlushFocus.pet;
    case AvatarItemCategory.animation:
    case AvatarItemCategory.pose:
      return PlushFocus.full;
    default:
      return PlushFocus.full;
  }
}
