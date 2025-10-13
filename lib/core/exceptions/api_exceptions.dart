/// Custom exception classes for API error handling
class ApiException implements Exception {
  final String message;
  final String? status;
  final Map<String, dynamic>? data;

  ApiException(this.message, {this.status, this.data});

  @override
  String toString() => 'ApiException: $message';
}

/// Specific exception for authentication errors
class AuthApiException extends ApiException {
  final bool requiresReauth;

  AuthApiException(
    String message, {
    String? status,
    Map<String, dynamic>? data,
    this.requiresReauth = false,
  }) : super(message, status: status, data: data);

  @override
  String toString() => 'AuthApiException: $message';
}

/// Exception for session expired scenarios
class SessionExpiredException extends AuthApiException {
  SessionExpiredException(String message)
    : super(message, status: "3", requiresReauth: true);

  @override
  String toString() => 'SessionExpiredException: $message';
}

/// Exception for network-related errors
class NetworkException extends ApiException {
  NetworkException(String message) : super(message);

  @override
  String toString() => 'NetworkException: $message';
}

/// Exception for validation errors
class ValidationException extends ApiException {
  final Map<String, List<String>>? fieldErrors;

  ValidationException(
    String message, {
    this.fieldErrors,
    String? status,
    Map<String, dynamic>? data,
  }) : super(message, status: status, data: data);

  @override
  String toString() => 'ValidationException: $message';
}
