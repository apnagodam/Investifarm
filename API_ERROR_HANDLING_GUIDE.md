# API Error Handling System Documentation

## Overview
The new dynamic API error handling system automatically detects API response errors when `status != "1"` and displays a professional error dialog with dismiss and contact IVR options.

## Components

### 1. Exception Classes (`/lib/core/exceptions/api_exceptions.dart`)
- `ApiException` - General API errors
- `AuthApiException` - Authentication-specific errors  
- `SessionExpiredException` - Session expired errors
- `NetworkException` - Network connectivity errors
- `ValidationException` - Input validation errors

### 2. Response Handler (`/lib/core/utils/api_response_handler.dart`)
Utility class for validating API responses and throwing appropriate exceptions.

### 3. Error Dialog Widget (`/lib/core/widgets/api_error_dialog.dart`)
Professional error dialog with:
- Error icon and title
- API error message
- Dismiss button
- Contact IVR button
- Retry button (optional)

## Usage in Repository Classes

### Basic Pattern:
```dart
Future<Map<String, dynamic>> apiMethod(String param) async {
  try {
    final response = await _networkService.post(endpoint, data: data);
    final responseData = response.data as Map<String, dynamic>;
    final status = responseData['status']?.toString();

    if (status != "1") {
      final message = responseData['message']?.toString() ??
                     'Operation failed. Please try again.';
      
      if (status == "3") {
        await logout(); // Handle session expiry
        throw Exception('SESSION_EXPIRED:$message');
      }
      
      throw Exception('API_ERROR:$message');
    }

    return responseData;
  } on DioException catch (e) {
    // Handle network errors
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      throw Exception('NETWORK_ERROR:Network connection failed. Please check your connection.');
    }
    
    // Handle HTTP errors
    if (e.response?.statusCode == 401) {
      await logout();
      throw Exception('SESSION_EXPIRED:Your session has expired.');
    }
    
    throw Exception('API_ERROR:Server error occurred. Please try again.');
  } catch (e) {
    if (e.toString().startsWith('Exception: API_ERROR:') ||
        e.toString().startsWith('Exception: SESSION_EXPIRED:') ||
        e.toString().startsWith('Exception: NETWORK_ERROR:')) {
      rethrow;
    }
    throw Exception('API_ERROR:An unexpected error occurred.');
  }
}
```

## Usage in UI (Providers/Widgets)

### In Provider:
```dart
// Add this helper method to your provider
Map<String, String> parseError(Exception error) {
  final errorString = error.toString().replaceFirst('Exception: ', '');
  
  if (errorString.startsWith('SESSION_EXPIRED:')) {
    return {
      'type': 'session_expired',
      'title': 'Session Expired',
      'message': errorString.substring('SESSION_EXPIRED:'.length),
    };
  } else if (errorString.startsWith('NETWORK_ERROR:')) {
    return {
      'type': 'network',
      'title': 'Network Error',
      'message': errorString.substring('NETWORK_ERROR:'.length),
    };
  } else if (errorString.startsWith('API_ERROR:')) {
    return {
      'type': 'api_error',
      'title': 'Error',
      'message': errorString.substring('API_ERROR:'.length),
    };
  } else {
    return {
      'type': 'unknown',
      'title': 'Error',
      'message': errorString,
    };
  }
}
```

### In Widget:
```dart
try {
  await provider.someApiCall();
} catch (e) {
  if (mounted) {
    final errorInfo = provider.parseError(e as Exception);
    
    showApiErrorDialog(
      context,
      title: errorInfo['title']!,
      message: errorInfo['message']!,
      errorType: errorInfo['type']!,
      onRetry: () => _retryFunction(),
      showContactIvr: errorInfo['type'] != 'network',
      ivrNumber: '+91-8010977000', // Optional custom IVR number
    );
  }
}
```

## Error Types and Behaviors

| Error Type | Dialog Title | Contact IVR | Retry Option | Auto Logout |
|------------|--------------|-------------|--------------|-------------|
| `session_expired` | Session Expired | Yes | Optional | Yes |
| `api_error` | Error | Yes | Optional | No |
| `network` | Network Error | No | Yes | No |
| `validation` | Validation Error | Yes | Optional | No |

## Error Dialog Features

1. **Dismiss Button**: Always available - closes dialog
2. **Contact IVR Button**: Calls support number or shows number to copy
3. **Retry Button**: Optional - triggers provided retry function
4. **Auto-Logout**: For session expired errors
5. **Haptic Feedback**: Error vibration on display
6. **Professional Design**: Material Design with appropriate icons and colors

## Integration Examples

### SBT Provider Integration:
```dart
Future<void> loadCommodities() async {
  try {
    final response = await _repository.getSbtCommodities();
    // Handle success
  } catch (e) {
    final errorInfo = parseError(e as Exception);
    state = state.copyWith(
      error: errorInfo['message'],
      isLoading: false,
    );
    rethrow; // Let UI handle the dialog
  }
}
```

### Widget Integration:
```dart
void _loadData() async {
  try {
    await ref.read(sbtProvider.notifier).loadCommodities();
  } catch (e) {
    if (mounted) {
      final provider = ref.read(sbtProvider.notifier);
      final errorInfo = provider.parseError(e as Exception);
      
      showApiErrorDialog(
        context,
        title: errorInfo['title']!,
        message: errorInfo['message']!,
        errorType: errorInfo['type']!,
        onRetry: () => _loadData(),
      );
    }
  }
}
```

## Benefits

1. **Consistent Error Handling**: Same error dialog across the entire app
2. **Professional UX**: Beautiful error dialogs instead of snackbars
3. **User Support**: Direct access to contact support via IVR
4. **Dynamic Messages**: Shows actual API error messages
5. **Session Management**: Automatic logout on session expiry
6. **Retry Functionality**: Easy retry mechanism for failed operations
7. **Network Awareness**: Different handling for network vs API errors