import 'package:dio/dio.dart';
import '../constants/api_constants.dart';
import '../storage/shared_preferences_singleton.dart';

/// Singleton class for Dio HTTP client
class DioSingleton {
  static DioSingleton? _instance;
  static Dio? _dio;

  // Private constructor
  DioSingleton._internal();

  /// Get singleton instance
  static DioSingleton getInstance() {
    _instance ??= DioSingleton._internal();
    return _instance!;
  }

  /// Get Dio instance with configuration
  Dio get dio {
    if (_dio == null) {
      _dio = Dio();
      _configureDio();
    }
    return _dio!;
  }

  /// Configure Dio with base options and interceptors
  void _configureDio() {
    if (_dio == null) return;

    // Base options
    _dio!.options = BaseOptions(
      baseUrl: UrlHelper.baseUrl,
      connectTimeout: Duration(milliseconds: ApiConstants.connectTimeout),
      receiveTimeout: Duration(milliseconds: ApiConstants.receiveTimeout),
      sendTimeout: Duration(milliseconds: ApiConstants.sendTimeout),
      headers: ApiConstants.headers,
      responseType: ResponseType.json,
      followRedirects: true,
      validateStatus: (status) {
        return status != null && status < 500; // Accept status codes < 500
      },
    );

    // Add logging interceptor
    _dio!.interceptors.add(
      LogInterceptor(
        request: true,
        requestHeader: true,
        requestBody: true,
        responseHeader: true,
        responseBody: true,
        error: true,
        logPrint: (object) {
          // Custom log print function for better formatting
          print('[DIO] $object');
        },
      ),
    );

    // Add authentication interceptor
    _dio!.interceptors.add(
      InterceptorsWrapper(
        onRequest:
            (RequestOptions options, RequestInterceptorHandler handler) async {
              // Add authentication token if available
              final token = await _getAuthToken();
              if (token != null && token.isNotEmpty) {
                options.headers = {'Authorization': token};
              }

              // Add request timestamp
              options.headers['X-Request-Time'] = DateTime.now()
                  .toIso8601String();

              handler.next(options);
            },
        onResponse: (Response response, ResponseInterceptorHandler handler) {
          // Handle successful responses
          print('[DIO] Response received: ${response.statusCode}');
          handler.next(response);
        },
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          print('[DIO] Error occurred: ${error.message}');

          handler.next(error);
        },
      ),
    );

    // Add retry interceptor for network failures
    _dio!.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          if (_shouldRetry(error)) {
            try {
              print('[DIO] Retrying request...');
              final response = await _dio!.request(
                error.requestOptions.path,
                options: Options(
                  method: error.requestOptions.method,
                  headers: error.requestOptions.headers,
                ),
                data: error.requestOptions.data,
                queryParameters: error.requestOptions.queryParameters,
              );
              return handler.resolve(response);
            } catch (e) {
              print('[DIO] Retry failed: $e');
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  /// Get authentication token from secure storage
  Future<String?> _getAuthToken() async {
    try {
      final prefs = await SharedPreferencesSingleton.getInstance().preferences;
      return prefs.getString('auth_token');
    } catch (e) {
      print('[DIO] Error getting auth token: $e');
      return null;
    }
  }

  /// Check if request should be retried
  bool _shouldRetry(DioException error) {
    return error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout ||
        (error.response?.statusCode != null &&
            error.response!.statusCode! >= 500);
  }

  /// Update base URL
  void updateBaseUrl(String newBaseUrl) {
    _dio?.options.baseUrl = newBaseUrl;
  }

  /// Add custom header
  void addHeader(String key, String value) {
    _dio?.options.headers[key] = value;
  }

  /// Remove header
  void removeHeader(String key) {
    _dio?.options.headers.remove(key);
  }

  /// Clear all custom headers
  void clearHeaders() {
    _dio?.options.headers.clear();
    _dio?.options.headers.addAll(ApiConstants.headers);
  }

  /// Reset Dio instance (useful for logout)
  void reset() {
    _dio?.close();
    _dio = null;
    _configureDio();
  }

  /// Close Dio instance
  void close() {
    _dio?.close();
    _dio = null;
  }
}
