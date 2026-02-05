import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/pressable.dart';

/// Reusable "Move to Cart" button for wishlist items
/// Displays as an expanded outlined button
class MoveToCartButton extends StatelessWidget {
  /// Callback when button is tapped
  final VoidCallback? onPressed;

  const MoveToCartButton({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Pressable(
        borderRadius: BorderRadius.circular(8),
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 6),
            side: const BorderSide(color: AppColors.primary),
          ),
          child: Text(
            'Move to Cart',
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
