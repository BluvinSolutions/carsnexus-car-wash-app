import 'package:flutter/material.dart';

class AppColors {
  // ============ Primary Palette ============
  static const Color primary = Color(0xFF4E65FF); // Primary-500 - Main color
  static const Color primary50 = Color(0xFFF0F4FF); // Updated: lighter primary
  static const Color primaryContainer = Color(0xFFE6EFFD); // Primary-50 alternative
  
  // ============ Secondary & Neutral ============
  static const Color secondary = Color(0xFF1F2937); // Updated: softer dark gray
  static const Color accent = Color(0xFF1F2937); // Updated: match secondary
  
  // ============ Semantic Colors ============
  static const Color success = Color(0xFF059669); // Updated: modern green
  static const Color error = Color(0xFFDC2626); // Updated: modern red
  static const Color warningHigh = Color(0xFFDC2626); // Sync with error
  static const Color warningMedium = Color(0xFFF59E0B); // Updated: modern amber
  static const Color cancel = Color(0xFFF87171); // Updated: lighter red
  static const Color complete = Color(0xFF10B981); // Updated: modern teal
  
  // ============ Text & Typography ============
  static const Color bodyText = Color(0xFF111827); // Updated: softer black
  static const Color subText = Color(0xFF6B7280); // Updated: softer gray
  static const Color icon = Color(0xFF6B7280); // Sync with subText
  
  // ============ Surfaces & Backgrounds ============
  static const Color background = Color(0xFFFAFBFC); // Updated: premium soft white
  static const Color surface = Color(0xFFFFFFFF); // Updated: white (was black)
  static const Color surfaceContainer = Color(0xFFF3F4F6); // New: light container
  static const Color surfaceDim = Color(0xFFE5E7EB); // New: dimmed surface
  
  // ============ Borders & Strokes ============
  static const Color stroke = Color(0xFFE5E7EB); // Updated: lighter border
  static const Color strokeVariant = Color(0xFFD1D5DB); // New: secondary border
  
  // ============ State Colors ============
  static const Color current = Color(0xFFDEF7FE); // Updated: softer current state
  
  // ============ Utility Colors ============
  static const Color white = Color(0xFFFFFFFF);
  static const Color transparent = Color(0x00000000);
  
  // ============ Opacity Helpers ============
  static const double disabledOpacity = 0.38;
  static const double hoverOpacity = 0.08;
  static const double focusOpacity = 0.12;
  static const double dragOpacity = 0.16;
}
