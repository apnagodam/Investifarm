import '../entities/authenticationModel.dart';

/// Authentication repository interface
abstract class AuthRepository {
  /// Login with email and password
  Future<AuthenticationModel> login({
    required String email,
    required String password,
  });
  Future<Map<String, dynamic>> sendOtp(String mobile, String token);
  Future<AuthenticationModel> verifyOtp(String mobile, String otp);

  /// Register new user
  Future<AuthenticationModel> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  });

  /// Logout current user
  Future<void> logout();

  /// Get current authenticated user
  Future<AuthenticationModel?> getCurrentUser();

  /// Check if user is authenticated
  Future<bool> isAuthenticated();

  /// Delete user account
  Future<void> deleteAccount();
}
