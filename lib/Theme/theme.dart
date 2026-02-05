import 'package:flutter/cupertino.dart';
import 'package:voyzo/Theme/colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Typographies {
  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(
      fontSize: 57,
      fontWeight: FontWeight.w400,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      height: 64 / 57,
    ),
    displayMedium: TextStyle(
      fontSize: 45,
      fontWeight: FontWeight.w400,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      height: 52 / 45,
    ),
    displaySmall: TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w400,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      height: 44 / 36,
    ),
    headlineLarge: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w400,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      height: 40 / 32,
    ),
    headlineMedium: TextStyle(
      fontSize: 28,
      fontWeight: FontWeight.w400,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      height: 36 / 28,
    ),
    headlineSmall: TextStyle(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      height: 32 / 24,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w500,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      height: 28 / 22,
    ),
    titleMedium: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      letterSpacing: 0.0,
      height: 24 / 16,
    ),
    titleSmall: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      letterSpacing: 0.1,
      height: 20 / 14,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      letterSpacing: 0.1,
      height: 20 / 14,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      letterSpacing: 0.5,
      height: 16 / 12,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      letterSpacing: 0.5,
      height: 16 / 11,
    ),
    bodyLarge: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w400,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      letterSpacing: 0.5,
      height: 24 / 16,
    ),
    bodyMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      letterSpacing: 0.25,
      height: 20 / 14,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.bodyText,
      fontFeatures: [FontFeature.enable('lnum')],
      letterSpacing: 0.4,
      height: 16 / 12,
    ),
  );
}

class Amount {
  static const double screenMargin = 16;
}

class AppShadows {
  /// Subtle elevation for interactive elements
  static const List<BoxShadow> shadow1 = [
    BoxShadow(
      color: Color(0x0D000000),
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];

  /// Standard card elevation
  static const List<BoxShadow> shadow2 = [
    BoxShadow(
      color: Color(0x14000000),
      blurRadius: 8,
      offset: Offset(0, 2),
    ),
  ];

  /// Floating element elevation
  static const List<BoxShadow> shadow3 = [
    BoxShadow(
      color: Color(0x1F000000),
      blurRadius: 16,
      offset: Offset(0, 4),
    ),
  ];
}

class AppBorderRadius {
  static const BorderRadius k00 = BorderRadius.zero;
  static const BorderRadius k02 = BorderRadius.all(Radius.circular(2));
  static const BorderRadius k04 = BorderRadius.all(Radius.circular(4));
  static const BorderRadius k06 = BorderRadius.all(Radius.circular(6));
  static const BorderRadius k08 = BorderRadius.all(Radius.circular(8));
  static const BorderRadius k10 = BorderRadius.all(Radius.circular(10));
  static const BorderRadius k12 = BorderRadius.all(Radius.circular(12));
  static const Radius k16Radius = Radius.circular(16.0);
  static const BorderRadius k16 = BorderRadius.all(Radius.circular(16));
  static const BorderRadius k24 = BorderRadius.all(Radius.circular(24));
  static const BorderRadius k32 = BorderRadius.all(Radius.circular(32));
}

class AppButtonStyle {
  static ButtonStyle filledLarge = ButtonStyle(
    backgroundColor: WidgetStateProperty.all<Color>(AppColors.primary),
    foregroundColor: WidgetStateProperty.all<Color>(AppColors.white),
    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    elevation: WidgetStateProperty.all<double>(0),
    textStyle: WidgetStateProperty.all<TextStyle>(
      Typographies.textTheme.titleMedium!.copyWith(color: AppColors.white),
    ),
    padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
      const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
    ),
  );

