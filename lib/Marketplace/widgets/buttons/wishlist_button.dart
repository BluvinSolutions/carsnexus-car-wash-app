import 'package:flutter/material.dart';
import 'package:voyzo/Widgets/pressable.dart';

/// Reusable wishlist toggle button
class WishlistButton extends StatelessWidget {
  final bool isWishlisted;
  final VoidCallback? onPressed;

  // Optional UI customization
  final double? size;
  final double? iconSize;
  final bool showShadow;

  const WishlistButton({
    super.key,
    required this.isWishlisted,
    this.onPressed,
    this.size,
    this.iconSize,
    this.showShadow = false,
  });

  @override
  Widget build(BuildContext context) {
    final double s = size ?? 32;
    final double iSize = iconSize ?? 16;

    Widget content = Pressable(
      borderRadius: BorderRadius.circular(8),
      child: IconButton(
        icon: Icon(
          isWishlisted ? Icons.favorite : Icons.favorite_border,
          size: iSize,
          color: isWishlisted ? Colors.red : Colors.grey,
        ),
        padding: EdgeInsets.zero,
        constraints: BoxConstraints(
          minWidth: s,
          minHeight: s,
        ),
        onPressed: onPressed,
      ),
    );

    if (showShadow) {
      content = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: content,
      );
    }

    return content;
  }
}
