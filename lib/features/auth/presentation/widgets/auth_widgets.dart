import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_bottom_sheets.dart';

/// Authentication-aware app bar actions
class AuthAppBarActions extends ConsumerWidget {
  const AuthAppBarActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Theme toggle button (always visible)
        IconButton(
          onPressed: () {
            // Toggle theme - you can integrate with your existing theme toggle
          },
          icon: const Icon(Icons.brightness_6_outlined),
          tooltip: 'Toggle Theme',
        ),

        if (user == null) ...[
          // Login button when not authenticated
          TextButton(
            onPressed: () => showLoginBottomSheet(context),
            child: const Text('Login'),
          ),
        ] else ...[
          // User profile menu when authenticated
          PopupMenuButton<String>(
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Text(
                _getUserInitials(user),
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            tooltip: _getUserFullName(user),
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  // Navigate to profile screen
                  break;
                case 'settings':
                  // Navigate to settings screen
                  break;
                case 'logout':
                  ref.read(authProvider.notifier).logout();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Logged out successfully')),
                  );
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person_outline),
                    const SizedBox(width: 12),
                    const Text('Profile'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'settings',
                child: Row(
                  children: [
                    const Icon(Icons.settings_outlined),
                    const SizedBox(width: 12),
                    const Text('Settings'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.red),
                    const SizedBox(width: 12),
                    const Text('Logout', style: TextStyle(color: Colors.red)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  /// Get user initials from AuthenticationModel
  String _getUserInitials(dynamic user) {
    if (user?.userDetails?.fname != null && user?.userDetails?.lname != null) {
      final firstName = user.userDetails.fname.toString();
      final lastName = user.userDetails.lname.toString();
      return '${firstName.isNotEmpty ? firstName[0].toUpperCase() : ''}${lastName.isNotEmpty ? lastName[0].toUpperCase() : ''}';
    }
    return 'U';
  }

  /// Get user full name from AuthenticationModel
  String _getUserFullName(dynamic user) {
    if (user?.userDetails?.fname != null && user?.userDetails?.lname != null) {
      final firstName = user.userDetails.fname.toString();
      final lastName = user.userDetails.lname.toString();
      return '$firstName $lastName'.trim();
    }
    return 'User';
  }
}

/// Authentication status indicator widget
class AuthStatusIndicator extends ConsumerWidget {
  const AuthStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.isLoading) {
      return const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }

    if (authState.hasError) {
      return Tooltip(
        message: authState.errorMessage ?? 'Authentication error',
        child: Icon(
          Icons.error_outline,
          color: Theme.of(context).colorScheme.error,
          size: 20,
        ),
      );
    }

    return Icon(
      authState.isAuthenticated
          ? Icons.check_circle_outline
          : Icons.account_circle_outlined,
      color: authState.isAuthenticated
          ? Colors.green
          : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
      size: 20,
    );
  }
}

/// Quick login/register buttons for home screen
class QuickAuthButtons extends ConsumerWidget {
  const QuickAuthButtons({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.isAuthenticated) {
      return const SizedBox.shrink();
    }

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Get Started',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Create an account or sign in to start tracking your investments',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            // Row(
            //   children: [
            //     Expanded(
            //       child: OutlinedButton(
            //         onPressed: () => showLoginBottomSheet(context),
            //         child: const Text('Sign In'),
            //       ),
            //     ),
            //     const SizedBox(width: 12),
            //     Expanded(
            //       child: ElevatedButton(
            //         onPressed: () => showRegisterBottomSheet(context),
            //         child: const Text('Sign Up'),
            //       ),
            //     ),
            //   ],
            // ),
          ],
        ),
      ),
    );
  }
}

/// Authenticated content wrapper
class AuthenticatedContent extends ConsumerWidget {
  final Widget authenticatedChild;
  final Widget? unauthenticatedChild;
  final String? loginMessage;

  const AuthenticatedContent({
    super.key,
    required this.authenticatedChild,
    this.unauthenticatedChild,
    this.loginMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    if (authState.isAuthenticated) {
      return authenticatedChild;
    }

    return unauthenticatedChild ??
        Center(
          child: Card(
            margin: const EdgeInsets.all(24),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    loginMessage ?? 'Please sign in to continue',
                    style: Theme.of(context).textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      OutlinedButton(
                        onPressed: () => showLoginBottomSheet(context),
                        child: const Text('Sign In'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () => showRegisterBottomSheet(context),
                        child: const Text('Sign Up'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
  }
}