  static ButtonStyle filledMedium = ButtonStyle(
    backgroundColor: WidgetStateProperty.all<Color>(AppColors.primary),
    foregroundColor: WidgetStateProperty.all<Color>(AppColors.white),
    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    elevation: WidgetStateProperty.all<double>(0),
    textStyle: WidgetStateProperty.all<TextStyle>(
      Typographies.textTheme.bodyMedium!.copyWith(color: AppColors.white),
    ),
    padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
      const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
    ),
  );

  static ButtonStyle filledSmall = ButtonStyle(
    backgroundColor: WidgetStateProperty.all<Color>(AppColors.primary),
    foregroundColor: WidgetStateProperty.all<Color>(AppColors.white),
    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    elevation: WidgetStateProperty.all<double>(0),
    textStyle: WidgetStateProperty.all<TextStyle>(
      Typographies.textTheme.bodySmall!.copyWith(color: AppColors.white),
    ),
    padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
      const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
    ),
  );

  static ButtonStyle outlinedLarge = ButtonStyle(
    backgroundColor: WidgetStateProperty.all<Color>(AppColors.transparent),
    foregroundColor: WidgetStateProperty.all<Color>(AppColors.primary),
    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
      const RoundedRectangleBorder(
        borderRadius: AppBorderRadius.k12,
        side: BorderSide(color: AppColors.stroke, width: 1.5),
      ),
    ),
    elevation: WidgetStateProperty.all<double>(0),
    textStyle: WidgetStateProperty.all<TextStyle>(
      Typographies.textTheme.titleMedium!.copyWith(color: AppColors.primary),
    ),
    padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
      const EdgeInsets.symmetric(vertical: 11, horizontal: 24),
    ),
  );

  static ButtonStyle outlinedMedium = ButtonStyle(
    backgroundColor: WidgetStateProperty.all<Color>(AppColors.transparent),
    foregroundColor: WidgetStateProperty.all<Color>(AppColors.primary),
    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
      const RoundedRectangleBorder(
        borderRadius: AppBorderRadius.k12,
        side: BorderSide(color: AppColors.stroke, width: 1.5),
      ),
    ),
    elevation: WidgetStateProperty.all<double>(0),
    textStyle: WidgetStateProperty.all<TextStyle>(
      Typographies.textTheme.bodyMedium!.copyWith(color: AppColors.primary),
    ),
    padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
      const EdgeInsets.symmetric(vertical: 9, horizontal: 20),
    ),
  );

  static ButtonStyle outlinedSmall = ButtonStyle(
    backgroundColor: WidgetStateProperty.all<Color>(AppColors.transparent),
    foregroundColor: WidgetStateProperty.all<Color>(AppColors.primary),
    shape: WidgetStateProperty.all<RoundedRectangleBorder>(
      const RoundedRectangleBorder(
        borderRadius: AppBorderRadius.k12,
        side: BorderSide(color: AppColors.stroke, width: 1.5),
      ),
    ),
    elevation: WidgetStateProperty.all<double>(0),
    textStyle: WidgetStateProperty.all<TextStyle>(
      Typographies.textTheme.bodySmall!.copyWith(color: AppColors.primary),
    ),
    padding: WidgetStateProperty.all<EdgeInsetsGeometry>(
      const EdgeInsets.symmetric(vertical: 7, horizontal: 16),
    ),
  );

  static ButtonStyle textSmall = TextButton.styleFrom(
    foregroundColor: AppColors.primary,
    textStyle: Typographies.textTheme.bodySmall!.copyWith(
      color: AppColors.primary,
    ),
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
  );

  static ButtonStyle textLarge = TextButton.styleFrom(
    foregroundColor: AppColors.primary,
    textStyle: Typographies.textTheme.bodyLarge!.copyWith(
      color: AppColors.primary,
    ),
    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
  );
}

class AppInputDecoration {
  InputDecoration searchField = const InputDecoration();
}

class DrawerListTileThemeData {
  static ListTileThemeData inactive = ListTileThemeData(
    tileColor: AppColors.transparent,
    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    shape: const RoundedRectangleBorder(borderRadius: AppBorderRadius.k04),
    titleTextStyle: Typographies.textTheme.titleMedium!.copyWith(
      color: AppColors.subText,
    ),
    leadingAndTrailingTextStyle: Typographies.textTheme.titleMedium!.copyWith(
      color: AppColors.subText,
    ),
    iconColor: AppColors.icon,
  );

  static ListTileThemeData active = ListTileThemeData(
    tileColor: AppColors.primary50,
    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    shape: const RoundedRectangleBorder(borderRadius: AppBorderRadius.k04),
    titleTextStyle: Typographies.textTheme.titleMedium!.copyWith(
      color: AppColors.primary,
    ),
    leadingAndTrailingTextStyle: Typographies.textTheme.titleMedium!.copyWith(
      color: AppColors.primary,
    ),
    iconColor: AppColors.primary,
  );
}

class CustomTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: false,
    fontFamily: GoogleFonts.raleway().fontFamily,
    fontFamilyFallback: const <String>['Raleway'],
    cupertinoOverrideTheme: const CupertinoThemeData(
      brightness: Brightness.light,
    ),
    primaryColor: AppColors.primary,
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: CupertinoPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      },
    ),

    /// **FIXED ColorScheme with proper surface/onSurface**
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      error: AppColors.error,
      surface: AppColors.white,
      onSurface: AppColors.bodyText,
    ),

    drawerTheme: const DrawerThemeData(
      elevation: 0,
      backgroundColor: AppColors.white,
    ),
    textTheme: Typographies.textTheme,

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: AppButtonStyle.filledLarge,
    ),
    textButtonTheme: TextButtonThemeData(
      style: AppButtonStyle.textSmall,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all<Color>(AppColors.white),
      trackColor: WidgetStateProperty.all<Color>(AppColors.primary),
    ),
    dropdownMenuTheme: DropdownMenuThemeData(
      textStyle: Typographies.textTheme.bodyMedium!,
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.stroke, width: 1),
        borderRadius: AppBorderRadius.k06,
      ),
      enabledBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.stroke, width: 1),
        borderRadius: AppBorderRadius.k06,
      ),
      focusedBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.primary, width: 2),
        borderRadius: AppBorderRadius.k06,
      ),
      errorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.error, width: 1),
        borderRadius: AppBorderRadius.k06,
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderSide: BorderSide(color: AppColors.error, width: 2),
        borderRadius: AppBorderRadius.k06,
      ),
      labelStyle: Typographies.textTheme.bodyMedium!.copyWith(
        color: AppColors.subText,
      ),
      floatingLabelStyle: Typographies.textTheme.bodyMedium!.copyWith(
        color: AppColors.primary,
      ),
      hintStyle: Typographies.textTheme.bodySmall!.copyWith(
        color: AppColors.subText,
      ),
      errorStyle: Typographies.textTheme.bodySmall!.copyWith(
        color: AppColors.error,
      ),
      helperStyle: Typographies.textTheme.bodySmall!.copyWith(
        color: AppColors.subText,
      ),
      contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 15),
      errorMaxLines: 1,
      iconColor: AppColors.primary,
      prefixIconColor: AppColors.icon,
      suffixIconColor: AppColors.icon,
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.all<Color>(AppColors.primary),
    ),
    tabBarTheme: TabBarThemeData(
      labelColor: AppColors.white,
      unselectedLabelColor: AppColors.subText,
      labelStyle: Typographies.textTheme.labelLarge,
      unselectedLabelStyle: Typographies.textTheme.labelLarge!.copyWith(
        color: AppColors.subText,
      ),
      indicator: const BoxDecoration(
        borderRadius: AppBorderRadius.k10,
        color: AppColors.primary,
      ),
      indicatorSize: TabBarIndicatorSize.tab,
      labelPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
      splashFactory: NoSplash.splashFactory,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.primary,
      foregroundColor: AppColors.white,
    ),
    listTileTheme: ListTileThemeData(
      tileColor: AppColors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      titleTextStyle: Typographies.textTheme.titleMedium!,
      subtitleTextStyle: Typographies.textTheme.bodyMedium!.copyWith(
        color: AppColors.subText,
      ),
      iconColor: AppColors.icon,
      leadingAndTrailingTextStyle: Typographies.textTheme.labelMedium!.copyWith(
        color: AppColors.subText,
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.stroke,
      thickness: 1,
      indent: Amount.screenMargin,
      endIndent: Amount.screenMargin,
    ),
    checkboxTheme: CheckboxThemeData(
      shape: const RoundedRectangleBorder(borderRadius: AppBorderRadius.k04),
      checkColor: WidgetStateProperty.all(AppColors.white),
      fillColor: WidgetStateProperty.all(AppColors.primary),
    ),
    textSelectionTheme: TextSelectionThemeData(
      selectionColor: AppColors.primary.withOpacity(0.3),
      cursorColor: AppColors.primary,
      selectionHandleColor: AppColors.primary,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: const IconThemeData(
        color: AppColors.icon,
        size: 24,
      ),
      actionsIconTheme: const IconThemeData(color: AppColors.icon),
      titleTextStyle: Typographies.textTheme.displaySmall!.copyWith(
        color: AppColors.accent,
        fontSize: 16,
        fontWeight: FontWeight.bold,
      ),
    ),
    scaffoldBackgroundColor: AppColors.background,
    dialogTheme: const DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: AppBorderRadius.k16),
      actionsPadding: EdgeInsets.symmetric(horizontal: 50),
    ),
  );
}
