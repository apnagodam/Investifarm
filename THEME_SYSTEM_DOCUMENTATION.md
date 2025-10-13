# InvestiFarm Theme System Documentation

## Overview
This document provides comprehensive documentation for the InvestiFarm app's theme system, which includes both light and dark modes with `Colors.green.shade900` as the primary color.

## 🎨 Color Palette

### Primary Colors (Green-based)
- **Primary Green**: `#1B5E20` (Colors.green.shade900) - Main brand color
- **Primary Green Light**: `#2E7D32` (Colors.green.shade800) - Secondary brand color
- **Primary Green Dark**: `#0D2818` - Darker variation for high contrast
- **Secondary Green**: `#4CAF50` (Colors.green) - Accent color
- **Accent Green**: `#66BB6A` (Colors.green.shade400) - Interactive elements
- **Light Green**: `#81C784` (Colors.green.shade300) - Light accents
- **Pale Green**: `#E8F5E8` - Very light background tints

### Status Colors
- **Success**: `#4CAF50` - Positive actions, profits
- **Error**: `#E53935` - Errors, losses
- **Warning**: `#FF9800` - Warnings, cautions
- **Info**: `#2196F3` - Information, neutral data

### Financial Colors
- **Profit**: `#4CAF50` - Gains, positive performance
- **Loss**: `#E53935` - Losses, negative performance
- **Neutral**: `#9E9E9E` - No change, neutral data

## 🌞 Light Theme

### Background Colors
- **Background**: `#FFFFFF` - Main background
- **Surface**: `#FFFFFF` - Card backgrounds
- **Surface Variant**: `#FAFAFA` - Subtle background variations
- **Surface Container**: `#F5F5F5` - Container backgrounds

### Text Colors
- **Primary Text**: `#212121` - Main text content
- **Secondary Text**: `#616161` - Supporting text
- **Hint Text**: `#9E9E9E` - Placeholder text

### Interactive Colors
- **Primary Button**: `#1B5E20` - Main action buttons
- **Secondary Button**: `#F5F5F5` - Secondary actions
- **Input Focus**: `#1B5E20` - Focused input borders
- **Selected Item**: `#1B5E20` - Selected states

## 🌙 Dark Theme

### Background Colors
- **Background**: `#121212` - Main background
- **Surface**: `#1E1E1E` - Card backgrounds
- **Surface Variant**: `#2C2C2C` - Subtle variations
- **Surface Container**: `#242424` - Container backgrounds

### Text Colors
- **Primary Text**: `#E0E0E0` - Main text content
- **Secondary Text**: `#BDBDBD` - Supporting text
- **Hint Text**: `#9E9E9E` - Placeholder text

### Interactive Colors
- **Primary Button**: `#66BB6A` - Main action buttons
- **Secondary Button**: `#2C2C2C` - Secondary actions
- **Input Focus**: `#66BB6A` - Focused input borders
- **Selected Item**: `#66BB6A` - Selected states

## 📁 File Structure

```
lib/core/theme/
├── app_colors.dart              # Color definitions and palettes
├── app_theme.dart               # Complete theme configurations
├── theme_provider.dart          # Theme state management
└── theme_settings_widget.dart   # UI components for theme switching
```

## 🔧 Usage Examples

### 1. Accessing Colors in Widgets

```dart
// Using context extension
Container(
  color: context.backgroundColor,
  child: Text(
    'Hello World',
    style: TextStyle(color: context.textPrimary),
  ),
)

// Using theme colors directly
Container(
  color: Theme.of(context).colorScheme.primary,
  child: Text(
    'Themed Text',
    style: Theme.of(context).textTheme.titleLarge,
  ),
)

// Using financial colors
Text(
  '+5.2%',
  style: TextStyle(color: context.profitColor),
)
```

### 2. Theme Management

```dart
// In ConsumerWidget or Consumer
class MyWidget extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = ref.watch(isDarkModeProvider);
    
    return Scaffold(
      appBar: AppBar(
        actions: [
          // Theme toggle button
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ThemeHelper.toggleTheme(ref),
          ),
        ],
      ),
      body: Column(
        children: [
          // Theme settings widget
          ThemeSettingsWidget(),
          
          // Manual theme switching
          ElevatedButton(
            onPressed: () => ThemeHelper.setDarkMode(ref),
            child: Text('Set Dark Mode'),
          ),
        ],
      ),
    );
  }
}
```

### 3. Creating Themed Widgets

