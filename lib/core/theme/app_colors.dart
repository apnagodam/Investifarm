import 'package:flutter/material.dart';

/// App Color Palettes for Light and Dark modes
class AppColors {
  // Primary Colors (Green-based)
  static const Color primaryGreen = Color(0xFF1B5E20); // Colors.green.shade900
  static const Color primaryGreenLight = Color(
    0xFF2E7D32,
  ); // Colors.green.shade800
  static const Color primaryGreenDark = Color(0xFF0D2818); // Darker green

  // Secondary Colors
  static const Color secondaryGreen = Color(0xFF4CAF50); // Colors.green
  static const Color accentGreen = Color(0xFF66BB6A); // Colors.green.shade400
  static const Color lightGreen = Color(0xFF81C784); // Colors.green.shade300
  static const Color paleGreen = Color(0xFFE8F5E8); // Very light green

  // Neutral Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color grey50 = Color(0xFFFAFAFA);
  static const Color grey100 = Color(0xFFF5F5F5);
  static const Color grey200 = Color(0xFFEEEEEE);
  static const Color grey300 = Color(0xFFE0E0E0);
  static const Color grey400 = Color(0xFFBDBDBD);
  static const Color grey500 = Color(0xFF9E9E9E);
  static const Color grey600 = Color(0xFF757575);
  static const Color grey700 = Color(0xFF616161);
  static const Color grey800 = Color(0xFF424242);
  static const Color grey900 = Color(0xFF212121);

  // Status Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color successLight = Color(0xFF81C784);
  static const Color successDark = Color(0xFF2E7D32);

  static const Color error = Color(0xFFE53935);
  static const Color errorLight = Color(0xFFEF5350);
  static const Color errorDark = Color(0xFFC62828);

  static const Color warning = Color(0xFFFF9800);
  static const Color warningLight = Color(0xFFFFB74D);
  static const Color warningDark = Color(0xFFF57C00);

  static const Color info = Color(0xFF2196F3);
  static const Color infoLight = Color(0xFF64B5F6);
  static const Color infoDark = Color(0xFF1976D2);

  // Financial Colors
  static const Color profit = Color(0xFF4CAF50);
  static const Color loss = Color(0xFFE53935);
  static const Color neutral = Color(0xFF9E9E9E);

  // Chart Colors
  static const List<Color> chartColors = [
    Color(0xFF4CAF50), // Green
    Color(0xFF2196F3), // Blue
    Color(0xFFFF9800), // Orange
    Color(0xFF9C27B0), // Purple
    Color(0xFFE91E63), // Pink
    Color(0xFF00BCD4), // Cyan
    Color(0xFFFFEB3B), // Yellow
    Color(0xFF795548), // Brown
  ];
}

/// Light Theme Color Scheme
class LightThemeColors {
  // Background Colors
  static const Color background = AppColors.white;
  static const Color surface = AppColors.white;
  static const Color surfaceVariant = AppColors.grey50;
  static const Color surfaceContainer = AppColors.grey100;
  static const Color surfaceContainerHigh = AppColors.grey200;

  // Primary Colors
  static const Color primary = AppColors.primaryGreen;
  static const Color primaryContainer = AppColors.paleGreen;
  static const Color onPrimary = AppColors.white;
  static const Color onPrimaryContainer = AppColors.primaryGreenDark;

  // Secondary Colors
  static const Color secondary = AppColors.primaryGreenLight;
  static const Color secondaryContainer = AppColors.lightGreen;
  static const Color onSecondary = AppColors.white;
  static const Color onSecondaryContainer = AppColors.primaryGreenDark;

  // Text Colors
  static const Color onBackground = AppColors.grey900;
  static const Color onSurface = AppColors.grey900;
  static const Color onSurfaceVariant = AppColors.grey700;

  // Border Colors
  static const Color outline = AppColors.grey300;
  static const Color outlineVariant = AppColors.grey200;

  // Shadow Colors
  static const Color shadow = Color(0x1A000000);
  static const Color surfaceTint = AppColors.primaryGreen;

  // Card Colors
  static const Color cardBackground = AppColors.white;
  static const Color cardShadow = Color(0x0A000000);

  // App Bar Colors
  static const Color appBarBackground = AppColors.primaryGreen;
  static const Color appBarForeground = AppColors.black;

  // Bottom Navigation Colors
  static const Color bottomNavBackground = AppColors.white;
  static const Color bottomNavSelected = AppColors.primaryGreen;
  static const Color bottomNavUnselected = AppColors.grey500;

