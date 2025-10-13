# Helper Classes and Singletons Documentation

## Overview
This document provides comprehensive documentation for the helper classes and singleton implementations created for the InvestiFarm app. These classes provide centralized management of HTTP requests, local storage, and application services.

## 📁 File Structure

```
lib/core/
├── constants/
│   └── api_constants.dart          # Enhanced with UrlHelper class
├── network/
│   ├── dio_singleton.dart          # Dio HTTP client singleton
│   └── network_service.dart        # Updated to use singleton
├── storage/
│   └── shared_preferences_singleton.dart  # SharedPreferences singleton
└── utils/
    └── app_services.dart           # Unified service management
```

## 🔧 Classes Overview

### 1. UrlHelper (api_constants.dart)
A comprehensive URL management class that provides:

**Features:**
- Dynamic base URL switching (production/mock)
- Pre-built URL endpoints for all API routes
- Type-safe URL construction
- Environment-aware URL generation

**Key Methods:**
```dart
// Toggle API mode
UrlHelper.setUseMockApi(bool useMock)

// Build URLs
UrlHelper.buildUrl(String endpoint)
UrlHelper.portfolioUrl              // Static portfolio URL
UrlHelper.stockBySymbolUrl('AAPL')  // Dynamic stock URL
UrlHelper.loginUrl                  // Authentication URL
```

**Usage Example:**
```dart
// Switch to production API
UrlHelper.setUseMockApi(false);

// Get portfolio URL
final url = UrlHelper.portfolioUrl;
// Result: "https://api.investifarm.com/portfolio"
```

### 2. DioSingleton (dio_singleton.dart)
A singleton implementation for Dio HTTP client with advanced features:

**Features:**
- Singleton pattern for consistent HTTP client
- Automatic authentication token management
- Request/response interceptors
- Retry mechanism for failed requests
- Token refresh on 401 errors
- Comprehensive error handling
- Custom headers management

**Key Methods:**
```dart
// Get instance
final dio = DioSingleton.getInstance().dio;

// Configuration
dioSingleton.updateBaseUrl(String url)
dioSingleton.addHeader(String key, String value)
dioSingleton.reset()  // Reset for logout
dioSingleton.close()  // Cleanup
```

**Auto-Features:**
- ✅ Automatic token injection from SharedPreferences
- ✅ Auto-retry on network failures
- ✅ Token refresh on 401 errors
- ✅ Request/response logging
- ✅ Timeout configuration

### 3. SharedPreferencesSingleton (shared_preferences_singleton.dart)
A singleton wrapper for SharedPreferences with app-specific helpers:

**Features:**
- Singleton pattern for consistent storage access
- Type-safe storage methods
- App-specific helper methods
- Cache management utilities
- Authentication data management
- User preferences handling

**Key Methods:**
```dart
// Basic operations
await prefs.setString(key, value)
await prefs.getString(key)
await prefs.setBool(key, value)
await prefs.getBool(key)

// Authentication helpers
await prefs.saveAuthToken(token)
await prefs.getAuthToken()
await prefs.clearAuthTokens()

// App settings
await prefs.setDarkMode(bool)
await prefs.getDarkMode()
await prefs.setPreferredCurrency(String)

// Cache management
await prefs.isCacheExpired(key, Duration)
await prefs.setLastCacheUpdate(key, DateTime)

// Watchlist management
await prefs.addToWatchlist(symbol)
await prefs.getWatchlist()
```

### 4. AppServices (app_services.dart)
A unified service manager that provides easy access to all services:

**Features:**
- Centralized service initialization
- Easy access to all singletons
- Authentication state management
- App configuration management
- Service lifecycle management

**Key Methods:**
```dart
// Initialization
await AppServices.initialize()

// Service access
AppServices.dio              // DioSingleton
AppServices.preferences      // SharedPreferencesSingleton

// Authentication
await AppServices.isAuthenticated()
await AppServices.saveAuthData(...)
await AppServices.clearAuthData()

// API mode switching
AppServices.setApiMode(useMockApi: true)

// Configuration
final config = await AppServices.getAppConfiguration()
await AppServices.updateAppSettings(...)

// Lifecycle
await AppServices.cleanup()
await AppServices.reset()
```

