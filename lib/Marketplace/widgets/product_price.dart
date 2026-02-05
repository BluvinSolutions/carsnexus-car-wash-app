import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:voyzo/Theme/colors.dart';

/// Reusable product price display widget
/// Formats numeric price with rupee symbol and applies consistent styling
class ProductPrice extends StatelessWidget {
  /// The numeric price to display
  final double price;

  /// Optional custom text style (uses default if not provided)
  /// If provided, overrides all default styling
  final TextStyle? style;

  /// Optional label prefix (e.g., "Subtotal: " or "Base: ")
  final String? prefix;

  const ProductPrice({
    super.key,
    required this.price,
    this.style,
    this.prefix,
  });

  /// Default style for product prices
  TextStyle get _defaultStyle => GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
      );

  /// Format price with rupee symbol and 2 decimal places
  String get _formattedPrice => '₹${price.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final displayText = prefix != null ? '$prefix$_formattedPrice' : _formattedPrice;

    return Text(
      displayText,
      style: style ?? _defaultStyle,
    );
  }
}
