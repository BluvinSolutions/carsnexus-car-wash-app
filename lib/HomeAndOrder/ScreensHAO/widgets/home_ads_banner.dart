import 'dart:async';

import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Theme/theme.dart';

class HomeAdsBanner extends StatefulWidget {
  const HomeAdsBanner({super.key});

  @override
  State<HomeAdsBanner> createState() => _HomeAdsBannerState();
}

class _HomeAdsBannerState extends State<HomeAdsBanner> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  Timer? _autoScrollTimer;

  static const List<String> _ads = [
    'assets/home_ads/ad_1.png',
    'assets/home_ads/ad_2.png',
    'assets/home_ads/ad_3.png',
  ];

  @override
  void initState() {
    super.initState();

    // Auto-scroll every 4 seconds
    _autoScrollTimer = Timer.periodic(
      const Duration(seconds: 4),
          (_) {
        if (!_pageController.hasClients) return;

        int nextPage = _currentIndex + 1;
        if (nextPage >= _ads.length) {
          nextPage = 0;
        }

        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      },
    );
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 150,
          child: PageView.builder(
            controller: _pageController,
            itemCount: _ads.length,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
            },
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: AppBorderRadius.k12,
                  child: InkWell(
                    onTap: () {
                      // FUTURE: Navigate to vendor ad / campaign
                    },
                    child: Image.asset(
                      _ads[index],
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 10),

        // Page Indicator
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _ads.length,
                (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: _currentIndex == index ? 18 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: _currentIndex == index
                    ? AppColors.primary
                    : AppColors.primary.withOpacity(0.3),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