```dart
class ThemedCard extends StatelessWidget {
  final Widget child;
  
  const ThemedCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: context.cardColor,
      elevation: context.isDarkMode ? 4 : 2,
      shadowColor: context.isDarkMode 
          ? DarkThemeColors.cardShadow 
          : LightThemeColors.cardShadow,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: child,
      ),
    );
  }
}
```

## 🎯 Component Themes

### App Bar
- **Light**: Green background (`#1B5E20`) with white text
- **Dark**: Dark surface (`#1E1E1E`) with light text
- **Features**: Transparent status bar, consistent elevation

### Bottom Navigation
- **Light**: White background, green selection
- **Dark**: Dark surface background, green selection
- **Typography**: Inter font family, consistent sizing

### Cards
- **Light**: White background with subtle shadow
- **Dark**: Dark surface with enhanced shadow
- **Border Radius**: 12px for modern look

### Buttons
- **Primary**: Green background with white/black text
- **Secondary**: Surface color with outline
- **Text**: Green text color
- **Border Radius**: 12px for consistency

### Input Fields
- **Background**: Subtle fill color
- **Borders**: Rounded (12px) with focus states
- **Colors**: Theme-appropriate borders and text

## 🔄 Theme Switching

### Automatic Detection
- System theme detection on app launch
- Respects user's device settings by default
- Smooth transitions between themes

### Manual Override
- Light mode: Always light regardless of system
- Dark mode: Always dark regardless of system  
- System mode: Follow device settings

### Persistence
- Theme preference saved in SharedPreferences
- Restored on app launch
- Synced across app sessions

## ⚡ Performance Optimizations

### Efficient Updates
- Riverpod providers for minimal rebuilds
- Theme changes only affect subscribed widgets
- Cached theme data for quick access

### Memory Management
- Color constants for reduced allocations
- Shared theme instances
- Optimized widget rebuilds

## 🧪 Testing Themes

### Theme Preview
- Built-in preview in theme settings
- Shows app bar, cards, buttons, and text
- Real-time theme switching

### Development Tools
```dart
// Force light theme for testing
AppServices.setApiMode(useMockApi: true);
ThemeHelper.setLightMode(ref);

// Force dark theme for testing
ThemeHelper.setDarkMode(ref);

// Test system theme following
ThemeHelper.setSystemMode(ref);
```

## 📱 Responsive Design

### Adaptive Colors
- High contrast ratios for accessibility
- WCAG AA compliant color combinations
- Readable text on all backgrounds

### Platform Integration
- Follows Material Design 3 guidelines
- Consistent with platform conventions
- Proper status bar handling

## 🎨 Customization

### Adding New Colors
1. Add color constants to `AppColors` class
2. Include in both light and dark theme classes
3. Update context extension if needed
4. Test in both themes

### Extending Themes
```dart
// Custom theme extension
extension CustomThemeExtension on BuildContext {
  Color get customAccent => isDarkMode 
      ? const Color(0xFF81C784) 
      : const Color(0xFF4CAF50);
}
```

### Brand Color Variations
```dart
// Different shades of the primary green
static const Color primaryGreen50 = Color(0xFFE8F5E8);
static const Color primaryGreen100 = Color(0xFFC8E6C9);
static const Color primaryGreen200 = Color(0xFFA5D6A7);
// ... continue with full palette
```

## 🏆 Best Practices

### DO:
- ✅ Use theme colors consistently throughout the app
- ✅ Test both light and dark themes for all screens
- ✅ Follow Material Design 3 color guidelines
- ✅ Provide theme toggle in settings
- ✅ Use context extensions for easy color access

### DON'T:
- ❌ Hardcode colors in widgets
- ❌ Ignore dark theme variations
- ❌ Use low contrast color combinations
- ❌ Forget to test theme switching
- ❌ Mix different design systems

## 🔍 Accessibility

### Color Contrast
- All text meets WCAG AA standards
- High contrast mode support
- Color-blind friendly palette

### Visual Indicators
- Don't rely solely on color for information
- Use icons and text labels
- Provide alternative visual cues

## 🚀 Production Checklist

Before releasing:
- [ ] Test all screens in both light and dark themes
- [ ] Verify color contrast ratios
- [ ] Test theme switching performance
- [ ] Validate saved theme persistence
- [ ] Check system theme following
- [ ] Test on different device screen sizes
- [ ] Verify accessibility compliance

This theme system provides a solid foundation for the InvestiFarm app with professional, accessible, and user-friendly theming capabilities.