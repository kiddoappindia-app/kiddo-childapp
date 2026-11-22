import 'package:flutter/material.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_avatar_view.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_focus.dart';
import 'package:kiddo_child/features/avatar/presentation/widgets/plush/plush_look.dart';

/// Resolves a neutral look that wears only [item], so a shelf tile previews the
/// actual item instead of a generic category blob.
PlushLook equippedFromItem(AvatarItem item) {
  final base = BaseAvatars.byId('zara');
  final equipped = EquippedItems();
  switch (item.category.canonical) {
    case AvatarItemCategory.hair:
      equipped.hair = item.assetId;
    case AvatarItemCategory.eyes:
      equipped.eyes = item.assetId;
    case AvatarItemCategory.eyebrows:
      equipped.eyebrows = item.assetId;
    case AvatarItemCategory.mouth:
      equipped.mouth = item.assetId;
    case AvatarItemCategory.skin:
      equipped.skinTone = item.assetId;
    case AvatarItemCategory.shirt:
      equipped.shirt = item.assetId;
    case AvatarItemCategory.pants:
      equipped.pants = item.assetId;
    case AvatarItemCategory.shoes:
      equipped.shoes = item.assetId;
    case AvatarItemCategory.hat:
      equipped.hat = item.assetId;
    case AvatarItemCategory.glasses:
      equipped.glasses = item.assetId;
    case AvatarItemCategory.accessory:
      equipped.accessory = item.assetId;
    case AvatarItemCategory.backpack:
      equipped.backpack = item.assetId;
    case AvatarItemCategory.pet:
      equipped.pet = item.assetId;
    case AvatarItemCategory.animation:
      equipped.animation = item.assetId;
    default:
      break;
  }
  return PlushLook.resolve(base, equipped);
}

Widget buildItemPreview(AvatarItem item, {double size = 56}) {
  return PlushAvatarView(
    look: equippedFromItem(item),
    focus: focusForCategory(item.category),
    size: size,
    animate: false,
  );
}
