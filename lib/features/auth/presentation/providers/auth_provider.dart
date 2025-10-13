import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/authenticationModel.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../data/repositories/auth_repository_impl.dart';

// Repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl();
});

/// Authentication state
enum AuthStatus { initial, loading, authenticated, unauthenticated, error }

/// Authentication state class
class AuthState {
  final AuthStatus status;
  final AuthenticationModel? user;
  final String? errorMessage;

  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.errorMessage,
  });

  AuthState copyWith({
    AuthStatus? status,
    AuthenticationModel? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isAuthenticated =>
      status == AuthStatus.authenticated && user != null;
  bool get isLoading => status == AuthStatus.loading;
  bool get hasError => status == AuthStatus.error;
}

/// Authentication notifier using Riverpod
class AuthNotifier extends Notifier<AuthState> {
  late final AuthRepository _authRepository;

  @override
  AuthState build() {
    // Initialize repository here since we can't pass it through constructor in new Riverpod
    _authRepository = ref.read(authRepositoryProvider);

    // // Schedule checkAuthStatus to run after the build is complete
    // Future.microtask(() => checkAuthStatus());

    return const AuthState();
  }

  Future<Map<String, dynamic>> sendOtp({
    required String mobile,
    required String token,
  }) async {
    try {
      return await _authRepository.sendOtp(mobile, token);
    } catch (e) {
      // Parse error type and rethrow for UI to handle
      final errorString = e.toString().replaceFirst('Exception: ', '');
      if (errorString.startsWith('API_ERROR:') ||
          errorString.startsWith('SESSION_EXPIRED:') ||
          errorString.startsWith('NETWORK_ERROR:')) {
        rethrow;
      }
      throw Exception('API_ERROR:${errorString}');
    }
  }

  Future<AuthenticationModel> verifyOtp({
    required String mobile,
    required String otp,
  }) async {
    try {
      return await _authRepository.verifyOtp(mobile, otp);
    } catch (e) {
      // Parse error type and rethrow for UI to handle
      final errorString = e.toString().replaceFirst('Exception: ', '');
      if (errorString.startsWith('API_ERROR:') ||
          errorString.startsWith('SESSION_EXPIRED:') ||
          errorString.startsWith('NETWORK_ERROR:')) {
        rethrow;
      }
      throw Exception('API_ERROR:${errorString}');
    }
  }

  /// Helper method to parse error type and message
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
      return {'type': 'unknown', 'title': 'Error', 'message': errorString};
    }
  }

  /// Check if user is already authenticated
  Future<void> checkAuthStatus() async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      print('🔐 Starting auth status check...');

      // Add a timeout to prevent infinite hanging
      final user = await _authRepository.getCurrentUser().timeout(
        const Duration(seconds: 10),
      );

      if (user == null) {
        print('🔐 No user found - setting unauthenticated');
        state = state.copyWith(status: AuthStatus.unauthenticated);
      } else {
        if (user.userDetails != null) {
          print('🔐 User found - setting authenticated');
          state = state.copyWith(status: AuthStatus.authenticated, user: user);
        } else {
          print('🔐 User found but no details - setting unauthenticated');
          state = state.copyWith(status: AuthStatus.unauthenticated);
        }
      }
    } catch (e) {
      print('🔐 Auth check failed: $e');
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        errorMessage: e.toString(),
      );
    }
  }

  /// Login with email and password
  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final user = await _authRepository.login(
        email: email,
        password: password,
      );

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  /// Register new user
  Future<void> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phoneNumber,
  }) async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      final user = await _authRepository.register(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        phoneNumber: phoneNumber,
      );

      state = state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        errorMessage: null,
      );
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
      rethrow;
    }
  }

  /// Logout current user
  Future<void> logout() async {
    state = state.copyWith(status: AuthStatus.loading);

    try {
      await _authRepository.logout();
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        user: null,
        errorMessage: null,
      );
    } catch (e) {
      // Even if logout fails on server, clear local state
      state = state.copyWith(
        status: AuthStatus.unauthenticated,
        user: null,
        errorMessage: null,
      );
    }
  }

  /// Update user profile

  /// Clear error message
  void clearError() {
    state = state.copyWith(
      status: state.user != null
          ? AuthStatus.authenticated
          : AuthStatus.unauthenticated,
      errorMessage: null,
    );
  }
}

/// Auth provider instance
final authProvider = NotifierProvider<AuthNotifier, AuthState>(
  () => AuthNotifier(),
);

/// Convenience providers
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

final currentUserProvider = Provider<AuthenticationModel?>((ref) {
  return ref.watch(authProvider).user;
});
