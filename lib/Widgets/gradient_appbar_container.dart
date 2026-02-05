import 'package:flutter/material.dart';
import '../Theme/gradients.dart';

class GradientAppBarContainer extends StatelessWidget {
  final Widget child;
  final double? height;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const GradientAppBarContainer({
    super.key,
    required this.child,
    this.height,
    this.borderRadius = 0,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        gradient: AppGradients.primaryHorizontal,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(borderRadius),
          bottomRight: Radius.circular(borderRadius),
        ),
      ),
      child: child,
    );
  }
}
