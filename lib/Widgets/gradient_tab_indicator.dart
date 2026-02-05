import 'package:flutter/material.dart';
import '../Theme/gradients.dart';

/// Reusable gradient tab indicator for TabBar widgets
/// Uses AppGradients.primaryHorizontal for consistency
class GradientTabIndicator extends Decoration {
  final double borderRadius;

  const GradientTabIndicator({
    this.borderRadius = 12,
  });

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) {
    return _GradientTabPainter(borderRadius);
  }
}

class _GradientTabPainter extends BoxPainter {
  final double borderRadius;

  _GradientTabPainter(this.borderRadius);

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration cfg) {
    final Rect rect = offset & cfg.size!;
    final Paint paint = Paint()
      ..shader = AppGradients.primaryHorizontal.createShader(rect)
      ..style = PaintingStyle.fill;
    final RRect rRect = RRect.fromRectAndRadius(rect, Radius.circular(borderRadius));
    canvas.drawRRect(rRect, paint);
  }
}
