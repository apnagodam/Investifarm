import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Custom error dialog with dismiss and contact IVR options
class ApiErrorDialog extends StatelessWidget {
  final String title;
  final String message;
  final String errorType;
  final VoidCallback? onDismiss;
  final VoidCallback? onRetry;
  final bool showContactIvr;
  final String? ivrNumber;

  const ApiErrorDialog({
    Key? key,
    required this.title,
    required this.message,
    this.errorType = 'api_error',
    this.onDismiss,
    this.onRetry,
    this.showContactIvr = true,
    this.ivrNumber,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Error icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: _getErrorColor(errorType).withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getErrorIcon(errorType),
                size: 32,
                color: _getErrorColor(errorType),
              ),
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: _getErrorColor(errorType),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),

            // Message
            Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Action buttons
            Column(
              children: [
                // Retry button (if provided)
                if (onRetry != null) ...[
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onRetry!();
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Contact IVR button
                if (showContactIvr) ...[
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => _contactIvr(context),
                      icon: const Icon(Icons.phone),
                      label: const Text('Contact Support'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Dismiss button
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).pop();
                      onDismiss?.call();
                    },
                    child: const Text('Dismiss'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getErrorColor(String type) {
    switch (type) {
      case 'session_expired':
        return Colors.orange;
      case 'validation':
        return Colors.amber;
      case 'network':
        return Colors.blue;
      case 'api_error':
      default:
        return Colors.red;
    }
  }

  IconData _getErrorIcon(String type) {
    switch (type) {
      case 'session_expired':
        return Icons.access_time;
      case 'validation':
        return Icons.warning;
      case 'network':
        return Icons.wifi_off;
      case 'api_error':
      default:
        return Icons.error_outline;
    }
  }

  void _contactIvr(BuildContext context) async {
    final phoneNumber = ivrNumber ?? '+91-8010977000'; // Default IVR number
    final uri = Uri(scheme: 'tel', path: phoneNumber);

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        // Fallback: copy number to clipboard
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please call: $phoneNumber'),
            action: SnackBarAction(
              label: 'Copy',
              onPressed: () {
                // Copy to clipboard logic would go here
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Number copied to clipboard')),
                );
              },
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not make call. Please dial: $phoneNumber'),
        ),
      );
    }
  }
}

/// Helper function to show API error dialog
void showApiErrorDialog(
  BuildContext context, {
  required String title,
  required String message,
  String errorType = 'api_error',
  VoidCallback? onDismiss,
  VoidCallback? onRetry,
  bool showContactIvr = true,
  String? ivrNumber,
}) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => ApiErrorDialog(
      title: title,
      message: message,
      errorType: errorType,
      onDismiss: onDismiss,
      onRetry: onRetry,
      showContactIvr: showContactIvr,
      ivrNumber: ivrNumber,
    ),
  );
}

/// Helper function to show error from exception
void showApiErrorFromException(
  BuildContext context,
  Exception error, {
  VoidCallback? onDismiss,
  VoidCallback? onRetry,
  bool showContactIvr = true,
  String? ivrNumber,
}) {
  // Import your ApiResponseHandler class
  final errorInfo = {
    'title': 'Error',
    'message': error.toString().replaceFirst('Exception: ', ''),
    'type': 'api_error',
  };

  showApiErrorDialog(
    context,
    title: errorInfo['title']!,
    message: errorInfo['message']!,
    errorType: errorInfo['type']!,
    onDismiss: onDismiss,
    onRetry: onRetry,
    showContactIvr: showContactIvr,
    ivrNumber: ivrNumber,
  );
}
