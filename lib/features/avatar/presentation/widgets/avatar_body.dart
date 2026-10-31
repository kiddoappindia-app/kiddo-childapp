import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:kiddo_child/features/avatar/presentation/controllers/avatar_provider.dart';
import 'package:kiddo_child/features/avatar/data/datasources/base_avatars.dart';
import 'package:kiddo_child/features/avatar/domain/entities/avatar_models.dart';

class ModularAvatar extends StatefulWidget {
  final double size;
  final bool animate;

  const ModularAvatar({super.key, this.size = 200, this.animate = true});

  @override
  State<ModularAvatar> createState() => _ModularAvatarState();
}

class _ModularAvatarState extends State<ModularAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _idleController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _idleController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AvatarProvider>();
    final config = provider.baseConfig;
    final equipped = provider.previewEquipped;
    final size = widget.size;
    final isAnimating = provider.animating && widget.animate;
    final animation = provider.currentAnimation;

    final headSize = size * 0.42;
    final bodyWidth = size * 0.35;
    final bodyHeight = size * 0.25;
    final armWidth = size * 0.1;
    final armLength = size * 0.18;
    final legWidth = size * 0.1;
    final legLength = size * 0.2;

    return AnimatedBuilder(
      animation: _idleController,
      builder: (context, child) {
        final idleBob = isAnimating ? 0.0 : _idleController.value * 2 - 1;

        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              // Background (lowest layer)
              if (equipped.background.isNotEmpty)
                _buildBackground(equipped.background, size),

              // Pet companion
              if (equipped.pet.isNotEmpty)
                _buildPet(equipped.pet, size, config, idleBob),

              // Back accessories
              if (equipped.back.isNotEmpty)
                _buildBackAccessory(equipped.back, size, config, animation),

              // Legs (rendered behind torso)
              _buildLeg(
                equipped,
                'L',
                legWidth,
                legLength,
                size,
                config,
                animation,
                idleBob,
              ),
              _buildLeg(
                equipped,
                'R',
                legWidth,
                legLength,
                size,
                config,
                animation,
                idleBob,
              ),

              // Shoes
              if (equipped.shoes.isNotEmpty)
                _buildShoes(
                  equipped.shoes,
                  legWidth,
                  legLength,
                  size,
                  config,
                  animation,
                  idleBob,
                ),

              // Body / Torso
              _buildTorso(
                equipped,
                bodyWidth,
                bodyHeight,
                size,
                config,
                animation,
                idleBob,
              ),

              // Arms
              _buildArm(
                equipped,
                'L',
                armWidth,
                armLength,
                bodyWidth,
                size,
                config,
                animation,
                idleBob,
              ),
              _buildArm(
                equipped,
                'R',
                armWidth,
                armLength,
                bodyWidth,
                size,
                config,
                animation,
                idleBob,
              ),

              // Hands
              _buildHand(
                equipped,
                'L',
                armWidth,
                armLength,
                bodyWidth,
                size,
                config,
                animation,
                idleBob,
              ),
              _buildHand(
                equipped,
                'R',
                armWidth,
                armLength,
                bodyWidth,
                size,
                config,
                animation,
                idleBob,
              ),

              // Neck
              _buildNeck(headSize, bodyWidth, size),

              // Head
              _buildHead(equipped, headSize, size, config, animation, idleBob),

              // Hat
              if (equipped.hat.isNotEmpty)
                _buildHat(
                  equipped.hat,
                  headSize,
                  size,
                  config,
                  animation,
                  idleBob,
                ),

              // Glasses
              if (equipped.glasses.isNotEmpty)
                _buildGlasses(
                  equipped.glasses,
                  headSize,
                  size,
                  config,
                  animation,
                  idleBob,
                ),

              // Hand accessory
              if (equipped.hand.isNotEmpty)
                _buildHandAccessory(
                  equipped.hand,
                  armWidth,
                  armLength,
                  bodyWidth,
                  size,
                  config,
                  animation,
                  idleBob,
                ),

              // Effect
              if (equipped.effect.isNotEmpty)
                _buildEffect(equipped.effect, size, animation),

              // Frame (highest layer, rendered on top of everything)
              if (equipped.frame.isNotEmpty) _buildFrame(equipped.frame, size),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLeg(
    EquippedItems equipped,
    String side,
    double w,
    double h,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final isL = side == 'L';
    final x = isL ? -size * 0.08 : size * 0.08;
    final y = size * 0.15 + (isL ? idleBob * 0.5 : -idleBob * 0.5);

    return Positioned(
      left: size / 2 + x - w / 2,
      top: size * 0.45 + y,
      child: Transform.rotate(
        angle: isL ? -0.1 : 0.1,
        child: Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: _getSkinColor(config, equipped),
            borderRadius: BorderRadius.circular(w / 2),
          ),
        ),
      ),
    );
  }

  Widget _buildShoes(
    String assetId,
    double legW,
    double legH,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final shoeColor = _getShoeColor(assetId);
    final shoeH = size * 0.05;
    final shoeW = legW * 1.4;

    return Positioned(
      left: size / 2 - shoeW / 2,
      top: size * 0.45 + legH - shoeH / 2,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: shoeW,
            height: shoeH,
            decoration: BoxDecoration(
              color: shoeColor,
              borderRadius: BorderRadius.circular(shoeH / 2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTorso(
    EquippedItems equipped,
    double w,
    double h,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final topColor = _getTopColor(equipped.top);
    final bottomColor = _getBottomColor(equipped.bottom);

    return Positioned(
      left: size / 2 - w / 2,
      top: size * 0.48 + idleBob * 0.3,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top
          Container(
            width: w,
            height: h * 0.55,
            decoration: BoxDecoration(
              color: topColor,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(w * 0.3),
              ),
            ),
          ),
          // Bottom
          Container(
            width: w * 1.1,
            height: h * 0.45,
            decoration: BoxDecoration(
              color: bottomColor,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(w * 0.15),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArm(
    EquippedItems equipped,
    String side,
    double w,
    double h,
    double bodyW,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final isL = side == 'L';
    final x = isL ? -(bodyW / 2 + w / 2 - 2) : (bodyW / 2 + w / 2 - 2);

    return Positioned(
      left: size / 2 + x - w / 2,
      top: size * 0.48 + idleBob * 0.3,
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: _getSkinColor(config, equipped),
          borderRadius: BorderRadius.circular(w / 2),
        ),
      ),
    );
  }

  Widget _buildHand(
    EquippedItems equipped,
    String side,
    double armW,
    double armH,
    double bodyW,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final isL = side == 'L';
    final x = isL ? -(bodyW / 2 + armW / 2 - 2) : (bodyW / 2 + armW / 2 - 2);
    final handSize = armW * 1.3;

    return Positioned(
      left: size / 2 + x - handSize / 2,
      top: size * 0.48 + armH + idleBob * 0.3 - handSize / 2,
      child: Container(
        width: handSize,
        height: handSize,
        decoration: BoxDecoration(
          color: _getSkinColor(config, equipped),
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildNeck(double headSize, double bodyW, double size) {
    return Positioned(
      left: size / 2 - headSize * 0.1,
      top: size * 0.38,
      child: Container(
        width: headSize * 0.2,
        height: headSize * 0.1,
        decoration: BoxDecoration(
          color: const Color(0xFFF5D6C6),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildHead(
    EquippedItems equipped,
    double headSize,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final skinColor = equipped.skin.isNotEmpty
        ? _getSkinToneColor(equipped.skin)
        : config.skinColor;
    final eyeScale = anim == AvatarAnimation.sleep ? 0.1 : 1.0;
    final mouthScale = 1.0;

    return Positioned(
      left: size / 2 - headSize / 2,
      top: size * 0.08 + idleBob,
      child: SizedBox(
        width: headSize,
        height: headSize * 1.15,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // Head base (oval)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                width: headSize,
                height: headSize,
                decoration: BoxDecoration(
                  color: skinColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
              ),
            ),

            // Hair
            if (equipped.hair.isNotEmpty)
              _buildHair(equipped.hair, headSize, config, anim, idleBob),

            // Cheeks
            Positioned(
              left: headSize * 0.05,
              top: headSize * 0.55,
              child: Container(
                width: headSize * 0.15,
                height: headSize * 0.08,
                decoration: BoxDecoration(
                  color: Colors.pink.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              right: headSize * 0.05,
              top: headSize * 0.55,
              child: Container(
                width: headSize * 0.15,
                height: headSize * 0.08,
                decoration: BoxDecoration(
                  color: Colors.pink.withValues(alpha: 0.3),
                  shape: BoxShape.circle,
                ),
              ),
            ),

            // Eyes
            _buildEyes(equipped.eyes, headSize, config, eyeScale),

            // Eyebrows
            _buildEyebrows(equipped.eyebrows, headSize, config, anim),

            // Nose
            _buildNose(equipped.nose, headSize, config),

            // Mouth
            _buildMouth(equipped.mouth, headSize, config, mouthScale),

            // Necklace
            if (equipped.necklace.isNotEmpty)
              _buildNecklace(equipped.necklace, headSize),
          ],
        ),
      ),
    );
  }

  Widget _buildHair(
    String assetId,
    double headSize,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final hairColor = _getHairColor(assetId);
    final hairConfig = _HairStyles.getStyle(assetId);

    return Positioned(
      top: hairConfig.offsetY * headSize,
      left: (1 - hairConfig.width) / 2 * headSize,
      child: Container(
        width: headSize * hairConfig.width,
        height: headSize * hairConfig.height,
        decoration: BoxDecoration(
          color: hairColor,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
  }

  Widget _buildEyes(
    String assetId,
    double headSize,
    BaseAvatarConfig config,
    double scale,
  ) {
    final eyeColor = config.eyeColor;
    final eyeW = headSize * 0.12;
    final eyeH = headSize * 0.12;
    final eyeY = headSize * 0.42;

    return Stack(
      children: [
        // Left eye
        Positioned(
          left: headSize * 0.25,
          top: eyeY,
          child: Transform.scale(
            scaleY: scale,
            child: Container(
              width: eyeW,
              height: eyeH,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.brown.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Container(
                  width: eyeW * 0.55,
                  height: eyeH * 0.55,
                  decoration: BoxDecoration(
                    color: eyeColor,
                    shape: BoxShape.circle,
                  ),
                  child: _buildEyeHighlight(assetId, eyeW),
                ),
              ),
            ),
          ),
        ),
        // Right eye
        Positioned(
          right: headSize * 0.25,
          top: eyeY,
          child: Transform.scale(
            scaleY: scale,
            child: Container(
              width: eyeW,
              height: eyeH,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.brown.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Center(
                child: Container(
                  width: eyeW * 0.55,
                  height: eyeH * 0.55,
                  decoration: BoxDecoration(
                    color: eyeColor,
                    shape: BoxShape.circle,
                  ),
                  child: _buildEyeHighlight(assetId, eyeW),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEyeHighlight(String assetId, double eyeW) {
    if (assetId == 'eyes_star') {
      return Icon(Icons.star, size: eyeW * 0.4, color: Colors.yellow);
    }
    if (assetId == 'eyes_cool') {
      return Icon(Icons.wb_sunny, size: eyeW * 0.4, color: Colors.yellow);
    }
    return Align(
      alignment: Alignment.topRight,
      child: Container(
        width: eyeW * 0.2,
        height: eyeW * 0.2,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  Widget _buildEyebrows(
    String assetId,
    double headSize,
    BaseAvatarConfig config,
    AvatarAnimation anim,
  ) {
    final browY = headSize * 0.34;
    final browW = headSize * 0.14;
    final browH = headSize * 0.025;
    final tilt = assetId == 'brows_angry'
        ? -0.15
        : assetId == 'brows_sad'
        ? 0.1
        : assetId == 'brows_surprised'
        ? 0.0
        : 0.0;

    return Stack(
      children: [
        Positioned(
          left: headSize * 0.22,
          top: browY + (assetId == 'brows_surprised' ? -headSize * 0.04 : 0),
          child: Transform.rotate(
            angle: -0.1 + tilt,
            child: Container(
              width: browW,
              height: browH,
              decoration: BoxDecoration(
                color: Colors.brown,
                borderRadius: BorderRadius.circular(browH / 2),
              ),
            ),
          ),
        ),
        Positioned(
          right: headSize * 0.22,
          top: browY + (assetId == 'brows_surprised' ? -headSize * 0.04 : 0),
          child: Transform.rotate(
            angle: 0.1 - tilt,
            child: Container(
              width: browW,
              height: browH,
              decoration: BoxDecoration(
                color: Colors.brown,
                borderRadius: BorderRadius.circular(browH / 2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMouth(
    String assetId,
    double headSize,
    BaseAvatarConfig config,
    double scale,
  ) {
    final mouthY = headSize * 0.72;
    final mouthW = headSize * 0.2;
    final mouthH = headSize * 0.06;

    if (assetId == 'mouth_big_smile' || assetId == 'mouth_small_smile') {
      final isBig = assetId == 'mouth_big_smile';
      return Positioned(
        left: headSize / 2 - mouthW / 2,
        top: mouthY,
        child: Transform.scale(
          scaleY: scale,
          child: Container(
            width: mouthW,
            height: isBig ? mouthH * 1.5 : mouthH,
            decoration: BoxDecoration(
              color: Colors.redAccent.withValues(alpha: 0.7),
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(isBig ? 0 : mouthH / 2),
                bottom: Radius.circular(mouthH),
              ),
            ),
          ),
        ),
      );
    }

    if (assetId == 'mouth_open_laugh') {
      return Positioned(
        left: headSize / 2 - mouthW * 0.7,
        top: mouthY,
        child: Container(
          width: mouthW * 1.4,
          height: mouthH * 2,
          decoration: BoxDecoration(
            color: Colors.redAccent,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Container(
              width: mouthW * 0.8,
              height: mouthH,
              decoration: const BoxDecoration(
                color: Color(0xFF4A2C2C),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      );
    }

    if (assetId == 'mouth_surprise') {
      return Positioned(
        left: headSize / 2 - mouthW * 0.5,
        top: mouthY,
        child: Container(
          width: mouthW,
          height: mouthW,
          decoration: BoxDecoration(
            color: Colors.redAccent,
            shape: BoxShape.circle,
          ),
        ),
      );
    }

    if (assetId == 'mouth_frown') {
      return Positioned(
        left: headSize / 2 - mouthW / 2,
        top: mouthY + headSize * 0.02,
        child: Container(
          width: mouthW,
          height: mouthH,
          decoration: BoxDecoration(
            color: Colors.redAccent.withValues(alpha: 0.7),
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(mouthH),
              bottom: Radius.circular(0),
            ),
          ),
        ),
      );
    }

    if (assetId == 'mouth_tongue') {
      return Positioned(
        left: headSize / 2 - mouthW / 2,
        top: mouthY,
        child: Column(
          children: [
            Container(
              width: mouthW,
              height: mouthH,
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.7),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(mouthH / 2),
                  bottom: Radius.circular(0),
                ),
              ),
            ),
            Container(
              width: mouthW * 0.5,
              height: mouthH * 0.8,
              decoration: BoxDecoration(
                color: Colors.pinkAccent.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildNose(String assetId, double headSize, BaseAvatarConfig config) {
    final noseColor = config.skinColor;
    final noseW = headSize * 0.08;
    final noseH = headSize * 0.1;

    return Positioned(
      left: headSize / 2 - noseW / 2,
      top: headSize * 0.58,
      child: Container(
        width: noseW,
        height: noseH,
        decoration: BoxDecoration(
          color: noseColor.withValues(alpha: 0.85),
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(noseW / 2),
            bottom: Radius.circular(noseH * 0.3),
          ),
        ),
      ),
    );
  }

  Widget _buildBackground(String assetId, double size) {
    final color = assetId.contains('rainbow')
        ? const Color(0xFF7B61FF)
        : assetId.contains('space')
        ? const Color(0xFF0B0720)
        : assetId.contains('sunset')
        ? const Color(0xFFFF6B6B)
        : assetId.contains('ocean')
        ? const Color(0xFF4FC3F7)
        : const Color(0xFF1A1530);

    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(size * 0.15),
        ),
      ),
    );
  }

  Widget _buildFrame(String assetId, double size) {
    final color = assetId.contains('gold')
        ? const Color(0xFFFFD700)
        : assetId.contains('silver')
        ? const Color(0xFFE0E0E0)
        : assetId.contains('magic')
        ? const Color(0xFF7B61FF)
        : const Color(0xFFFFFFFF);

    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(size * 0.15),
            border: Border.all(color: color.withValues(alpha: 0.4), width: 3),
          ),
        ),
      ),
    );
  }

  Widget _buildNecklace(String assetId, double headSize) {
    final color = assetId.contains('gold')
        ? const Color(0xFFFFD700)
        : assetId.contains('pearl')
        ? const Color(0xFFF5F5DC)
        : assetId.contains('medal')
        ? const Color(0xFFFFD700)
        : const Color(0xFF8B4513);

    return Positioned(
      top: headSize * 0.82,
      left: headSize * 0.25,
      right: headSize * 0.25,
      child: Container(
        height: headSize * 0.05,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }

  Widget _buildHat(
    String assetId,
    double headSize,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final hatColor = assetId == 'hat_crown'
        ? const Color(0xFFFFD700)
        : assetId == 'hat_beanie'
        ? const Color(0xFF7B61FF)
        : assetId == 'hat_flower_crown'
        ? const Color(0xFFFF69B4)
        : assetId == 'hat_birthday'
        ? const Color(0xFFFF4444)
        : const Color(0xFF4A90D9);

    final hatH = assetId == 'hat_cap'
        ? headSize * 0.25
        : assetId == 'hat_crown'
        ? headSize * 0.3
        : assetId == 'hat_headphones'
        ? headSize * 0.2
        : headSize * 0.22;

    return Positioned(
      left: size / 2 - headSize * 0.35,
      top: size * 0.08 + idleBob - hatH * 0.3,
      child: Container(
        width: headSize * 0.7,
        height: hatH,
        decoration: BoxDecoration(
          color: hatColor,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(assetId == 'hat_cap' ? hatH : hatH / 2),
            bottom: Radius.circular(4),
          ),
        ),
      ),
    );
  }

  Widget _buildGlasses(
    String assetId,
    double headSize,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    final glassColor = assetId == 'glasses_heart'
        ? const Color(0xFFFF69B4)
        : assetId == 'glasses_star'
        ? const Color(0xFFFFD700)
        : const Color(0xFF333333);
    final glassW = headSize * 0.18;
    final glassY = size * 0.08 + idleBob + headSize * 0.35;

    return Stack(
      children: [
        Positioned(
          left: size / 2 - headSize * 0.22,
          top: glassY,
          child: Container(
            width: glassW,
            height: glassW * 0.7,
            decoration: BoxDecoration(
              color: glassColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: glassColor, width: 1.5),
            ),
            child: assetId == 'glasses_heart'
                ? Icon(
                    Icons.favorite,
                    size: glassW * 0.5,
                    color: Colors.red.withValues(alpha: 0.5),
                  )
                : assetId == 'glasses_star'
                ? Icon(
                    Icons.star,
                    size: glassW * 0.5,
                    color: Colors.yellow.withValues(alpha: 0.5),
                  )
                : null,
          ),
        ),
        Positioned(
          right: size / 2 - headSize * 0.22,
          top: glassY,
          child: Container(
            width: glassW,
            height: glassW * 0.7,
            decoration: BoxDecoration(
              color: glassColor.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: glassColor, width: 1.5),
            ),
            child: assetId == 'glasses_heart'
                ? Icon(
                    Icons.favorite,
                    size: glassW * 0.5,
                    color: Colors.red.withValues(alpha: 0.5),
                  )
                : assetId == 'glasses_star'
                ? Icon(
                    Icons.star,
                    size: glassW * 0.5,
                    color: Colors.yellow.withValues(alpha: 0.5),
                  )
                : null,
          ),
        ),
        // Bridge
        Positioned(
          left: size / 2 - headSize * 0.04,
          top: glassY + glassW * 0.25,
          child: Container(
            width: headSize * 0.08,
            height: 2,
            color: glassColor,
          ),
        ),
      ],
    );
  }

  Widget _buildBackAccessory(
    String assetId,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
  ) {
    if (assetId == 'back_wings') {
      return Positioned(
        left: size / 2 - size * 0.45,
        top: size * 0.25,
        child: Icon(
          Icons.auto_awesome,
          size: size * 0.3,
          color: Colors.white.withValues(alpha: 0.8),
        ),
      );
    }
    if (assetId == 'back_cape') {
      return Positioned(
        left: size / 2 - size * 0.2,
        top: size * 0.35,
        child: Container(
          width: size * 0.4,
          height: size * 0.35,
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444).withValues(alpha: 0.6),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(20),
            ),
          ),
        ),
      );
    }
    if (assetId == 'back_jetpack') {
      return Positioned(
        left: size / 2 - size * 0.08,
        top: size * 0.3,
        child: Icon(Icons.rocket, size: size * 0.2, color: Colors.orange),
      );
    }
    if (assetId == 'back_backpack') {
      return Positioned(
        left: size / 2 - size * 0.06,
        top: size * 0.32,
        child: Container(
          width: size * 0.12,
          height: size * 0.18,
          decoration: BoxDecoration(
            color: const Color(0xFF7B61FF),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildHandAccessory(
    String assetId,
    double armW,
    double armH,
    double bodyW,
    double size,
    BaseAvatarConfig config,
    AvatarAnimation anim,
    double idleBob,
  ) {
    if (assetId == 'hand_wand') {
      return Positioned(
        right: size / 2 - bodyW / 2 - armW - 5,
        top: size * 0.48 + armH * 0.5 + idleBob * 0.3,
        child: Transform.rotate(
          angle: 0.5,
          child: Icon(
            Icons.auto_fix_high,
            size: armW * 2,
            color: const Color(0xFFFFD700),
          ),
        ),
      );
    }
    if (assetId == 'hand_sword') {
      return Positioned(
        right: size / 2 - bodyW / 2 - armW - 5,
        top: size * 0.48 + armH * 0.4 + idleBob * 0.3,
        child: Icon(Icons.gavel, size: armW * 1.5, color: Colors.grey),
      );
    }
    if (assetId == 'hand_flag') {
      return Positioned(
        right: size / 2 - bodyW / 2 - armW - 5,
        top: size * 0.48 + armH * 0.3 + idleBob * 0.3,
        child: Icon(
          Icons.flag,
          size: armW * 1.5,
          color: const Color(0xFF7B61FF),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildPet(
    String assetId,
    double size,
    BaseAvatarConfig config,
    double idleBob,
  ) {
    final petSize = size * 0.18;
    final petColors = {
      'pet_panda': const Color(0xFFFFFFFF),
      'pet_puppy': const Color(0xFFD4A373),
      'pet_kitten': const Color(0xFFFFB6C1),
      'pet_dragon': const Color(0xFF4CAF50),
      'pet_bunny': const Color(0xFFE8E8E8),
      'pet_turtle': const Color(0xFF6B8E23),
      'pet_fox': const Color(0xFFFF8C00),
    };

    return Positioned(
      right: size * 0.05,
      bottom: size * 0.05,
      child: Container(
        width: petSize,
        height: petSize,
        decoration: BoxDecoration(
          color: petColors[assetId] ?? const Color(0xFFFFFFFF),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Center(
          child: Icon(
            assetId == 'pet_dragon'
                ? Icons.local_fire_department
                : assetId == 'pet_puppy'
                ? Icons.pets
                : assetId == 'pet_kitten'
                ? Icons.pets
                : assetId == 'pet_bunny'
                ? Icons.eco
                : assetId == 'pet_turtle'
                ? Icons.shield
                : assetId == 'pet_fox'
                ? Icons.whatshot
                : Icons.face,
            size: petSize * 0.5,
            color: Colors.grey.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildEffect(String assetId, double size, AvatarAnimation anim) {
    final effectColor = assetId == 'effect_fire'
        ? const Color(0xFFFF4444)
        : assetId == 'effect_sparkle'
        ? const Color(0xFFFFD700)
        : assetId == 'effect_rainbow'
        ? const Color(0xFF7B61FF)
        : const Color(0xFFFFD700);

    return Positioned(
      left: size * 0.1,
      top: size * 0.05,
      child: IgnorePointer(
        child: Container(
          width: size * 0.8,
          height: size * 0.9,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: effectColor.withValues(alpha: 0.3),
              width: 2,
            ),
          ),
          child: Center(
            child: Icon(
              assetId == 'effect_sparkle'
                  ? Icons.auto_awesome
                  : assetId == 'effect_fire'
                  ? Icons.local_fire_department
                  : assetId == 'effect_rainbow'
                  ? Icons.invert_colors
                  : Icons.star,
              size: size * 0.3,
              color: effectColor.withValues(alpha: 0.4),
            ),
          ),
        ),
      ),
    );
  }

  Color _getSkinColor(BaseAvatarConfig config, EquippedItems equipped) {
    if (equipped.skin.isNotEmpty) return _getSkinToneColor(equipped.skin);
    return config.skinColor;
  }

  Color _getSkinToneColor(String assetId) {
    switch (assetId) {
      case 'skin_fair':
        return const Color(0xFFF5D6C6);
      case 'skin_tan':
        return const Color(0xFFE8C5A0);
      case 'skin_olive':
        return const Color(0xFFD4A574);
      case 'skin_brown':
        return const Color(0xFFA0714F);
      case 'skin_dark':
        return const Color(0xFF6B4226);
      default:
        return const Color(0xFFF5D6C6);
    }
  }

  Color _getHairColor(String assetId) {
    return BaseAvatars.byId('zara').hairColor;
  }

  Color _getTopColor(String assetId) {
    switch (assetId) {
      case 'top_white_tee':
        return const Color(0xFFF5F5F5);
      case 'top_purple_hoodie':
        return const Color(0xFF7B61FF);
      case 'top_denim_jacket':
        return const Color(0xFF4A7C8E);
      case 'top_school':
        return const Color(0xFF8B4513);
      case 'top_jersey':
        return const Color(0xFF4FC3F7);
      case 'top_superhero':
        return const Color(0xFFEF4444);
      case 'top_winter_coat':
        return const Color(0xFF2C3E50);
      case 'top_festival_dress':
        return const Color(0xFFFF69B4);
      default:
        return const Color(0xFFF5F5F5);
    }
  }

  Color _getBottomColor(String assetId) {
    switch (assetId) {
      case 'bottom_jeans':
        return const Color(0xFF4A7C8E);
      case 'bottom_cargo':
        return const Color(0xFF8B8B83);
      case 'bottom_skirt':
        return const Color(0xFF6B8E9E);
      case 'bottom_shorts':
        return const Color(0xFF7CB342);
      case 'bottom_joggers':
        return const Color(0xFF333333);
      case 'bottom_kurta':
        return const Color(0xFFFFF8E1);
      default:
        return const Color(0xFF4A7C8E);
    }
  }

  Color _getShoeColor(String assetId) {
    switch (assetId) {
      case 'shoes_sneakers':
        return const Color(0xFFF5F5F5);
      case 'shoes_school':
        return const Color(0xFF2C3E50);
      case 'shoes_sandals':
        return const Color(0xFFFFB6C1);
      case 'shoes_running':
        return const Color(0xFF4FC3F7);
      case 'shoes_boots':
        return const Color(0xFF8B4513);
      default:
        return const Color(0xFFF5F5F5);
    }
  }
}

class _HairStyles {
  static _HairStyle getStyle(String assetId) {
    switch (assetId) {
      case 'hair_short_bob':
        return _HairStyle(width: 0.85, height: 0.35, offsetY: -0.05);
      case 'hair_long':
        return _HairStyle(width: 0.9, height: 0.6, offsetY: -0.05);
      case 'hair_curly':
        return _HairStyle(width: 0.95, height: 0.4, offsetY: -0.05);
      case 'hair_twintail':
        return _HairStyle(width: 0.8, height: 0.35, offsetY: -0.05);
      case 'hair_side_pony':
        return _HairStyle(width: 0.85, height: 0.3, offsetY: -0.05);
      case 'hair_braids':
        return _HairStyle(width: 0.85, height: 0.5, offsetY: -0.05);
      case 'hair_afro':
        return _HairStyle(width: 1.1, height: 0.4, offsetY: -0.08);
      case 'hair_spiky':
        return _HairStyle(width: 0.85, height: 0.35, offsetY: -0.06);
      case 'hair_pixie':
        return _HairStyle(width: 0.8, height: 0.28, offsetY: -0.04);
      case 'hair_messy':
        return _HairStyle(width: 0.88, height: 0.3, offsetY: -0.05);
      case 'hair_side_part':
        return _HairStyle(width: 0.82, height: 0.3, offsetY: -0.04);
      case 'hair_slick':
        return _HairStyle(width: 0.82, height: 0.28, offsetY: -0.04);
      case 'hair_faux_hawk':
        return _HairStyle(width: 0.78, height: 0.4, offsetY: -0.06);
      case 'hair_bowl':
        return _HairStyle(width: 0.9, height: 0.32, offsetY: -0.05);
      default:
        return _HairStyle(width: 0.85, height: 0.3, offsetY: -0.05);
    }
  }
}

class _HairStyle {
  final double width;
  final double height;
  final double offsetY;

  const _HairStyle({
    required this.width,
    required this.height,
    required this.offsetY,
  });
}
