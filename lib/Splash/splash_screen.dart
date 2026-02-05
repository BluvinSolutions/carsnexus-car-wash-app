import 'package:flutter/material.dart';
import 'package:voyzo/Splash/splash_view_model.dart';
import 'package:voyzo/Splash/widgets/splash_animation.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final SplashViewModel _viewModel = SplashViewModel();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SplashAnimation(
        onAnimationComplete: () {
          _viewModel.handleNavigationAfterAnimation(context);
        },
      ),
    );
  }
}
