import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:investifarm/core/network/network_service.dart';
import '../../domain/entities/authenticationModel.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../../../core/network/dio_singleton.dart';
import '../../../../core/storage/shared_preferences_singleton.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/services/connectivity_service.dart';

/// Implementation of AuthRepository for authentication
class AuthRepositoryImpl implements AuthRepository {
  final DioSingleton _dioSingleton = DioSingleton.getInstance();
  late final NetworkService _networkService;
  final SharedPreferencesSingleton _prefs =
      SharedPreferencesSingleton.getInstance();

  AuthRepositoryImpl() {
    _networkService = NetworkService(_dioSingleton.dio);
  }

  /// Flag to use mock API for development (you can toggle this)
  static bool _useMockApi = false;

  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'current_user';

  @override
  Future<AuthenticationModel> login({
    required String email,
    required String password,
  }) async {
    try {
      // For mock API, simulate login
      if (_useMockApi) {
        await Future.delayed(
          const Duration(seconds: 1),
        ); // Simulate network delay

        // Mock validation
        if (email.isEmpty || password.isEmpty) {
          throw Exception('Email and password are required');
        }

        if (!email.contains('@')) {
          throw Exception('Please enter a valid email address');
        }

        if (password.length < 6) {
          throw Exception('Password must be at least 6 characters');
        }

        // Create mock authentication model
        final authModel = AuthenticationModel(
          authorization: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
          userDetails: UserDetailsAuth(
            id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
            email: email,
            fname: 'John',
            lname: 'Doe',
          ),
          status: 'success',
          message: 'Login successful',
        );

        // Store token and user data
        if (authModel.authorization != null &&
            authModel.authorization!.isNotEmpty) {
          await _prefs.setString(_tokenKey, authModel.authorization!);
          await _prefs.setString(_userKey, authModel.toJson());
          print('🔐 Mock authentication data stored successfully');
        }

        return authModel;
      }

      // Real API implementation
      final response = await _dioSingleton.dio.post(
        '${ApiConstants.baseUrl}/auth/login',
        data: {'email': email, 'password': password},
      );

      final authModel = AuthenticationModel.fromJson(response.data);

      // Store authentication data
      if (authModel.authorization != null &&
          authModel.authorization!.isNotEmpty) {
        await _prefs.setString(_tokenKey, authModel.authorization!);
        await _prefs.setString(_userKey, authModel.toJson());
        print('🔐 Authentication data stored successfully');
      } else {
        throw Exception('No authentication token received from server');
      }

      return authModel;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid email or password');
      } else if (e.response?.statusCode == 422) {
        throw Exception('Please check your input and try again');
      }
      throw Exception('Login failed. Please try again.');
    } catch (e) {
      throw Exception('Login failed: ${e.toString()}');
    }
  }

  @override
  Future<AuthenticationModel> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    try {
      // For mock API, simulate registration
      if (_useMockApi) {
        await Future.delayed(
          const Duration(seconds: 1),
        ); // Simulate network delay

        // Mock validation
        if (email.isEmpty ||
            password.isEmpty ||
            firstName.isEmpty ||
            lastName.isEmpty) {
          throw Exception('All fields are required');
        }

        if (!email.contains('@')) {
          throw Exception('Please enter a valid email address');
        }

        if (password.length < 6) {
          throw Exception('Password must be at least 6 characters');
        }

        // Create mock authentication model
        final authModel = AuthenticationModel(
          authorization: 'mock_token_${DateTime.now().millisecondsSinceEpoch}',
          userDetails: UserDetailsAuth(
            id: 'mock_${DateTime.now().millisecondsSinceEpoch}',
            email: email,
            fname: firstName,
            lname: lastName,
            phone: phoneNumber,
          ),
          status: 'success',
          message: 'Registration successful',
        );

        // Store token and user data
        await _prefs.setString(_tokenKey, authModel.authorization ?? '');
        await _prefs.setString(_userKey, authModel.toJson());

        return authModel;
      }

      // Real API implementation
      final response = await _dioSingleton.dio.post(
        '${ApiConstants.baseUrl}/auth/register',
        data: {
          'email': email,
          'password': password,
          'firstName': firstName,
          'lastName': lastName,
          'phoneNumber': phoneNumber,
        },
      );

      final userData = response.data['user'];
      final token = response.data['token'];

      // Store authentication data
      await _prefs.setString(_tokenKey, token);
      await _prefs.setString(_userKey, userData.toString());

      return AuthenticationModel.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw Exception('An account with this email already exists');
      } else if (e.response?.statusCode == 422) {
        throw Exception('Please check your input and try again');
      }
      throw Exception('Registration failed. Please try again.');
    } catch (e) {
      throw Exception('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _prefs.clearAllUserData();
    } catch (e) {
      // Even if logout fails, ensure local data is cleared
      try {
        await _prefs.clearAllUserData();
      } catch (clearError) {
        // Last resort: clear essential auth data
        await _prefs.remove(_tokenKey);
        await _prefs.remove(_userKey);
        print('❌ Fallback cleanup completed: $clearError');
      }
    }
  }

  @override
  Future<AuthenticationModel?> getCurrentUser() async {
    try {
      final token = await _prefs.getString(_tokenKey);

      if (token == null || token.isEmpty) {
        print('🔐 No stored token found');
        return null;
      }

      // Check internet connectivity before making API call
      final hasInternet = await ConnectivityChecker.hasInternetConnection();
      if (!hasInternet) {
        print(
          '🔐 No internet connection - using cached user data if available',
        );
        final cachedUserJson = await _prefs.getString(_userKey);
        if (cachedUserJson != null && cachedUserJson.isNotEmpty) {
          try {
            return authenticationModelFromMap(cachedUserJson);
          } catch (e) {
            print('🔐 Error parsing cached user data: $e');
          }
        }
        throw Exception('No internet connection and no cached user data');
      }

      final response = await _dioSingleton.dio.get(
        UrlHelper.userDetails,
        options: Options(
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
        ),
      );

      // Handle null or empty response
      if (response.data == null) {
        print('🔐 Received null response from server');
        return null;
      }

      final responseData = response.data as Map<String, dynamic>;
      final status = responseData['status']?.toString();

      // Check API response status
      if (status != "1") {
        final message =
            responseData['message']?.toString() ??
            responseData['msg']?.toString() ??
            'Unable to fetch user data';

        if (status == "3") {
          print('🔐 Session expired (status: 3), logging out user');
          await logout(); // Clear stored data
          return null;
        }

        // For other error statuses, log and return null (don't throw as this is called during auth check)
        print('🔐 API error getting current user: $message');
        return null;
      }

      final freshUser = authenticationModelFromMap(jsonEncode(response.data));

      // Check if user details are valid
      if (freshUser.userDetails == null) {
        print('🔐 Received user with null details');
        return null;
      }

      await _prefs.setString(_userKey, freshUser.toJson());

      return freshUser;
    } on DioException catch (e) {
      print('🔐 Dio error getting current user: ${e.message}');
      // For network errors, don't clear token (might be temporary)
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        print('🔐 Network error - keeping token for retry');
        return null;
      }

      // For auth errors (401), clear token
      if (e.response?.statusCode == 401) {
        print('🔐 Unauthorized - clearing token');
        await logout();
      }

      return null;
    } catch (e) {
      print('🔐 Unknown error getting current user: $e');
      return null;
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await _prefs.getString(_tokenKey);
    return token != null;
  }

  @override
  Future<Map<String, dynamic>> sendOtp(String mobile, String token) async {
    try {
      final response = await _networkService.post(
        UrlHelper.sendOtp,
        queryParameters: {
          'number': mobile.toString(),
          'token': token.toString(),
          'app_type': "User",
        },
      );

      // Check API response status
      final responseData = response.data as Map<String, dynamic>;
      final status = responseData['status']?.toString();

      if (status != "1") {
        final message =
            responseData['message']?.toString() ??
            responseData['msg']?.toString() ??
            'Failed to send OTP. Please try again.';

        // Handle specific status codes
        if (status == "3") {
          print('🔐 Session expired (status: 3) in sendOtp, logging out user');
          await logout();
          throw Exception('SESSION_EXPIRED:$message');
        }

        // Throw error with API message for UI to handle
        throw Exception('API_ERROR:$message');
      }

      return responseData;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw Exception(
          'NETWORK_ERROR:Network connection failed. Please check your internet connection and try again.',
        );
      }

      if (e.response?.statusCode == 401) {
        await logout();
        throw Exception(
          'SESSION_EXPIRED:Your session has expired. Please login again.',
        );
      }

      // Try to extract error message from response
      if (e.response?.data != null) {
        final responseData = e.response!.data as Map<String, dynamic>;
        final message =
            responseData['message']?.toString() ??
            responseData['msg']?.toString() ??
            'Server error occurred. Please try again.';
        throw Exception('API_ERROR:$message');
      }

      throw Exception('API_ERROR:Failed to send OTP. Please try again.');
    } catch (e) {
      if (e.toString().startsWith('Exception: API_ERROR:') ||
          e.toString().startsWith('Exception: SESSION_EXPIRED:') ||
          e.toString().startsWith('Exception: NETWORK_ERROR:')) {
        rethrow;
      }
      throw Exception(
        'API_ERROR:An unexpected error occurred while sending OTP. Please try again.',
      );
    }
  }

  @override
  Future<AuthenticationModel> verifyOtp(String mobile, String otp) async {
    try {
      final response = await _networkService.post(
        UrlHelper.verifyOtp,
        queryParameters: {
          'number': mobile,
          'otp': otp,
          'app_type': "User".toUpperCase(),
        },
      );

      final responseData = response.data as Map<String, dynamic>;
      final status = responseData['status']?.toString();

      if (status != "1") {
        final message =
            responseData['message']?.toString() ??
            responseData['msg']?.toString() ??
            'OTP verification failed. Please try again.';

        // Handle specific status codes
        if (status == "3") {
          print(
            '🔐 Session expired (status: 3) in verifyOtp, logging out user',
          );
          await logout();
          throw Exception('SESSION_EXPIRED:$message');
        }

        // Throw error with API message for UI to handle
        throw Exception('API_ERROR:$message');
      }

      final authModel = authenticationModelFromMap(jsonEncode(response.data));

      // Store authentication data if successful
      if (authModel.authorization != null &&
          authModel.authorization!.isNotEmpty) {
        await _prefs.setString(_tokenKey, authModel.authorization!);
        await _prefs.setString(_userKey, authModel.toJson());
        print(
          '🔐 Authentication data stored successfully after OTP verification',
        );
      }

      return authModel;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout ||
          e.type == DioExceptionType.connectionError) {
        throw Exception(
          'NETWORK_ERROR:Network connection failed. Please check your internet connection and try again.',
        );
      }

      if (e.response?.statusCode == 401) {
        await logout();
        throw Exception(
          'SESSION_EXPIRED:Your session has expired. Please login again.',
        );
      }

      // Try to extract error message from response
      if (e.response?.data != null) {
        final responseData = e.response!.data as Map<String, dynamic>;
        final message =
            responseData['message']?.toString() ??
            responseData['msg']?.toString() ??
            'OTP verification failed. Please try again.';
        throw Exception('API_ERROR:$message');
      }

      throw Exception('API_ERROR:OTP verification failed. Please try again.');
    } catch (e) {
      if (e.toString().startsWith('Exception: API_ERROR:') ||
          e.toString().startsWith('Exception: SESSION_EXPIRED:') ||
          e.toString().startsWith('Exception: NETWORK_ERROR:')) {
        rethrow;
      }
      throw Exception(
        'API_ERROR:An unexpected error occurred during OTP verification. Please try again.',
      );
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      if (_useMockApi) {
        await Future.delayed(const Duration(seconds: 1));
        await logout();
        return;
      }

      final token = await _prefs.getString(_tokenKey);
      await _dioSingleton.dio.delete(
        '${ApiConstants.baseUrl}/auth/account',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      await logout();
    } catch (e) {
      throw Exception('Failed to delete account: ${e.toString()}');
    }
  }
}
