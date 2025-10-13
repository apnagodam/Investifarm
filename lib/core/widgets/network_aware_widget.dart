import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/connectivity_service.dart';
import '../../screens/no_internet_screen.dart';

/// A wrapper widget that checks for internet connectivity before showing content
class NetworkAwareWidget extends ConsumerStatefulWidget {
  final Widget child;
  final Widget? offlineWidget;
  final bool showOfflineBanner;
  final VoidCallback? onRetry;
  final String? offlineMessage;

  const NetworkAwareWidget({
    super.key,
    required this.child,
    this.offlineWidget,
    this.showOfflineBanner = true,
    this.onRetry,
    this.offlineMessage,
  });

  @override
  ConsumerState<NetworkAwareWidget> createState() => _NetworkAwareWidgetState();
}

class _NetworkAwareWidgetState extends ConsumerState<NetworkAwareWidget> {
  bool _isChecking = true;
  bool _isOnline = false;

  @override
  void initState() {
    super.initState();
    _checkConnectivity();
  }

  Future<void> _checkConnectivity() async {
    if (!mounted) return;

    setState(() {
      _isChecking = true;
    });

    try {
      final hasConnection = await ConnectivityChecker.hasInternetConnection();

      if (mounted) {
        setState(() {
          _isOnline = hasConnection;
          _isChecking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isOnline = false;
          _isChecking = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isChecking) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Checking connection...',
                style: TextStyle(
                  color: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.color?.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isOnline) {
      return widget.offlineWidget ??
          NoInternetScreen(
            onRetry: widget.onRetry ?? _checkConnectivity,
            customMessage: widget.offlineMessage,
          );
    }

    // Show online content with optional offline banner
    return Column(
      children: [
        // Show offline banner if enabled and we're offline
        if (widget.showOfflineBanner && !_isOnline)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: Colors.orange.shade600,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.signal_wifi_connected_no_internet_4,
                  color: Colors.white,
                  size: 16,
                ),
                const SizedBox(width: 8),
                const Text(
                  'Limited connectivity - some features may not work',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

        // Main content
        Expanded(child: widget.child),
      ],
    );
  }
}

/// A simpler connectivity-aware builder widget
class ConnectivityBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, bool isOnline) builder;
  final Duration timeout;

  const ConnectivityBuilder({
    super.key,
    required this.builder,
    this.timeout = const Duration(seconds: 10),
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: ConnectivityChecker.hasInternetConnection(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final isOnline = snapshot.data ?? false;
        return builder(context, isOnline);
      },
    );
  }
}

/// Mixin for screens that need internet connectivity
mixin NetworkAwareMixin<T extends StatefulWidget> on State<T> {
  bool _isOnline = false;
  bool _isCheckingConnectivity = false;

  bool get isOnline => _isOnline;
  bool get isCheckingConnectivity => _isCheckingConnectivity;

  @override
  void initState() {
    super.initState();
    checkConnectivity();
  }

  Future<void> checkConnectivity() async {
    if (!mounted) return;

    setState(() {
      _isCheckingConnectivity = true;
    });

    try {
      final hasConnection = await ConnectivityChecker.hasInternetConnection();

      if (mounted) {
        setState(() {
          _isOnline = hasConnection;
          _isCheckingConnectivity = false;
        });

        onConnectivityChanged(hasConnection);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isOnline = false;
          _isCheckingConnectivity = false;
        });

        onConnectivityChanged(false);
      }
    }
  }

  /// Override this method to handle connectivity changes
  void onConnectivityChanged(bool isOnline) {
    // Default implementation - override in your widget
  }

  /// Show a no internet screen
  Widget buildNoInternetScreen({VoidCallback? onRetry, String? message}) {
    return NoInternetScreen(
      onRetry: onRetry ?? checkConnectivity,
      customMessage: message,
    );
  }

  /// Show an offline banner
  Widget buildOfflineBanner() {
    if (_isOnline) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: Colors.red.shade600,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          const Text(
            'No internet connection',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
