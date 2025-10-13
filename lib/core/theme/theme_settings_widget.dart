import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/theme_provider.dart';
import '../theme/app_colors.dart';

/// Theme Settings Widget for changing app theme
class ThemeSettingsWidget extends ConsumerWidget {
  const ThemeSettingsWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(currentThemeModeProvider);
    final isDark = ref.watch(isDarkModeProvider);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Icon(
                  isDark ? Icons.dark_mode : Icons.light_mode,
                  color: context.isDarkMode
                      ? DarkThemeColors.primary
                      : LightThemeColors.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  'Theme Settings',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Theme Mode Options
            _buildThemeOption(
              context: context,
              ref: ref,
              title: 'Light Mode',
              subtitle: 'Always use light theme',
              icon: Icons.light_mode,
              themeMode: ThemeMode.light,
              currentThemeMode: currentThemeMode,
            ),
            const SizedBox(height: 12),

            _buildThemeOption(
              context: context,
              ref: ref,
              title: 'Dark Mode',
              subtitle: 'Always use dark theme',
              icon: Icons.dark_mode,
              themeMode: ThemeMode.dark,
              currentThemeMode: currentThemeMode,
            ),
            const SizedBox(height: 12),

            _buildThemeOption(
              context: context,
              ref: ref,
              title: 'System Default',
              subtitle: 'Follow system theme settings',
              icon: Icons.brightness_auto,
              themeMode: ThemeMode.system,
              currentThemeMode: currentThemeMode,
            ),

            const SizedBox(height: 20),

            // Theme Preview
            _buildThemePreview(context, isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required WidgetRef ref,
    required String title,
    required String subtitle,
    required IconData icon,
    required ThemeMode themeMode,
    required ThemeMode currentThemeMode,
  }) {
    final isSelected = currentThemeMode == themeMode;

    return InkWell(
      onTap: () async {
        switch (themeMode) {
          case ThemeMode.light:
            await ThemeHelper.setLightMode(ref);
            break;
          case ThemeMode.dark:
            await ThemeHelper.setDarkMode(ref);
            break;
          case ThemeMode.system:
            await ThemeHelper.setSystemMode(ref);
            break;
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? (context.isDarkMode
                      ? DarkThemeColors.primary
                      : LightThemeColors.primary)
                : (context.isDarkMode
                      ? DarkThemeColors.outline
                      : LightThemeColors.outline),
            width: isSelected ? 2 : 1,
          ),
          color: isSelected
              ? (context.isDarkMode
                    ? DarkThemeColors.primaryContainer
                    : LightThemeColors.primaryContainer)
              : Colors.transparent,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? (context.isDarkMode
                        ? DarkThemeColors.primary
                        : LightThemeColors.primary)
                  : (context.isDarkMode
                        ? DarkThemeColors.onSurface
                        : LightThemeColors.onSurface),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: isSelected
                          ? (context.isDarkMode
                                ? DarkThemeColors.onPrimaryContainer
                                : LightThemeColors.onPrimaryContainer)
                          : null,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: isSelected
                          ? (context.isDarkMode
                                ? DarkThemeColors.onPrimaryContainer
                                : LightThemeColors.onPrimaryContainer)
                          : null,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: context.isDarkMode
                    ? DarkThemeColors.primary
                    : LightThemeColors.primary,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemePreview(BuildContext context, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Preview', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: context.backgroundColor,
            border: Border.all(color: context.borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App Bar Preview
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isDark
                      ? DarkThemeColors.appBarBackground
                      : LightThemeColors.appBarBackground,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.menu,
                      color: isDark
                          ? DarkThemeColors.appBarForeground
                          : LightThemeColors.appBarForeground,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'InvestiFarm',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: isDark
                            ? DarkThemeColors.appBarForeground
                            : LightThemeColors.appBarForeground,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.notifications,
                      color: isDark
                          ? DarkThemeColors.appBarForeground
                          : LightThemeColors.appBarForeground,
                      size: 20,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Card Preview
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: [
                    BoxShadow(
                      color: isDark
                          ? DarkThemeColors.cardShadow
                          : LightThemeColors.cardShadow,
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Portfolio Value',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$25,750.50',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: context.profitColor,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '+2.5% today',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.profitColor,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Button Preview
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: null,
                  child: const Text('Primary Button'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Simple Theme Toggle Button
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkModeProvider);

    return IconButton(
      onPressed: () async {
        await ThemeHelper.toggleTheme(ref);
      },
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Icon(
          isDark ? Icons.light_mode : Icons.dark_mode,
          key: ValueKey(isDark),
          color: isDark ? DarkThemeColors.primary : LightThemeColors.primary,
        ),
      ),
      tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
    );
  }
}

/// Theme Mode Selector Dropdown
class ThemeModeSelector extends ConsumerWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentThemeMode = ref.watch(currentThemeModeProvider);

    return DropdownButton<ThemeMode>(
      value: currentThemeMode,
      onChanged: (ThemeMode? newMode) async {
        if (newMode != null) {
          switch (newMode) {
            case ThemeMode.light:
              await ThemeHelper.setLightMode(ref);
              break;
            case ThemeMode.dark:
              await ThemeHelper.setDarkMode(ref);
              break;
            case ThemeMode.system:
              await ThemeHelper.setSystemMode(ref);
              break;
          }
        }
      },
      items: const [
        DropdownMenuItem(value: ThemeMode.light, child: Text('Light Mode')),
        DropdownMenuItem(value: ThemeMode.dark, child: Text('Dark Mode')),
        DropdownMenuItem(
          value: ThemeMode.system,
          child: Text('System Default'),
        ),
      ],
    );
  }
}
