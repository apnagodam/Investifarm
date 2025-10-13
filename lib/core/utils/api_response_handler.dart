import '../exceptions/api_exceptions.dart';

/// Utility class for handling API responses and errors
class ApiResponseHandler {
  /// Validates API response and throws appropriate exceptions
  static void validateResponse(
    Map<String, dynamic> responseData, {
    String? context,
  }) {
    final status = responseData['status']?.toString();
    final message =
        responseData['message']?.toString() ??
        responseData['msg']?.toString() ??
        'An unknown error occurred';

    // Check for successful response
    if (status == "1") {
      return; // Success - no exception needed
    }

    // Handle specific error cases
    switch (status) {
      case "3":
        // Session expired
        throw SessionExpiredException(
          message.isEmpty ? 'Session expired. Please login again.' : message,
        );

      case "0":
        // General API error
        throw ApiException(
          message.isEmpty ? 'Request failed. Please try again.' : message,
          status: status,
          data: responseData,
        );

      case "2":
        // Validation or input error
        throw ValidationException(
          message.isEmpty ? 'Invalid input. Please check your data.' : message,
          status: status,
          data: responseData,
        );

      default:
        // Unknown error status
        throw ApiException(
          message.isEmpty ? 'An unexpected error occurred.' : message,
          status: status,
          data: responseData,
        );
    }
  }

  /// Extracts error message from various response formats
  static String extractErrorMessage(Map<String, dynamic> responseData) {
    // Try different possible error message fields
    final possibleMessageFields = [
      'message',
      'msg',
      'error',
      'error_message',
      'errors',
      'detail',
    ];

    for (final field in possibleMessageFields) {
      final value = responseData[field];
      if (value != null) {
        if (value is String && value.isNotEmpty) {
          return value;
        } else if (value is List && value.isNotEmpty) {
          return value.first.toString();
        } else if (value is Map && value.isNotEmpty) {
          final firstError = value.values.first;
          if (firstError is List && firstError.isNotEmpty) {
            return firstError.first.toString();
          }
          return firstError.toString();
        }
      }
    }

    return 'An unknown error occurred';
  }

  /// Checks if response indicates success
  static bool isSuccessResponse(Map<String, dynamic> responseData) {
    final status = responseData['status']?.toString();
    return status == "1";
  }

  /// Checks if response indicates session expiry
  static bool isSessionExpired(Map<String, dynamic> responseData) {
    final status = responseData['status']?.toString();
    return status == "3";
  }

  /// Formats error for display in UI
  static Map<String, String> formatErrorForDisplay(Exception error) {
    if (error is SessionExpiredException) {
      return {
        'title': 'Session Expired',
        'message': error.message,
        'type': 'session_expired',
      };
    } else if (error is ValidationException) {
      return {
        'title': 'Validation Error',
        'message': error.message,
        'type': 'validation',
      };
    } else if (error is NetworkException) {
      return {
        'title': 'Network Error',
        'message': error.message,
        'type': 'network',
      };
    } else if (error is ApiException) {
      return {'title': 'Error', 'message': error.message, 'type': 'api_error'};
    } else {
      return {
        'title': 'Error',
        'message': error.toString().replaceFirst('Exception: ', ''),
        'type': 'unknown',
      };
    }
  }
}
