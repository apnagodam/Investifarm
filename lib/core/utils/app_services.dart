import '../network/dio_singleton.dart';
import '../storage/shared_preferences_singleton.dart';
import '../constants/api_constants.dart';

/// Utility class that provides easy access to all singleton services
class AppServices {
  // Private constructor to prevent instantiation
  AppServices._();

  /// Get Dio HTTP client instance
  static DioSingleton get dio => DioSingleton.getInstance();

  /// Get SharedPreferences instance
  static SharedPreferencesSingleton get preferences =>
      SharedPreferencesSingleton.getInstance();

  /// Initialize all services (call this in main.dart)
  static Future<void> initialize() async {
    try {
      // Initialize SharedPreferences
      await preferences.preferences;

      // Initialize Dio
      dio.dio;

      print('[AppServices] All services initialized successfully');
    } catch (e) {
      print('[AppServices] Error initializing services: $e');
      rethrow;
    }
  }

  /// Clean up all services (call this when app is closing)
  static Future<void> cleanup() async {
    try {
      // Close Dio connections
      dio.close();

      print('[AppServices] Services cleaned up successfully');
    } catch (e) {
      print('[AppServices] Error cleaning up services: $e');
    }
  }

  /// Reset all services (useful for logout)
  static Future<void> reset() async {
    try {
      // Clear authentication tokens
      await preferences.clearAuthTokens();

      // Reset Dio instance
      dio.reset();

      print('[AppServices] Services reset successfully');
    } catch (e) {
      print('[AppServices] Error resetting services: $e');
    }
  }

  /// Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    try {
      final token = await preferences.getAuthToken();
      return token != null && token.isNotEmpty;
    } catch (e) {
      print('[AppServices] Error checking authentication: $e');
      return false;
    }
  }

  /// Save authentication data
  static Future<void> saveAuthData({
    required String accessToken,
    required String refreshToken,
    required String userId,
    String? userEmail,
  }) async {
    try {
      await preferences.saveAuthToken(accessToken);
      await preferences.saveRefreshToken(refreshToken);
      await preferences.saveUserId(userId);

      if (userEmail != null) {
        await preferences.saveUserEmail(userEmail);
      }

      print('[AppServices] Auth data saved successfully');
    } catch (e) {
      print('[AppServices] Error saving auth data: $e');
      rethrow;
    }
  }

  /// Clear authentication data (logout)
  static Future<void> clearAuthData() async {
    try {
      await preferences.clearAuthTokens();
      await preferences.remove('user_id');
      await preferences.remove('user_email');

      // Reset Dio to clear any cached headers
      dio.reset();

      print('[AppServices] Auth data cleared successfully');
    } catch (e) {
      print('[AppServices] Error clearing auth data: $e');
    }
  }

  /// Switch between production and mock API
  static void setApiMode({required bool useMockApi}) {
    UrlHelper.setUseMockApi(useMockApi);
    dio.updateBaseUrl(UrlHelper.baseUrl);
    print(
      '[AppServices] API mode set to: ${useMockApi ? 'Mock' : 'Production'}',
    );
  }

  /// Get current API mode
  static bool get isUsingMockApi {
    return UrlHelper.baseUrl.contains('jsonplaceholder');
  }

  /// Update app settings
  static Future<void> updateAppSettings({
    bool? darkMode,
    bool? notificationsEnabled,
    bool? biometricEnabled,
    String? preferredCurrency,
  }) async {
    try {
      if (darkMode != null) {
        await preferences.setDarkMode(darkMode);
      }

      if (notificationsEnabled != null) {
        await preferences.setNotificationsEnabled(notificationsEnabled);
      }

      if (biometricEnabled != null) {
        await preferences.setBiometricEnabled(biometricEnabled);
      }

      if (preferredCurrency != null) {
        await preferences.setPreferredCurrency(preferredCurrency);
      }

      print('[AppServices] App settings updated successfully');
    } catch (e) {
      print('[AppServices] Error updating app settings: $e');
    }
  }

  /// Get app configuration
  static Future<AppConfiguration> getAppConfiguration() async {
    try {
      final config = AppConfiguration(
        isDarkMode: await preferences.getDarkMode(),
        notificationsEnabled: await preferences.getNotificationsEnabled(),
        biometricEnabled: await preferences.getBiometricEnabled(),
        preferredCurrency: await preferences.getPreferredCurrency(),
        defaultPortfolioView: await preferences.getDefaultPortfolioView(),
        isFirstLaunch: await preferences.isFirstLaunch(),
        userId: await preferences.getUserId(),
        userEmail: await preferences.getUserEmail(),
        watchlist: await preferences.getWatchlist(),
      );

      return config;
    } catch (e) {
      print('[AppServices] Error getting app configuration: $e');
      return AppConfiguration.defaultConfig();
    }
  }

  /// Mark first launch as complete
  static Future<void> completeFirstLaunch() async {
    try {
      await preferences.setFirstLaunch(false);
      print('[AppServices] First launch completed');
    } catch (e) {
      print('[AppServices] Error completing first launch: $e');
    }
  }

  /// Check cache validity
  static Future<bool> isCacheValid(String cacheKey, Duration validity) async {
    try {
      return !(await preferences.isCacheExpired(cacheKey, validity));
    } catch (e) {
      print('[AppServices] Error checking cache validity: $e');
      return false;
    }
  }

  /// Update cache timestamp
  static Future<void> updateCacheTimestamp(String cacheKey) async {
    try {
      await preferences.setLastCacheUpdate(cacheKey, DateTime.now());
    } catch (e) {
      print('[AppServices] Error updating cache timestamp: $e');
    }
  }
}

