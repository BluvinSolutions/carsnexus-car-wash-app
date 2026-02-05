import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/Theme/colors.dart';

/// Reusable quantity adjustment controls for cart items
/// Displays quantity with increment (+) and decrement (-) buttons
class QuantityControls extends StatelessWidget {
  /// Current quantity to display
  final int quantity;

  /// Callback when decrement button (-) is tapped
  final VoidCallback? onDecrement;

  /// Callback when increment button (+) is tapped
  final VoidCallback? onIncrement;

  const QuantityControls({
    super.key,
    required this.quantity,
    this.onDecrement,
    this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Decrement button
        IconButton(
          icon: const Icon(Icons.remove, size: 14),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: onDecrement,
        ),

        // Quantity display
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            '$quantity',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.bodyText,
            ),
          ),
        ),

        // Increment button
        IconButton(
          icon: const Icon(Icons.add, size: 14),
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          onPressed: onIncrement,
        ),
      ],
    );
  }
}
