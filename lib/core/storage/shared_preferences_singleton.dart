import 'package:shared_preferences/shared_preferences.dart';

/// Singleton class for SharedPreferences
class SharedPreferencesSingleton {
  static SharedPreferencesSingleton? _instance;
  static SharedPreferences? _preferences;

  // Private constructor
  SharedPreferencesSingleton._internal();

  /// Get singleton instance
  static SharedPreferencesSingleton getInstance() {
    _instance ??= SharedPreferencesSingleton._internal();
    return _instance!;
  }

  /// Get SharedPreferences instance
  Future<SharedPreferences> get preferences async {
    _preferences ??= await SharedPreferences.getInstance();
    return _preferences!;
  }

  // String operations
  Future<bool> setString(String key, String value) async {
    final prefs = await preferences;
    return prefs.setString(key, value);
  }

  Future<String?> getString(String key) async {
    final prefs = await preferences;
    return prefs.getString(key);
  }

  // Integer operations
  Future<bool> setInt(String key, int value) async {
    final prefs = await preferences;
    return prefs.setInt(key, value);
  }

  Future<int?> getInt(String key) async {
    final prefs = await preferences;
    return prefs.getInt(key);
  }

  // Double operations
  Future<bool> setDouble(String key, double value) async {
    final prefs = await preferences;
    return prefs.setDouble(key, value);
  }

  Future<double?> getDouble(String key) async {
    final prefs = await preferences;
    return prefs.getDouble(key);
  }

  // Boolean operations
  Future<bool> setBool(String key, bool value) async {
    final prefs = await preferences;
    return prefs.setBool(key, value);
  }

  Future<bool?> getBool(String key) async {
    final prefs = await preferences;
    return prefs.getBool(key);
  }

  // String list operations
  Future<bool> setStringList(String key, List<String> value) async {
    final prefs = await preferences;
    return prefs.setStringList(key, value);
  }

  Future<List<String>?> getStringList(String key) async {
    final prefs = await preferences;
    return prefs.getStringList(key);
  }

  // Remove operations
  Future<bool> remove(String key) async {
    final prefs = await preferences;
    return prefs.remove(key);
  }

  Future<bool> clear() async {
    final prefs = await preferences;
    return prefs.clear();
  }

  // Check if key exists
  Future<bool> containsKey(String key) async {
    final prefs = await preferences;
    return prefs.containsKey(key);
  }

  // Get all keys
  Future<Set<String>> getKeys() async {
    final prefs = await preferences;
    return prefs.getKeys();
  }

  // Reload preferences
  Future<void> reload() async {
    final prefs = await preferences;
    await prefs.reload();
  }

  /// Helper methods for common app data

  // Authentication
  Future<void> saveAuthToken(String token) async {
    await setString('auth_token', token);
  }

  Future<String?> getAuthToken() async {
    return getString('auth_token');
  }

  Future<void> saveRefreshToken(String token) async {
    await setString('refresh_token', token);
  }

  Future<String?> getRefreshToken() async {
    return getString('refresh_token');
  }

  Future<void> clearAuthTokens() async {
    await remove('auth_token');
    await remove('refresh_token');
  }

  // User preferences
  Future<void> saveUserId(String userId) async {
    await setString('user_id', userId);
  }

  Future<String?> getUserId() async {
    return getString('user_id');
  }

  Future<void> saveUserEmail(String email) async {
    await setString('user_email', email);
  }

  Future<String?> getUserEmail() async {
    return getString('user_email');
  }

  // App settings
  Future<void> setDarkMode(bool isDark) async {
    await setBool('dark_mode', isDark);
  }

  Future<bool> getDarkMode() async {
    return await getBool('dark_mode') ?? false;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await setBool('notifications_enabled', enabled);
  }

  Future<bool> getNotificationsEnabled() async {
    return await getBool('notifications_enabled') ?? true;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await setBool('biometric_enabled', enabled);
  }

