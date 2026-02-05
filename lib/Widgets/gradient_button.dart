import 'package:flutter/material.dart';
import '../Theme/gradients.dart';

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onTap; // ← changed to nullable for disabled
  final double borderRadius;
  final double height;
  final EdgeInsets padding;

  const GradientButton({
    super.key,
    required this.text,
    required this.onTap,
    this.borderRadius = 24,
    this.height = 55,
    this.padding = const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
  });

  @override
  Widget build(BuildContext context) {
    final bool isDisabled = onTap == null;

    return Opacity(
      opacity: isDisabled ? 0.5 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Container(
          height: height,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: isDisabled
                ? null
                : AppGradients.primaryHorizontal, // no gradient when disabled
            color: isDisabled
                ? Colors.grey.shade300
                : null, // fallback background when disabled
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          alignment: Alignment.center,
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
