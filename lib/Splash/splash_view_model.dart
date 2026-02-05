import 'package:voyzo/Constants/keys_values.dart';
import 'package:voyzo/Constants/preference_utility.dart';
import 'package:voyzo/Onboarding/onboarding_screen.dart';
import 'package:voyzo/main.dart';
import 'package:flutter/material.dart';

class SplashViewModel {
  Future<void> handleNavigationAfterAnimation(BuildContext context) async {
    // Ensure preferences are initialized
    await SharedPreferenceUtil.getInstance();

    // Check onboarding completion (support both keys for backward compatibility)
    bool onboardingDone = SharedPreferenceUtil.getBool(
      PrefKey.isOnboardingCompleted,
      defValue: false,
    ) ||
        SharedPreferenceUtil.getBool(
      PrefKey.hasSeenOnboarding,
      defValue: false,
    );

    if (!onboardingDone) {
      navigatorKey.currentState?.pushReplacement(
        MaterialPageRoute(builder: (_) => const OnboardingScreen()),
      );
      return;
    }

    // If onboarding is completed, continue to AuthGate which handles login state
    navigatorKey.currentState?.pushReplacement(
      MaterialPageRoute(builder: (_) => const AuthGate()),
    );
  }
}

