import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:investifarm/features/sbt/presentation/provider/sbt_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/theme_settings_widget.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/widgets/auth_bottom_sheets.dart';
import '../features/auth/presentation/widgets/auth_widgets.dart';
import 'sbt_commodity_detail_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load portfolio data when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(sbtProvider.notifier).loadPortfolio();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Load portfolio data for authenticated users
    final isAuthenticated = ref.watch(authProvider).isAuthenticated;

    // Load portfolio data when user is authenticated
    if (isAuthenticated) {
      // Use post-frame callback to avoid calling during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        // Load portfolio if not already loading and no data exists
        final portfolioState = ref.read(sbtProvider);
        if (!portfolioState.isPortfolioLoading &&
            portfolioState.portfolio == null) {
          ref.read(sbtProvider.notifier).loadPortfolio();
        }
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Investi-Farm',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        actions: const [ThemeToggleButton()],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Refresh portfolio data
          await ref.read(sbtProvider.notifier).refreshPortfolio();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome section
              _buildWelcomeSection(context, ref),

              const SizedBox(height: 30),

              // Show different content based on authentication status
              if (ref.watch(authProvider).isAuthenticated) ...[
                // Quick Stats for authenticated users
                Text(
                  'Quick Stats',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),

                const SizedBox(height: 16),

                // Portfolio stats with loading states
                _buildPortfolioStats(context, ref),

                const SizedBox(height: 30),

                // Recent Activities for authenticated users
                Text(
                  'Recent Trades',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
              ] else ...[
                // Authentication Quick Actions for non-authenticated users
                const QuickAuthButtons(),

                const SizedBox(height: 20),

                // Available Markets for non-authenticated users
                Text(
                  'Available Markets',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
              ],
              sbtLayout(context, ref),
              const SizedBox(height: 16),

              // Action buttons
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPortfolioStats(BuildContext context, WidgetRef ref) {
    final sbtState = ref.watch(sbtProvider);

    if (sbtState.isPortfolioLoading) {
      // Show loading skeleton
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildLoadingStatCard(context, 'Portfolio Value'),
              ),
              const SizedBox(width: 16),
              Expanded(child: _buildLoadingStatCard(context, 'Change')),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildLoadingStatCard(context, 'Total Weight')),
              const SizedBox(width: 16),
              Expanded(child: _buildLoadingStatCard(context, 'Total Bags')),
            ],
          ),
        ],
      );
    }

    if (sbtState.portfolioError != null) {
      // Show error state with retry
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade600, size: 32),
            const SizedBox(height: 8),
            Text(
              'Failed to load portfolio',
              style: TextStyle(
                color: Colors.red.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              sbtState.portfolioError!,
              style: TextStyle(color: Colors.red.shade600, fontSize: 12),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () =>
                  ref.read(sbtProvider.notifier).refreshPortfolio(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade600,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    // Show actual portfolio data
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Portfolio Value',
                '₹${ref.watch(totalPortfolioValueProvider).toStringAsFixed(2)}',
                Icons.trending_up,
                Theme.of(context).primaryColor,
              ),
            ),
            // const SizedBox(width: 16),
            // Expanded(
            //   child: _buildStatCard(
            //     context,
            //     'Change',
            //     '+2.5%', // TODO: Calculate actual change when available from API
            //     Icons.show_chart,
            //     Colors.blue,
            //   ),
            // ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                'Total Weight',
                '${(num.parse(ref.watch(totalWeightProvider)) / 100).toStringAsFixed(2)} MT',
                Icons.pie_chart,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                'Total Bags',
                '${ref.watch(totalBagsProvider)} bags',
                Icons.inventory_2,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLoadingStatCard(BuildContext context, String title) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withOpacity(0.5)
                : Colors.grey.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: context.textSecondary,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Build welcome section with authentication state
  Widget _buildWelcomeSection(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);
    final user = authState.user;
    final isAuthenticated = ref.watch(authProvider).isAuthenticated;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).primaryColor,
            Theme.of(context).primaryColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).primaryColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAuthenticated
                          ? 'Welcome back!'
                          : 'Welcome to\nInvesti-Farm',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isAuthenticated)
                      Text(
                        'Hello, ${user?.userDetails?.fname ?? 'User'}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                icon: CircleAvatar(
                  radius: 22,
                  backgroundColor: Colors.white.withOpacity(0.2),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: Colors.white,
                    child: Text(
                      _getUserInitials(user),
                      style: TextStyle(
                        color: Theme.of(context).primaryColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                onSelected: (value) {
                  if (value == 'logout') {
                    ref.read(authProvider.notifier).logout();
                  } else if (value == 'login') {
                    showLoginBottomSheet(context);
                  } else if (value == 'register') {
                    showRegisterBottomSheet(context);
                  }
                },
                itemBuilder: (context) =>
                    ref.watch(authProvider).isAuthenticated
                    ? [
                        // Menu items for authenticated users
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
                              const Text(
                                'Logout',
                                style: TextStyle(color: Colors.red),
                              ),
                            ],
                          ),
                        ),
                      ]
                    : [
                        // Menu items for non-authenticated users
                        PopupMenuItem(
                          value: 'login',
                          child: Row(
                            children: [
                              const Icon(Icons.login, color: Colors.green),
                              const SizedBox(width: 12),
                              const Text(
                                'Sign In',
                                style: TextStyle(color: Colors.green),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'register',
                          child: Row(
                            children: [
                              const Icon(Icons.person_add, color: Colors.blue),
                              const SizedBox(width: 12),
                              const Text(
                                'Sign Up',
                                style: TextStyle(color: Colors.blue),
                              ),
                            ],
                          ),
                        ),
                        const PopupMenuDivider(),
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
                      ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            isAuthenticated
                ? 'Ready to grow your investments?'
                : 'Join thousands of farmers and traders',
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          if (!isAuthenticated) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => showLoginBottomSheet(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Theme.of(context).primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Sign In',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => showRegisterBottomSheet(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Sign Up',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget sbtLayout(BuildContext context, WidgetRef ref) {
    final sbtState = ref.watch(sbtProvider);

    // Load SBT commodities if not already loaded
    if (!sbtState.isLoading &&
        sbtState.sbtCommodities == null &&
        sbtState.error == null) {
      // Use post-frame callback to avoid calling during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(sbtProvider.notifier).loadSbtCommodities();
      });
    }

    // Show loading indicator
    if (sbtState.isLoading) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: context.isDarkMode
                  ? Colors.black.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 16),
            Text('Loading commodities...'),
          ],
        ),
      );
    }

    // Show error state
    if (sbtState.error != null) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: context.isDarkMode
                  ? Colors.black.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Failed to load commodities'),
                  const SizedBox(height: 4),
                  TextButton(
                    onPressed: () =>
                        ref.read(sbtProvider.notifier).loadSbtCommodities(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final dataList = sbtState.sbtCommodities?.data ?? [];

    // Show empty state
    if (dataList.isEmpty) {
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: context.isDarkMode
                  ? Colors.black.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: Colors.blue),
            SizedBox(width: 16),
            Text('No commodities available'),
          ],
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: dataList.length,
      itemBuilder: (BuildContext context, int index) {
        final commodity = dataList[index];
        final sbtType = commodity.sbtType.toString();

        Color typeColor;
        IconData typeIcon;

        switch (sbtType) {
          case "2":
            typeColor = Colors.amber.shade700;
            typeIcon = Icons.factory;
            break;
          case "1":
            typeColor = Colors.green.shade700;
            typeIcon = Icons.warehouse;
            break;
          default:
            typeColor = Colors.red.shade700;
            typeIcon = Icons.store;
        }

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: context.cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: typeColor.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: context.isDarkMode
                    ? Colors.black.withOpacity(0.2)
                    : Colors.grey.withOpacity(0.1),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      SbtCommodityDetailScreen(commodity: commodity),
                ),
              );
            },
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with commodity name and type
                  Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: typeColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(typeIcon, color: typeColor, size: 18),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${commodity.commodity} - ${commodity.district}',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Price information
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Best Buyer',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '₹${num.parse('${commodity.bestBuyer ?? 0.0}').toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Best Seller',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '₹${num.parse('${commodity.bestSeller ?? 0.0}').toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: context.textSecondary,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
}