  // Input Colors
  static const Color inputFill = AppColors.grey50;
  static const Color inputBorder = AppColors.grey300;
  static const Color inputFocusedBorder = AppColors.primaryGreen;
  static const Color inputText = AppColors.grey900;
  static const Color inputHint = AppColors.grey500;

  // Button Colors
  static const Color buttonPrimary = AppColors.primaryGreen;
  static const Color buttonSecondary = AppColors.grey100;
  static const Color buttonText = AppColors.white;
  static const Color buttonSecondaryText = AppColors.grey900;

  // Divider Colors
  static const Color divider = AppColors.grey200;

  // Splash Colors
  static const Color splash = Color(0x1A1B5E20);
}

/// Dark Theme Color Scheme
class DarkThemeColors {
  // Background Colors
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceVariant = Color(0xFF2C2C2C);
  static const Color surfaceContainer = Color(0xFF242424);
  static const Color surfaceContainerHigh = Color(0xFF383838);

  // Primary Colors
  static const Color primary = AppColors.accentGreen;
  static const Color primaryContainer = AppColors.primaryGreenDark;
  static const Color onPrimary = AppColors.black;
  static const Color onPrimaryContainer = AppColors.lightGreen;

  // Secondary Colors
  static const Color secondary = AppColors.lightGreen;
  static const Color secondaryContainer = AppColors.primaryGreenLight;
  static const Color onSecondary = AppColors.black;
  static const Color onSecondaryContainer = AppColors.paleGreen;

  // Text Colors
  static const Color onBackground = Color(0xFFE0E0E0);
  static const Color onSurface = Color(0xFFE0E0E0);
  static const Color onSurfaceVariant = Color(0xFFBDBDBD);

  // Border Colors
  static const Color outline = Color(0xFF616161);
  static const Color outlineVariant = Color(0xFF424242);

  // Shadow Colors
  static const Color shadow = Color(0x33000000);
  static const Color surfaceTint = AppColors.accentGreen;

  // Card Colors
  static const Color cardBackground = Color(0xFF1E1E1E);
  static const Color cardShadow = Color(0x1A000000);

  // App Bar Colors
  static const Color appBarBackground = Color(0xFF1E1E1E);
  static const Color appBarForeground = Color(0xFFE0E0E0);

  // Bottom Navigation Colors
  static const Color bottomNavBackground = Color(0xFF1E1E1E);
  static const Color bottomNavSelected = AppColors.accentGreen;
  static const Color bottomNavUnselected = Color(0xFF9E9E9E);

  // Input Colors
  static const Color inputFill = Color(0xFF2C2C2C);
  static const Color inputBorder = Color(0xFF616161);
  static const Color inputFocusedBorder = AppColors.accentGreen;
  static const Color inputText = Color(0xFFE0E0E0);
  static const Color inputHint = Color(0xFF9E9E9E);

  // Button Colors
  static const Color buttonPrimary = AppColors.accentGreen;
  static const Color buttonSecondary = Color(0xFF2C2C2C);
  static const Color buttonText = AppColors.black;
  static const Color buttonSecondaryText = Color(0xFFE0E0E0);

  // Divider Colors
  static const Color divider = Color(0xFF424242);

  // Splash Colors
  static const Color splash = Color(0x1A66BB6A);
}

/// Extension to get colors based on brightness
extension ThemeColorsExtension on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  // Background Colors
  Color get backgroundColor =>
      isDarkMode ? DarkThemeColors.background : LightThemeColors.background;
  Color get surfaceColor =>
      isDarkMode ? DarkThemeColors.surface : LightThemeColors.surface;
  Color get cardColor => isDarkMode
      ? DarkThemeColors.cardBackground
      : LightThemeColors.cardBackground;

  // Text Colors
  Color get textPrimary =>
      isDarkMode ? DarkThemeColors.onSurface : LightThemeColors.onSurface;
  Color get textSecondary => isDarkMode
      ? DarkThemeColors.onSurfaceVariant
      : LightThemeColors.onSurfaceVariant;

  // Border Colors
  Color get borderColor =>
      isDarkMode ? DarkThemeColors.outline : LightThemeColors.outline;
  Color get dividerColor =>
      isDarkMode ? DarkThemeColors.divider : LightThemeColors.divider;

  // Status Colors (same for both themes)
  Color get successColor => AppColors.success;
  Color get errorColor => AppColors.error;
  Color get warningColor => AppColors.warning;
  Color get infoColor => AppColors.info;

  // Financial Colors
  Color get profitColor => AppColors.profit;
  Color get lossColor => AppColors.loss;
  Color get neutralColor => AppColors.neutral;
}
