import 'package:flutter/material.dart';
import 'app_colors.dart';

// Extension method for themed text styles
extension ThemedTextStyles on BuildContext {
  // Primary text style
  TextStyle get primaryTextStyle =>
      TextStyle(color: textPrimary, fontSize: 16, fontWeight: FontWeight.w500);

  // Secondary text style
  TextStyle get secondaryTextStyle => TextStyle(
    color: textSecondary,
    fontSize: 14,
    fontWeight: FontWeight.normal,
  );

  // Input decoration theme
  InputDecoration themedInputDecoration({
    required String labelText,
    String? hintText,
    Widget? prefixIcon,
    Widget? suffixIcon,
    bool isDense = false,
  }) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      isDense: isDense,
      filled: true,
      fillColor: surfaceColor,
      labelStyle: TextStyle(color: textSecondary),
      hintStyle: TextStyle(color: textSecondary.withOpacity(0.7)),
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(color: borderColor),
        borderRadius: BorderRadius.circular(8),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Theme.of(this).primaryColor),
        borderRadius: BorderRadius.circular(8),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: errorColor),
        borderRadius: BorderRadius.circular(8),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: errorColor),
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  // Card decoration
  BoxDecoration get themedCardDecoration => BoxDecoration(
    color: cardColor,
    borderRadius: BorderRadius.circular(12),
    boxShadow: [
      BoxShadow(
        color: isDarkMode ? Colors.black12 : Colors.black.withOpacity(0.08),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ],
  );
}
