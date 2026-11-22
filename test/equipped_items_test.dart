import 'package:flutter_test/flutter_test.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';

void main() {
  test('assetIds includes equipped effects and frames', () {
    final equipped = EquippedItems(
      hair: 'hair_long',
      animation: 'effect_fire',
      frame: 'frame_gold',
    );
    expect(equipped.assetIds, {'hair_long', 'effect_fire', 'frame_gold'});
  });

  test('empty slots are omitted', () {
    expect(EquippedItems().assetIds, isEmpty);
  });
}
