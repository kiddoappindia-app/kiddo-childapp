import 'package:flutter/material.dart';

class IconButtonGradient extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Gradient gradient;
  final double size;

  const IconButtonGradient({
    required this.icon,
    required this.onPressed,
    required this.gradient,
    this.size = 48,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: gradient,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.6),
      ),
    );
  }
}