## 🚀 Integration Guide

### 1. Main.dart Setup
```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize all services
  await AppServices.initialize();
  
  // Set API mode for development/production
  AppServices.setApiMode(useMockApi: true);
  
  runApp(MyApp());
}
```

### 2. Making HTTP Requests
```dart
// Using DioSingleton directly
final dio = DioSingleton.getInstance().dio;
final response = await dio.get(UrlHelper.portfolioUrl);

// Using through AppServices
final response = await AppServices.dio.dio.post(
  UrlHelper.loginUrl,
  data: {'email': email, 'password': password},
);
```

### 3. Managing Storage
```dart
// Direct access
final prefs = SharedPreferencesSingleton.getInstance();
await prefs.saveAuthToken(token);

// Through AppServices
await AppServices.preferences.setDarkMode(true);
final watchlist = await AppServices.preferences.getWatchlist();
```

### 4. Configuration Management
```dart
// Get complete app configuration
final config = await AppServices.getAppConfiguration();

// Update specific settings
await AppServices.updateAppSettings(
  darkMode: true,
  preferredCurrency: 'EUR',
  notificationsEnabled: false,
);
```

## 🛡️ Error Handling

### Network Errors
- **Connection Timeout**: Automatic retry with exponential backoff
- **401 Unauthorized**: Automatic token refresh attempt
- **5xx Server Errors**: Automatic retry mechanism
- **Network Failures**: Fallback to cached data where applicable

### Storage Errors
- **SharedPreferences Failures**: Graceful fallback to default values
- **Cache Corruption**: Automatic cache clearing and regeneration
- **Storage Full**: Error logging with user notification

## 🔒 Security Features

### Authentication
- Secure token storage using SharedPreferences
- Automatic token refresh on expiration
- Token cleanup on logout
- Header injection for authenticated requests

### Data Protection
- No sensitive data in logs (tokens are masked)
- Secure storage of user credentials
- Automatic cleanup of temporary data

## 📊 Performance Features

### Caching
- Request/response caching with expiration
- Cache validity checking
- Automatic cache cleanup
- Offline data fallback

### Optimization
- Connection pooling through Dio singleton
- Request deduplication
- Lazy initialization of services
- Memory-efficient storage access

## 🧪 Testing Support

### Mock Data
- Easy switching between mock and production APIs
- Comprehensive mock endpoints
- Test-friendly service reset methods

### Testing Utilities
```dart
// Reset services for testing
await AppServices.reset();

// Switch to mock API
AppServices.setApiMode(useMockApi: true);

// Clean state for tests
await AppServices.cleanup();
```

## 📱 Production Checklist

Before deploying to production:

1. ✅ Switch to production API: `AppServices.setApiMode(useMockApi: false)`
2. ✅ Update base URLs in `ApiConstants`
3. ✅ Configure proper timeout values
4. ✅ Enable/disable logging as needed
5. ✅ Test authentication flow
6. ✅ Verify cache expiration times
7. ✅ Test offline functionality

## 🎯 Benefits

- **Consistency**: Single source of truth for HTTP client and storage
- **Maintainability**: Centralized configuration and error handling
- **Performance**: Optimized caching and connection management
- **Security**: Secure token management and automatic refresh
- **Development**: Easy switching between mock and production APIs
- **Testing**: Clean service reset and mock data support
- **Scalability**: Easy to extend with new services and features

## 📚 Usage Examples

Refer to `lib/examples/helper_usage_examples.dart` for comprehensive usage examples including:
- App initialization
- Authentication flow
- Data fetching with caching
- Settings management
- Watchlist operations
- Error handling patterns

This implementation provides a solid foundation for all network and storage operations in the InvestiFarm app, with production-ready features and development-friendly utilities.