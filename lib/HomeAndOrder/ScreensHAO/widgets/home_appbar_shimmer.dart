import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:voyzo/Theme/theme.dart';

import '../../../Theme/colors.dart';

class HomeAppBarShimmer extends StatelessWidget {
  const HomeAppBarShimmer({super.key});

  Widget _bar({double width = 100, double height = 12}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }

  Widget _circle({double size = 40}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        shape: BoxShape.circle,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      direction: const ShimmerDirection.fromLTRB(),
      child: Container(
        color: AppColors.primary50, // match AppColors.primary50 if needed
        padding: const EdgeInsets.only(
          left: Amount.screenMargin,
          right: Amount.screenMargin,
          top: 24,
          bottom: 12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      _circle(size: 18),
                      const SizedBox(width: 6),
                      _bar(width: 100, height: 12),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _bar(width: 160, height: 12),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _circle(size: 40),
          ],
        ),
      ),
    );
  }
}
