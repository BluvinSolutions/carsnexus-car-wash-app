import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/Widgets/pressable.dart';

/// Reusable remove action button for products
/// Can be used across multiple contexts (wishlist, cart)
/// Displays as a text button with delete icon
class RemoveButton extends StatelessWidget {
  /// Callback when button is tapped
  final VoidCallback? onPressed;

  /// Optional custom label (defaults to "Remove")
  final String? label;

  const RemoveButton({
    super.key,
    this.onPressed,
    this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      borderRadius: BorderRadius.circular(8),
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.delete_outline, size: 14),
        label: Text(
          label ?? 'Remove',
          style: GoogleFonts.poppins(fontSize: 10),
        ),
      ),
    );
  }
}
