import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dio_singleton.dart';

// Dio provider using singleton
final dioProvider = Provider<Dio>((ref) {
  return DioSingleton.getInstance().dio;
});

// Network service provider
final networkServiceProvider = Provider<NetworkService>((ref) {
  final dio = ref.read(dioProvider);
  return NetworkService(dio);
});

class NetworkService {
  final Dio _dio;

  NetworkService(this._dio);

  // GET request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // POST request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // PUT request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // DELETE request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // Error handler
  Exception _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException(
          'Connection timeout. Please check your internet connection.',
        );

      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        switch (statusCode) {
          case 400:
            return NetworkException('Bad request. Please check your data.');
          case 401:
            return NetworkException('Unauthorized. Please login again.');
          case 403:
            return NetworkException('Forbidden. You don\'t have permission.');
          case 404:
            return NetworkException('Resource not found.');
          case 500:
            return NetworkException(
              'Internal server error. Please try again later.',
            );
          default:
            return NetworkException(
              'Something went wrong. Status code: $statusCode',
            );
        }

      case DioExceptionType.cancel:
        return NetworkException('Request was cancelled.');

      case DioExceptionType.unknown:
        return NetworkException(
          'Network error. Please check your internet connection.',
        );

      default:
        return NetworkException('An unexpected error occurred.');
    }
  }
}

// Custom exception class
class NetworkException implements Exception {
  final String message;

  NetworkException(this.message);

  @override
  String toString() => 'NetworkException: $message';
}
