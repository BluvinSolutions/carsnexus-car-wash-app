import 'package:introduction_screen/introduction_screen.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter/material.dart';
import 'package:voyzo/main.dart';
import 'package:voyzo/Constants/keys_values.dart';
import 'package:voyzo/Constants/preference_utility.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    const pageDecoration = PageDecoration(
      bodyAlignment: Alignment.center,
      titlePadding: EdgeInsets.only(top: 16),
      contentMargin: EdgeInsets.only(top: 16),
      imagePadding: EdgeInsets.only(bottom: 24),

      titleTextStyle: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1D1D27),
      ),
      bodyTextStyle: TextStyle(
        fontSize: 16,
        color: Color(0xFF7A7A8A),
      ),
    );

    return IntroductionScreen(
      globalBackgroundColor: const Color(0xFFEFFFFB), // Soft teal tint
      globalHeader: SizedBox(height: MediaQuery.of(context).size.height * 0.10),


      pages: [

        PageViewModel(
          titleWidget: const SizedBox.shrink(),
          decoration: pageDecoration,
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.30,
                child: Lottie.asset('assets/animations/Location.json'),
              ),
              const SizedBox(height: 40),
              const Text(
                'Find Nearby Car Services',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D1D27),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Discover trusted workshops and doorstep services around you.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF7A7A8A),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),

        PageViewModel(
          titleWidget: const SizedBox.shrink(),
          decoration: pageDecoration,
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.30,
                child: Lottie.asset('assets/animations/Appointment booking with smartphone.json'),
              ),
              const SizedBox(height: 40),
              const Text(
                'Compare Packages & Book Easily',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D1D27),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Transparent pricing, secure payments, and real-time booking updates.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF7A7A8A),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),

        PageViewModel(
          titleWidget: const SizedBox.shrink(),
          decoration: pageDecoration,
          bodyWidget: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: MediaQuery.of(context).size.height * 0.30,
                child: Lottie.asset('assets/animations/Car Services.json'),
              ),
              const SizedBox(height: 40),
              const Text(
                'Get Professional Service',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D1D27),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'From car wash to detailing — we handle it with care.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF7A7A8A),
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),

      ],


      showNextButton: true,
      showSkipButton: true,

      skip: const Text('Skip', style: TextStyle(color: Color(0xFF7A7A8A))),
      next: const Icon(Icons.arrow_forward, color: Color(0xFF1D1D27)),
      done: const Text(
        'Get Started',
        style: TextStyle(color: Color(0xFF1D1D27), fontWeight: FontWeight.bold),
      ),

      onDone: () async {
        // Mark onboarding as completed (support both keys for compatibility)
        await SharedPreferenceUtil.putBool(PrefKey.isOnboardingCompleted, true);
        await SharedPreferenceUtil.putBool(PrefKey.hasSeenOnboarding, true);
        navigatorKey.currentState?.pushReplacement(
          MaterialPageRoute(builder: (_) => const AuthGate()),
        );
      },

      onSkip: () async {
        // Treat Skip as completion so onboarding won't show again
        await SharedPreferenceUtil.putBool(PrefKey.isOnboardingCompleted, true);
        await SharedPreferenceUtil.putBool(PrefKey.hasSeenOnboarding, true);
        navigatorKey.currentState?.pushReplacement(
          MaterialPageRoute(builder: (_) => const AuthGate()),
        );
      },

      dotsDecorator: DotsDecorator(
        size: const Size(10, 10),
        activeSize: const Size(22, 10),
        activeColor: const Color(0xFF68C1B7),
        color: const Color(0xFFD9D9D9),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25),
        ),
      ),
    );
  }
}