  Future<bool> getBiometricEnabled() async {
    return await getBool('biometric_enabled') ?? false;
  }

  // App data
  Future<void> setLastAppVersion(String version) async {
    await setString('last_app_version', version);
  }

  Future<String?> getLastAppVersion() async {
    return getString('last_app_version');
  }

  Future<void> setFirstLaunch(bool isFirst) async {
    await setBool('first_launch', isFirst);
  }

  Future<bool> isFirstLaunch() async {
    return await getBool('first_launch') ?? true;
  }

  // Cache management
  Future<void> setLastCacheUpdate(String key, DateTime dateTime) async {
    await setString('cache_$key', dateTime.toIso8601String());
  }

  Future<DateTime?> getLastCacheUpdate(String key) async {
    final dateString = await getString('cache_$key');
    if (dateString != null) {
      return DateTime.tryParse(dateString);
    }
    return null;
  }

  Future<bool> isCacheExpired(String key, Duration expiration) async {
    final lastUpdate = await getLastCacheUpdate(key);
    if (lastUpdate == null) return true;

    return DateTime.now().difference(lastUpdate) > expiration;
  }

  // Portfolio preferences
  Future<void> setDefaultPortfolioView(String view) async {
    await setString('default_portfolio_view', view);
  }

  Future<String> getDefaultPortfolioView() async {
    return await getString('default_portfolio_view') ?? 'summary';
  }

  Future<void> setPreferredCurrency(String currency) async {
    await setString('preferred_currency', currency);
  }

  Future<String> getPreferredCurrency() async {
    return await getString('preferred_currency') ?? 'USD';
  }

  // Watchlist
  Future<void> saveWatchlist(List<String> symbols) async {
    await setStringList('watchlist', symbols);
  }

  Future<List<String>> getWatchlist() async {
    return await getStringList('watchlist') ?? [];
  }

  Future<void> addToWatchlist(String symbol) async {
    final watchlist = await getWatchlist();
    if (!watchlist.contains(symbol)) {
      watchlist.add(symbol);
      await saveWatchlist(watchlist);
    }
  }

  Future<void> removeFromWatchlist(String symbol) async {
    final watchlist = await getWatchlist();
    watchlist.remove(symbol);
    await saveWatchlist(watchlist);
  }

  /// Debug method to check stored authentication data
  Future<void> debugAuthStorage() async {
    try {
      final token = await getString('auth_token');
      final user = await getString('current_user');

      print('🔍 DEBUG AUTH STORAGE:');
      print('🔍 Token exists: ${token != null}');
      print('🔍 Token length: ${token?.length ?? 0}');
      print('🔍 User data exists: ${user != null}');
      print('🔍 User data length: ${user?.length ?? 0}');

      if (token != null) {
        print(
          '🔍 Token preview: ${token.substring(0, token.length > 20 ? 20 : token.length)}...',
        );
      }
    } catch (e) {
      print('❌ Error debugging auth storage: $e');
    }
  }

  /// Clear all user-related data on logout
  Future<void> clearAllUserData() async {
    try {
      // Clear authentication tokens
      await remove('auth_token');
      await remove('refresh_token');

      // Clear user information
      await remove('user_id');
      await remove('user_email');
      await remove('current_user');

      // Clear any cached user data (keep app settings like theme)
      final prefs = await preferences;
      final keys = prefs.getKeys();

      // Remove cache entries that might contain user-specific data
      for (String key in keys) {
        if (key.startsWith('cache_user_') ||
            key.startsWith('cache_wallet_') ||
            key.startsWith('cache_portfolio_') ||
            key.contains('_user_')) {
          await remove(key);
        }
      }

      print('✅ All user data cleared successfully');
    } catch (e) {
      print('❌ Error clearing user data: $e');
      // Still try to clear the essential auth data even if there's an error
      await remove('auth_token');
      await remove('refresh_token');
      await remove('current_user');
    }
  }
}