/// Configuration class for app settings
class AppConfiguration {
  final bool isDarkMode;
  final bool notificationsEnabled;
  final bool biometricEnabled;
  final String preferredCurrency;
  final String defaultPortfolioView;
  final bool isFirstLaunch;
  final String? userId;
  final String? userEmail;
  final List<String> watchlist;

  const AppConfiguration({
    required this.isDarkMode,
    required this.notificationsEnabled,
    required this.biometricEnabled,
    required this.preferredCurrency,
    required this.defaultPortfolioView,
    required this.isFirstLaunch,
    this.userId,
    this.userEmail,
    required this.watchlist,
  });

  factory AppConfiguration.defaultConfig() {
    return const AppConfiguration(
      isDarkMode: false,
      notificationsEnabled: true,
      biometricEnabled: false,
      preferredCurrency: 'USD',
      defaultPortfolioView: 'summary',
      isFirstLaunch: true,
      watchlist: [],
    );
  }

  AppConfiguration copyWith({
    bool? isDarkMode,
    bool? notificationsEnabled,
    bool? biometricEnabled,
    String? preferredCurrency,
    String? defaultPortfolioView,
    bool? isFirstLaunch,
    String? userId,
    String? userEmail,
    List<String>? watchlist,
  }) {
    return AppConfiguration(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      preferredCurrency: preferredCurrency ?? this.preferredCurrency,
      defaultPortfolioView: defaultPortfolioView ?? this.defaultPortfolioView,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
      userId: userId ?? this.userId,
      userEmail: userEmail ?? this.userEmail,
      watchlist: watchlist ?? this.watchlist,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isDarkMode': isDarkMode,
      'notificationsEnabled': notificationsEnabled,
      'biometricEnabled': biometricEnabled,
      'preferredCurrency': preferredCurrency,
      'defaultPortfolioView': defaultPortfolioView,
      'isFirstLaunch': isFirstLaunch,
      'userId': userId,
      'userEmail': userEmail,
      'watchlist': watchlist,
    };
  }

  @override
  String toString() {
    return 'AppConfiguration(isDarkMode: $isDarkMode, notificationsEnabled: $notificationsEnabled, biometricEnabled: $biometricEnabled, preferredCurrency: $preferredCurrency, defaultPortfolioView: $defaultPortfolioView, isFirstLaunch: $isFirstLaunch, userId: $userId, userEmail: $userEmail, watchlist: $watchlist)';
  }
}
