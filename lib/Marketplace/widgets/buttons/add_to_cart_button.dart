import 'package:flutter/material.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:voyzo/Widgets/pressable.dart';

/// Reusable "Add to Cart" action button for products
/// Displays as an elevated button with shopping cart icon and "Add" label
class AddToCartButton extends StatelessWidget {
  /// Callback when button is tapped
  final VoidCallback? onPressed;

  /// Optional styling overrides
  final double? height;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final double? elevation;
  final double? fontSize;
  final double? iconsize;

  const AddToCartButton({
    super.key,
    this.onPressed,
    this.height,
    this.width,
    this.padding,
    this.borderRadius,
    this.elevation,
    this.fontSize,
    this.iconsize,
  });

  @override
  Widget build(BuildContext context) {
    final br = borderRadius ?? 8.0;
    final btnPadding = padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 6);
    final txtSize = fontSize ?? 11.0;

    Widget button = Pressable(
      borderRadius: BorderRadius.circular(br),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(Icons.add_shopping_cart, size: iconsize),
        label: Text(
          'Add',
          style: TextStyle(fontSize: txtSize),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          padding: btnPadding,
          minimumSize: const Size(0, 0),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(br)),
          elevation: elevation,
        ),
      ),
    );

    // If a custom elevation is provided, add a soft BoxShadow behind the button
    if (elevation != null) {
      button = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(br),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: button,
      );
    }

    // Preserve original behavior: when no explicit size provided, keep Expanded
    if (width == null && height == null) {
      return Expanded(child: button);
    }

    return SizedBox(width: width, height: height, child: button);
  }
}
