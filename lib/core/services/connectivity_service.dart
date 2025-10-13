import 'dart:async';
import 'dart:io';

/// Simple connectivity checker utility
class ConnectivityChecker {
  /// Check if device has internet connection
  static Future<bool> hasInternetConnection() async {
    try {
      // Try to lookup Google's public DNS
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 10));

      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    } catch (e) {
      return false;
    }
  }

  /// Check connectivity with custom host
  static Future<bool> checkHost(String host) async {
    try {
      final result = await InternetAddress.lookup(
        host,
      ).timeout(const Duration(seconds: 8));

      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}
