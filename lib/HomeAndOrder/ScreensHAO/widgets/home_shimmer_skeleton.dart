import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:voyzo/Theme/theme.dart';

class HomeShimmerSkeleton extends StatelessWidget {
  const HomeShimmerSkeleton({super.key});

  Widget _bar({double width = 100, double height = 12, BorderRadius? radius}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: radius ?? BorderRadius.circular(8),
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
      interval: const Duration(milliseconds: 0),
      color: Colors.grey.shade300,
      colorOpacity: 1,
      enabled: true,
      direction: const ShimmerDirection.fromLTRB(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(
          left: Amount.screenMargin,
          right: Amount.screenMargin,
          top: Amount.screenMargin,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            /// Search Bar
            _bar(width: double.infinity, height: 48, radius: BorderRadius.circular(12)),
            const SizedBox(height: 24),

            /// Quick Services title row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _bar(width: 140, height: 16),
                _bar(width: 60, height: 14),
              ],
            ),

            const SizedBox(height: 16),

            /// Quick Services grid (8 items)
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 8,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemBuilder: (_, __) {
                return Column(
                  children: [
                    _circle(size: 48),
                    const SizedBox(height: 6),
                    _bar(width: 50, height: 10),
                    const SizedBox(height: 4),
                    _bar(width: 40, height: 10),
                  ],
                );
              },
            ),

            const SizedBox(height: 32),

            /// Popular Service Centers title
            _bar(width: 200, height: 16),
            const SizedBox(height: 16),

            /// Popular Service Placeholder (Option A)
            _bar(width: double.infinity, height: 180, radius: BorderRadius.circular(12)),

            const SizedBox(height: 32),

            /// Best Shops Title Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _bar(width: 140, height: 16),
                _bar(width: 60, height: 14),
              ],
            ),

            const SizedBox(height: 16),

            /// Best Shops list (3 items)
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: 3,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (_, __) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _bar(width: 60, height: 60, radius: BorderRadius.circular(8)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _bar(width: 120, height: 14),
                          const SizedBox(height: 6),
                          _bar(width: 200, height: 12),
                          const SizedBox(height: 6),
                          _bar(width: 160, height: 12),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
