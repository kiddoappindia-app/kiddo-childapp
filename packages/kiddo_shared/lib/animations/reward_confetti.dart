import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

/// A reusable reward confetti animation using Lottie.
class RewardConfetti extends StatelessWidget {
  final double width;
  final double height;

  const RewardConfetti({
    this.width = 200,
    this.height = 200,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LottieBuilder.asset(
      'assets/animations/confetti.json',
      width: width,
      height: height,
      repeat: false,
      animate: true,
    );
  }
}
