import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/shared_preferences_singleton.dart';

/// Theme Mode Notifier for managing dark/light theme switching
class ThemeNotifier extends Notifier<ThemeMode> {
  final SharedPreferencesSingleton _preferences =
      SharedPreferencesSingleton.getInstance();

  @override
  ThemeMode build() {
    _loadThemeMode();
    return ThemeMode.system;
  }

  /// Load theme mode from shared preferences
  Future<void> _loadThemeMode() async {
    try {
      final isDarkMode = await _preferences.getDarkMode();
      final followSystem =
          await _preferences.getBool('follow_system_theme') ?? true;

      if (followSystem) {
        state = ThemeMode.system;
      } else {
        state = isDarkMode ? ThemeMode.dark : ThemeMode.light;
      }
    } catch (e) {
      print('Error loading theme mode: $e');
      state = ThemeMode.system;
    }
  }

  /// Set theme to light mode
  Future<void> setLightMode() async {
    try {
      await _preferences.setDarkMode(false);
      await _preferences.setBool('follow_system_theme', false);
      state = ThemeMode.light;
    } catch (e) {
      print('Error setting light mode: $e');
    }
  }

  /// Set theme to dark mode
  Future<void> setDarkMode() async {
    try {
      await _preferences.setDarkMode(true);
      await _preferences.setBool('follow_system_theme', false);
      state = ThemeMode.dark;
    } catch (e) {
      print('Error setting dark mode: $e');
    }
  }

  /// Set theme to follow system
  Future<void> setSystemMode() async {
    try {
      await _preferences.setBool('follow_system_theme', true);
      state = ThemeMode.system;
    } catch (e) {
      print('Error setting system mode: $e');
    }
  }

  /// Toggle between light and dark mode
  Future<void> toggleTheme() async {
    try {
      final currentBrightness =
          WidgetsBinding.instance.platformDispatcher.platformBrightness;
      final isDarkMode =
          state == ThemeMode.dark ||
          (state == ThemeMode.system && currentBrightness == Brightness.dark);

      if (isDarkMode) {
        await setLightMode();
      } else {
        await setDarkMode();
      }
    } catch (e) {
      print('Error toggling theme: $e');
    }
  }

  /// Check if current theme is dark
  bool isDarkMode(BuildContext context) {
    switch (state) {
      case ThemeMode.dark:
        return true;
      case ThemeMode.light:
        return false;
      case ThemeMode.system:
        return MediaQuery.of(context).platformBrightness == Brightness.dark;
    }
  }

  /// Check if following system theme
  Future<bool> isFollowingSystem() async {
    try {
      return await _preferences.getBool('follow_system_theme') ?? true;
    } catch (e) {
      print('Error checking system theme setting: $e');
      return true;
    }
  }
}

/// Theme provider
final themeNotifierProvider = NotifierProvider<ThemeNotifier, ThemeMode>(() {
  return ThemeNotifier();
});

/// Current theme mode provider
final currentThemeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeNotifierProvider);
});

/// Is dark mode provider
final isDarkModeProvider = Provider<bool>((ref) {
  final themeMode = ref.watch(themeNotifierProvider);
  final brightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;

  switch (themeMode) {
    case ThemeMode.dark:
      return true;
    case ThemeMode.light:
      return false;
    case ThemeMode.system:
      return brightness == Brightness.dark;
  }
});

/// Theme helper methods (use with Consumer or ConsumerStatefulWidget)
class ThemeHelper {
  static Future<void> toggleTheme(WidgetRef ref) async {
    await ref.read(themeNotifierProvider.notifier).toggleTheme();
  }

  static Future<void> setLightMode(WidgetRef ref) async {
    await ref.read(themeNotifierProvider.notifier).setLightMode();
  }

  static Future<void> setDarkMode(WidgetRef ref) async {
    await ref.read(themeNotifierProvider.notifier).setDarkMode();
  }

  static Future<void> setSystemMode(WidgetRef ref) async {
    await ref.read(themeNotifierProvider.notifier).setSystemMode();
  }

  static ThemeMode getCurrentThemeMode(WidgetRef ref) {
    return ref.read(currentThemeModeProvider);
  }

  static bool isDarkMode(WidgetRef ref) {
    return ref.read(isDarkModeProvider);
  }
}
