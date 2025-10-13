import 'package:flutter/material.dart';
import '../core/utils/app_services.dart';
import '../core/constants/api_constants.dart';

/// Example usage of the helper classes and singletons
class ExampleUsage {
  /// Initialize services when app starts
  static Future<void> initializeApp() async {
    try {
      // Initialize all services
      await AppServices.initialize();

      // Set API mode (development vs production)
      AppServices.setApiMode(useMockApi: true);

      print('App initialized successfully');
    } catch (e) {
      print('Error initializing app: $e');
    }
  }

  /// Example of fetching portfolio data
  static Future<Map<String, dynamic>?> fetchPortfolio() async {
    try {
      // Check if cache is still valid (5 minutes)
      const cacheKey = 'portfolio_data';
      const cacheValidity = Duration(minutes: 5);

      if (await AppServices.isCacheValid(cacheKey, cacheValidity)) {
        print('Using cached portfolio data');
        // Return cached data if available
        // This would typically be implemented in the data layer
      }

      // Fetch fresh data
      final response = await AppServices.dio.dio.get(UrlHelper.portfolioUrl);

      if (response.statusCode == 200) {
        // Update cache timestamp
        await AppServices.updateCacheTimestamp(cacheKey);
        return response.data;
      }
      return null;
    } catch (e) {
      print('Error fetching portfolio: $e');
      return null;
    }
  }

  /// Example of updating user settings
  static Future<void> updateUserSettings({
    bool? darkMode,
    bool? notifications,
    String? currency,
  }) async {
    try {
      await AppServices.updateAppSettings(
        darkMode: darkMode,
        notificationsEnabled: notifications,
        preferredCurrency: currency,
      );

      print('User settings updated');
    } catch (e) {
      print('Error updating settings: $e');
    }
  }

  /// Example of managing watchlist
  static Future<void> addToWatchlist(String symbol) async {
    try {
      await AppServices.preferences.addToWatchlist(symbol.toUpperCase());
      print('Added $symbol to watchlist');
    } catch (e) {
      print('Error adding to watchlist: $e');
    }
  }

  /// Example of logout flow
  static Future<void> logoutUser() async {
    try {
      // Make logout request
      await AppServices.dio.dio.post(UrlHelper.logoutUrl);

      // Clear all authentication data
      await AppServices.clearAuthData();

      print('User logged out successfully');
    } catch (e) {
      print('Error during logout: $e');
    }
  }

  /// Example of getting app configuration
  static Future<AppConfiguration> getAppConfig() async {
    return await AppServices.getAppConfiguration();
  }

  /// Example widget showing how to use configurations
  static Widget buildExampleWidget() {
    return FutureBuilder<AppConfiguration>(
      future: AppServices.getAppConfiguration(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const CircularProgressIndicator();
        }

        if (snapshot.hasError) {
          return Text('Error: ${snapshot.error}');
        }

        final config = snapshot.data ?? AppConfiguration.defaultConfig();

        return Column(
          children: [
            Text('Dark Mode: ${config.isDarkMode}'),
            Text('Currency: ${config.preferredCurrency}'),
            Text('Notifications: ${config.notificationsEnabled}'),
            Text('First Launch: ${config.isFirstLaunch}'),
            Text('Watchlist: ${config.watchlist.join(', ')}'),
          ],
        );
      },
    );
  }

  /// Example of switching API modes
  static void switchToProduction() {
    AppServices.setApiMode(useMockApi: false);
    print('Switched to production API');
  }

  static void switchToMock() {
    AppServices.setApiMode(useMockApi: true);
    print('Switched to mock API');
  }

  /// Clean up when app is closing
  static Future<void> cleanupApp() async {
    await AppServices.cleanup();
    print('App cleanup completed');
  }
}

/// Example main.dart integration
/*
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize app services
  await ExampleUsage.initializeApp();
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AppConfiguration>(
      future: AppServices.getAppConfiguration(),
      builder: (context, snapshot) {
        final config = snapshot.data ?? AppConfiguration.defaultConfig();
        
        return MaterialApp(
          title: 'InvestiFarm',
          theme: config.isDarkMode ? ThemeData.dark() : ThemeData.light(),
          home: config.isFirstLaunch ? OnboardingScreen() : HomeScreen(),
        );
      },
    );
  }
}
*/
