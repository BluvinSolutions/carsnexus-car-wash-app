import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class SplashAnimation extends StatelessWidget {
  final VoidCallback onAnimationComplete;

  const SplashAnimation({super.key, required this.onAnimationComplete});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        'assets/animations/sand_loading.json',
        repeat: false,
        onLoaded: (composition) {
          // Wait for duration then call complete callback
          Future.delayed(composition.duration, onAnimationComplete);
        },
      ),
    );
  }
}
