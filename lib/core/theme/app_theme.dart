import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// App Theme Configuration
class AppTheme {
  // Private constructor to prevent instantiation
  AppTheme._();

  /// Light Theme Configuration
  static ThemeData get lightTheme {
    return ThemeData(
      // Basic Theme Properties
      useMaterial3: true,
      brightness: Brightness.light,

      // Color Scheme
      colorScheme: const ColorScheme(
        brightness: Brightness.light,
        primary: LightThemeColors.primary,
        onPrimary: LightThemeColors.onPrimary,
        primaryContainer: LightThemeColors.primaryContainer,
        onPrimaryContainer: LightThemeColors.onPrimaryContainer,
        secondary: Color.fromARGB(255, 28, 32, 28),
        onSecondary: LightThemeColors.onSecondary,
        secondaryContainer: LightThemeColors.secondaryContainer,
        onSecondaryContainer: LightThemeColors.onSecondaryContainer,
        tertiary: AppColors.accentGreen,
        onTertiary: AppColors.white,
        tertiaryContainer: AppColors.lightGreen,
        onTertiaryContainer: AppColors.primaryGreenDark,
        error: AppColors.error,
        onError: AppColors.white,
        errorContainer: AppColors.errorLight,
        onErrorContainer: AppColors.errorDark,
        background: LightThemeColors.background,
        onBackground: LightThemeColors.onBackground,
        surface: LightThemeColors.surface,
        onSurface: LightThemeColors.onSurface,
        surfaceVariant: LightThemeColors.surfaceVariant,
        onSurfaceVariant: LightThemeColors.onSurfaceVariant,
        outline: LightThemeColors.outline,
        outlineVariant: LightThemeColors.outlineVariant,
        shadow: LightThemeColors.shadow,
        scrim: AppColors.black,
        inverseSurface: AppColors.grey800,
        onInverseSurface: AppColors.grey100,
        inversePrimary: AppColors.lightGreen,
        surfaceTint: LightThemeColors.surfaceTint,
      ),

      // Typography
      textTheme: _buildTextTheme(Brightness.light),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        // backgroundColor: LightThemeColors.appBarBackground,
        foregroundColor: LightThemeColors.appBarForeground,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: LightThemeColors.shadow,
        surfaceTintColor: LightThemeColors.surfaceTint,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: LightThemeColors.appBarForeground,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),

      // Scaffold Theme
      scaffoldBackgroundColor: LightThemeColors.background,

      // Card Theme
      cardTheme: CardThemeData(
        color: LightThemeColors.cardBackground,
        elevation: 2,
        shadowColor: LightThemeColors.cardShadow,
        surfaceTintColor: LightThemeColors.surfaceTint,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // Bottom Navigation Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: LightThemeColors.bottomNavBackground,
        selectedItemColor: LightThemeColors.bottomNavSelected,
        unselectedItemColor: LightThemeColors.bottomNavUnselected,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LightThemeColors.inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LightThemeColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: LightThemeColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: LightThemeColors.inputFocusedBorder,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        hintStyle: GoogleFonts.inter(
          color: LightThemeColors.inputHint,
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.inter(
          color: LightThemeColors.inputText,
          fontSize: 14,
        ),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LightThemeColors.buttonPrimary,
          foregroundColor: LightThemeColors.buttonText,
          elevation: 2,
          shadowColor: LightThemeColors.shadow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: LightThemeColors.buttonSecondaryText,
          side: const BorderSide(color: LightThemeColors.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: LightThemeColors.primary,
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),

      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: LightThemeColors.divider,
        thickness: 1,
        space: 1,
      ),

      // Icon Theme
      iconTheme: const IconThemeData(
        color: LightThemeColors.onSurface,
        size: 24,
      ),

      // Primary Icon Theme
      primaryIconTheme: const IconThemeData(
        color: LightThemeColors.primary,
        size: 24,
      ),

      // Floating Action Button Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: LightThemeColors.primary,
        foregroundColor: LightThemeColors.onPrimary,
        elevation: 6,
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return LightThemeColors.primary;
          }
          return LightThemeColors.outline;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return LightThemeColors.primaryContainer;
          }
          return LightThemeColors.surfaceVariant;
        }),
      ),

      // Checkbox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return LightThemeColors.primary;
          }
          return Colors.transparent;
        }),
        checkColor: MaterialStateProperty.all(LightThemeColors.onPrimary),
      ),

      // Radio Theme
      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return LightThemeColors.primary;
          }
          return LightThemeColors.outline;
        }),
      ),

      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: LightThemeColors.primary,
        linearTrackColor: LightThemeColors.surfaceVariant,
        circularTrackColor: LightThemeColors.surfaceVariant,
      ),

      // Snackbar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.grey800,
        contentTextStyle: GoogleFonts.inter(
          color: AppColors.white,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Dark Theme Configuration
  static ThemeData get darkTheme {
    return ThemeData(
      // Basic Theme Properties
      useMaterial3: true,
      brightness: Brightness.dark,

      // Color Scheme
      colorScheme: const ColorScheme(
        brightness: Brightness.dark,
        primary: DarkThemeColors.primary,
        onPrimary: DarkThemeColors.onPrimary,
        primaryContainer: DarkThemeColors.primaryContainer,
        onPrimaryContainer: DarkThemeColors.onPrimaryContainer,
        secondary: DarkThemeColors.secondary,
        onSecondary: DarkThemeColors.onSecondary,
        secondaryContainer: DarkThemeColors.secondaryContainer,
        onSecondaryContainer: DarkThemeColors.onSecondaryContainer,
        tertiary: AppColors.lightGreen,
        onTertiary: AppColors.black,
        tertiaryContainer: AppColors.primaryGreenLight,
        onTertiaryContainer: AppColors.paleGreen,
        error: AppColors.errorLight,
        onError: AppColors.black,
        errorContainer: AppColors.errorDark,
        onErrorContainer: AppColors.errorLight,
        background: DarkThemeColors.background,
        onBackground: DarkThemeColors.onBackground,
        surface: DarkThemeColors.surface,
        onSurface: DarkThemeColors.onSurface,
        surfaceVariant: DarkThemeColors.surfaceVariant,
        onSurfaceVariant: DarkThemeColors.onSurfaceVariant,
        outline: DarkThemeColors.outline,
        outlineVariant: DarkThemeColors.outlineVariant,
        shadow: DarkThemeColors.shadow,
        scrim: AppColors.black,
        inverseSurface: AppColors.grey100,
        onInverseSurface: AppColors.grey800,
        inversePrimary: AppColors.primaryGreen,
        surfaceTint: DarkThemeColors.surfaceTint,
      ),

      // Typography
      textTheme: _buildTextTheme(Brightness.dark),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: DarkThemeColors.appBarBackground,
        foregroundColor: DarkThemeColors.appBarForeground,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: DarkThemeColors.shadow,
        surfaceTintColor: DarkThemeColors.surfaceTint,
        titleTextStyle: GoogleFonts.inter(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: DarkThemeColors.appBarForeground,
        ),
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
      ),

      // Scaffold Theme
      scaffoldBackgroundColor: DarkThemeColors.background,

      // Card Theme
      cardTheme: CardThemeData(
        color: DarkThemeColors.cardBackground,
        elevation: 2,
        shadowColor: DarkThemeColors.cardShadow,
        surfaceTintColor: DarkThemeColors.surfaceTint,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),

      // Bottom Navigation Theme
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: DarkThemeColors.bottomNavBackground,
        selectedItemColor: DarkThemeColors.bottomNavSelected,
        unselectedItemColor: DarkThemeColors.bottomNavUnselected,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        unselectedLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: DarkThemeColors.inputFill,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: DarkThemeColors.inputBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: DarkThemeColors.inputBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: DarkThemeColors.inputFocusedBorder,
            width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.errorLight),
        ),
        hintStyle: GoogleFonts.inter(
          color: DarkThemeColors.inputHint,
          fontSize: 14,
        ),
        labelStyle: GoogleFonts.inter(
          color: DarkThemeColors.inputText,
          fontSize: 14,
        ),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: DarkThemeColors.buttonPrimary,
          foregroundColor: DarkThemeColors.buttonText,
          elevation: 2,
          shadowColor: DarkThemeColors.shadow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: DarkThemeColors.buttonSecondaryText,
          side: const BorderSide(color: DarkThemeColors.outline),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: DarkThemeColors.primary,
          textStyle: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),

      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: DarkThemeColors.divider,
        thickness: 1,
        space: 1,
      ),

      // Icon Theme
      iconTheme: const IconThemeData(
        color: DarkThemeColors.onSurface,
        size: 24,
      ),

      // Primary Icon Theme
      primaryIconTheme: const IconThemeData(
        color: DarkThemeColors.primary,
        size: 24,
      ),

      // Floating Action Button Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: DarkThemeColors.primary,
        foregroundColor: DarkThemeColors.onPrimary,
        elevation: 6,
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return DarkThemeColors.primary;
          }
          return DarkThemeColors.outline;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return DarkThemeColors.primaryContainer;
          }
          return DarkThemeColors.surfaceVariant;
        }),
      ),

      // Checkbox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return DarkThemeColors.primary;
          }
          return Colors.transparent;
        }),
        checkColor: MaterialStateProperty.all(DarkThemeColors.onPrimary),
      ),

      // Radio Theme
      radioTheme: RadioThemeData(
        fillColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return DarkThemeColors.primary;
          }
          return DarkThemeColors.outline;
        }),
      ),

      // Progress Indicator Theme
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: DarkThemeColors.primary,
        linearTrackColor: DarkThemeColors.surfaceVariant,
        circularTrackColor: DarkThemeColors.surfaceVariant,
      ),

      // Snackbar Theme
      snackBarTheme: SnackBarThemeData(
        backgroundColor: DarkThemeColors.surfaceContainer,
        contentTextStyle: GoogleFonts.inter(
          color: DarkThemeColors.onSurface,
          fontSize: 14,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  /// Build Text Theme for given brightness
  static TextTheme _buildTextTheme(Brightness brightness) {
    final Color textColor = brightness == Brightness.light
        ? LightThemeColors.onSurface
        : DarkThemeColors.onSurface;

    final Color textSecondaryColor = brightness == Brightness.light
        ? LightThemeColors.onSurfaceVariant
        : DarkThemeColors.onSurfaceVariant;

    return TextTheme(
      // Display Styles
      displayLarge: GoogleFonts.inter(
        fontSize: 57,
        fontWeight: FontWeight.w400,
        letterSpacing: -0.25,
        color: textColor,
      ),
      displayMedium: GoogleFonts.inter(
        fontSize: 45,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: textColor,
      ),
      displaySmall: GoogleFonts.inter(
        fontSize: 36,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: textColor,
      ),

      // Headline Styles
      headlineLarge: GoogleFonts.inter(
        fontSize: 32,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
      ),
      headlineMedium: GoogleFonts.inter(
        fontSize: 28,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
      ),
      headlineSmall: GoogleFonts.inter(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
      ),

      // Title Styles
      titleLarge: GoogleFonts.inter(
        fontSize: 22,
        fontWeight: FontWeight.w600,
        letterSpacing: 0,
        color: textColor,
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.15,
        color: textColor,
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: textColor,
      ),

      // Label Styles
      labelLarge: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: textColor,
      ),
      labelMedium: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: textColor,
      ),
      labelSmall: GoogleFonts.inter(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
        color: textColor,
      ),

      // Body Styles
      bodyLarge: GoogleFonts.inter(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.15,
        color: textColor,
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.25,
        color: textColor,
      ),
      bodySmall: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.4,
        color: textSecondaryColor,
      ),
    );
  }
}
