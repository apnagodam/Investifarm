import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:investifarm/features/sbt/presentation/provider/sbt_provider.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../core/services/connectivity_service.dart';
import 'main_screen.dart';
import 'no_internet_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    print('🚀 Splash screen initializing...');

    // Initialize animation controller
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    // Setup animations
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    // Start animation and auth check sequence
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // If we have internet, check auth status
      await ref.read(authProvider.notifier).checkAuthStatus();

      if (ref.read(authProvider).status == AuthStatus.authenticated) {
        await ref.read(sbtProvider.notifier).loadSbtCommodities();
      }

      _startSplashSequence();
    });

    // Ultimate fallback - ensure we always navigate within 10 seconds
    Timer(const Duration(seconds: 10), () {
      if (mounted) {
        print('⚠️ Ultimate fallback triggered - navigating to main screen');
        _navigateToMainScreen();
      }
    });
  }

  void _startSplashSequence() async {
    // Start the animation
    _animationController.forward();

    // Wait for animation to start, then begin the process
    await Future.delayed(const Duration(milliseconds: 500));

    if (!mounted) return;

    try {
      // Check connectivity first
      print('🔍 Checking connectivity...');
      final hasInternet = await ConnectivityChecker.hasInternetConnection();

      if (!hasInternet) {
        print('❌ No internet connection detected');
        // Wait for animation to complete, then show no internet screen
        await Future.delayed(const Duration(milliseconds: 1500));
        if (mounted) {
          _navigateToNoInternetScreen();
        }
        return;
      }

      print('✅ Internet connection available, checking auth...');

      // Wait a bit more for better UX, then navigate
      await Future.delayed(const Duration(milliseconds: 1000));

      if (mounted) {
        print('🚀 Navigating to main screen');
        _navigateToMainScreen();
      }
    } catch (e) {
      print('❌ Error in splash sequence: $e');
      // On any error, navigate to main screen after a delay
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        _navigateToMainScreen();
      }
    }
  }

  void _navigateToNoInternetScreen() {
    if (mounted && !_hasNavigated) {
      _hasNavigated = true;
      print('📱 Navigating to no internet screen');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => NoInternetScreen(
            onRetry: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const SplashScreen()),
              );
            },
          ),
        ),
      );
    }
  }

  void _navigateToMainScreen() {
    if (mounted && !_hasNavigated) {
      _hasNavigated = true;
      print('📱 Navigating to main screen');
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainScreen()),
      );
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Set system UI overlay based on theme
    final isDark = Theme.of(context).brightness == Brightness.dark;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.light,
        systemNavigationBarColor: Theme.of(context).primaryColor,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withOpacity(0.8),
              Theme.of(context).primaryColor.withOpacity(0.6),
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated logo/icon
              AnimatedBuilder(
                animation: _animationController,
                builder: (context, child) {
                  return Transform.scale(
                    scale: _scaleAnimation.value,
                    child: FadeTransition(
                      opacity: _fadeAnimation,
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(30),
                          child: Padding(
                            padding: const EdgeInsets.all(0.0),
                            child: Image.asset(
                              'assets/logo.png',
                              fit: BoxFit.fill,
                              errorBuilder: (context, error, stackTrace) {
                                // Fallback to icon if image fails to load
                                return Icon(
                                  Icons.trending_up,
                                  size: 60,
                                  color: Colors.green.shade900,
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 30),

              // App name with fade animation
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: Column(
                      children: [
                        const Text(
                          'InvestiFarm',
                          style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Smart Trading, Smart Growth',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.white.withValues(alpha: 0.9),
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 60),

              // Loading indicator
              AnimatedBuilder(
                animation: _fadeAnimation,
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
