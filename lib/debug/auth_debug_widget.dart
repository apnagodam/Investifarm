import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/storage/shared_preferences_singleton.dart';
import '../features/auth/presentation/providers/auth_provider.dart';

/// Debug widget to test authentication persistence
class AuthDebugWidget extends ConsumerWidget {
  const AuthDebugWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Auth Debug')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Authentication Status',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text('Status: ${authState.status}'),
                    Text('Is Authenticated: ${authState.isAuthenticated}'),
                    Text('Is Loading: ${authState.isLoading}'),
                    Text('Has Error: ${authState.hasError}'),
                    if (authState.errorMessage != null)
                      Text(
                        'Error: ${authState.errorMessage}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    if (authState.user != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        'User ID: ${authState.user!.userDetails?.id ?? 'N/A'}',
                      ),
                      Text(
                        'Email: ${authState.user!.userDetails?.email ?? 'N/A'}',
                      ),
                      Text(
                        'Name: ${authState.user!.userDetails?.fname ?? 'N/A'} ${authState.user!.userDetails?.lname ?? 'N/A'}',
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Action buttons
            Wrap(
              spacing: 8,
              children: [
                ElevatedButton(
                  onPressed: () async {
                    print('🔍 Manual auth check triggered');
                    await ref.read(authProvider.notifier).checkAuthStatus();
                  },
                  child: const Text('Check Auth Status'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final prefs = SharedPreferencesSingleton.getInstance();
                    await prefs.debugAuthStorage();
                  },
                  child: const Text('Debug Storage'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    await ref.read(authProvider.notifier).logout();
                  },
                  child: const Text('Logout'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    try {
                      await ref
                          .read(authProvider.notifier)
                          .login(
                            email: 'test@example.com',
                            password: 'password123',
                          );
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Login successful')),
                      );
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Login failed: $e'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: const Text('Test Login'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Manual storage test
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Manual Storage Test',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () async {
                        final prefs = SharedPreferencesSingleton.getInstance();
                        await prefs.setString(
                          'test_key',
                          'test_value_${DateTime.now().millisecondsSinceEpoch}',
                        );
                        final value = await prefs.getString('test_key');
                        print('🔍 Stored and retrieved: $value');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Test value: $value')),
                        );
                      },
                      child: const Text('Test SharedPrefs'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
