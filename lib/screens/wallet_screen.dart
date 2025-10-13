import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:investifarm/features/auth/presentation/providers/auth_provider.dart';
import 'package:investifarm/features/wallet/domain/entities/wallet_transactions_list_model.dart';
import 'package:investifarm/features/wallet/presentation/providers/wallet_provider.dart';
import '../features/auth/presentation/widgets/auth_bottom_sheets.dart';
import '../core/theme/theme_settings_widget.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/theme_extensions.dart';
import '../core/utils/pdf_service.dart'; // Import our PDF service
import 'sbt_summary_screen.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key});

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen>
    with TickerProviderStateMixin {
  final TextEditingController _tradeAmountController = TextEditingController();
  final TextEditingController _warehouseAmountController =
      TextEditingController();

  // Tab controllers
  late TabController _mainTabController;
  late TabController _tradeTabController;
  late TabController _warehouseTabController;

  // Date controllers for statement filtering
  DateTime? _tradeFromDate;
  DateTime? _tradeToDate;
  DateTime? _warehouseFromDate;
  DateTime? _warehouseToDate;

  @override
  void initState() {
    super.initState();
    // Initialize default date range (last 30 days)
    final now = DateTime.now();
    final defaultFromDate = now.subtract(const Duration(days: 30));

    _tradeFromDate = defaultFromDate;
    _tradeToDate = now;
    _warehouseFromDate = defaultFromDate;
    _warehouseToDate = now;

    // Initialize tab controllers
    _mainTabController = TabController(length: 2, vsync: this);
    _tradeTabController = TabController(length: 3, vsync: this);
    _warehouseTabController = TabController(length: 3, vsync: this);

    // Add listeners to tab controllers
    _mainTabController.addListener(_handleMainTabChange);
    _tradeTabController.addListener(_handleTradeTabChange);
    _warehouseTabController.addListener(_handleWarehouseTabChange);

    // Load initial wallet statements after providers are initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Add a small delay to ensure providers are fully initialized
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          _loadTradeStatement();
          _loadWarehouseStatement();
        }
      });
    });
  }

  // Show filter dialog for trade statements
  Future<void> _showTradeFilterDialog(BuildContext context) async {
    // Store temporary dates for the dialog
    DateTime? tempFromDate = _tradeFromDate;
    DateTime? tempToDate = _tradeToDate;

    // Calculate date ranges for comparison
    final now = DateTime.now();
    final oneMonthAgo = now.subtract(const Duration(days: 30));
    final threeMonthsAgo = now.subtract(const Duration(days: 90));
    final sixMonthsAgo = now.subtract(const Duration(days: 180));

    // Determine which filter is selected (if any)
    bool isOneMonthSelected = false;
    bool isThreeMonthsSelected = false;
    bool isSixMonthsSelected = false;

    if (tempFromDate != null && tempToDate != null) {
      // Check if dates match our predefined filters (allowing for small time differences)
      final fromDateOnly = DateTime(
        tempFromDate.year,
        tempFromDate.month,
        tempFromDate.day,
      );
      final oneMonthAgoDate = DateTime(
        oneMonthAgo.year,
        oneMonthAgo.month,
        oneMonthAgo.day,
      );
      final threeMonthsAgoDate = DateTime(
        threeMonthsAgo.year,
        threeMonthsAgo.month,
        threeMonthsAgo.day,
      );
      final sixMonthsAgoDate = DateTime(
        sixMonthsAgo.year,
        sixMonthsAgo.month,
        sixMonthsAgo.day,
      );

      isOneMonthSelected =
          fromDateOnly.isAtSameMomentAs(oneMonthAgoDate) ||
          (fromDateOnly.difference(oneMonthAgoDate).inDays.abs() <= 1);

      isThreeMonthsSelected =
          fromDateOnly.isAtSameMomentAs(threeMonthsAgoDate) ||
          (fromDateOnly.difference(threeMonthsAgoDate).inDays.abs() <= 1);

      isSixMonthsSelected =
          fromDateOnly.isAtSameMomentAs(sixMonthsAgoDate) ||
          (fromDateOnly.difference(sixMonthsAgoDate).inDays.abs() <= 1);
    }

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Trade Transactions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Quick filter options
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Filters:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      _buildQuickFilterChip(
                        label: '1 Month',
                        isSelected: isOneMonthSelected,
                        onTap: () {
                          final now = DateTime.now();
                          tempFromDate = now.subtract(const Duration(days: 30));
                          tempToDate = now;

                          // Apply immediately and close dialog
                          setState(() {
                            _tradeFromDate = tempFromDate;
                            _tradeToDate = tempToDate;
                          });
                          _loadTradeStatement();
                          Navigator.of(context).pop();
                        },
                      ),
                      _buildQuickFilterChip(
                        label: '3 Months',
                        isSelected: isThreeMonthsSelected,
                        onTap: () {
                          final now = DateTime.now();
                          tempFromDate = now.subtract(const Duration(days: 90));
                          tempToDate = now;

                          // Apply immediately and close dialog
                          setState(() {
                            _tradeFromDate = tempFromDate;
                            _tradeToDate = tempToDate;
                          });
                          _loadTradeStatement();
                          Navigator.of(context).pop();
                        },
                      ),
                      _buildQuickFilterChip(
                        label: '6 Months',
                        isSelected: isSixMonthsSelected,
                        onTap: () {
                          final now = DateTime.now();
                          tempFromDate = now.subtract(
                            const Duration(days: 180),
                          );
                          tempToDate = now;

                          // Apply immediately and close dialog
                          setState(() {
                            _tradeFromDate = tempFromDate;
                            _tradeToDate = tempToDate;
                          });
                          _loadTradeStatement();
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Custom date range
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Text(
                'Custom Date Range:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            // From date
            ListTile(
              title: const Text('From Date'),
              subtitle: Text(
                tempFromDate != null
                    ? _formatDate(tempFromDate?.toIso8601String())
                    : 'Select date',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: tempFromDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: tempToDate ?? DateTime.now(),
                );
                if (picked != null) {
                  tempFromDate = picked;
                  // Force dialog to rebuild with new date
                  Navigator.of(context).pop();
                  _showTradeFilterDialog(context);
                }
              },
            ),

            // To date
            ListTile(
              title: const Text('To Date'),
              subtitle: Text(
                tempToDate != null
                    ? _formatDate(tempToDate?.toIso8601String())
                    : 'Select date',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: tempToDate ?? DateTime.now(),
                  firstDate: tempFromDate ?? DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  tempToDate = picked;
                  // Force dialog to rebuild with new date
                  Navigator.of(context).pop();
                  _showTradeFilterDialog(context);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Reset to default (last 30 days)
              final now = DateTime.now();
              final defaultFromDate = now.subtract(const Duration(days: 30));

              setState(() {
                _tradeFromDate = defaultFromDate;
                _tradeToDate = now;
              });
              _loadTradeStatement();
              Navigator.of(context).pop();
            },
            child: const Text('Reset'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _tradeFromDate = tempFromDate;
                _tradeToDate = tempToDate;
              });
              _loadTradeStatement();
              Navigator.of(context).pop();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  // Show filter dialog for warehouse statements
  Future<void> _showWarehouseFilterDialog(BuildContext context) async {
    // Store temporary dates for the dialog
    DateTime? tempFromDate = _warehouseFromDate;
    DateTime? tempToDate = _warehouseToDate;

    // Calculate date ranges for comparison
    final now = DateTime.now();
    final oneMonthAgo = now.subtract(const Duration(days: 30));
    final threeMonthsAgo = now.subtract(const Duration(days: 90));
    final sixMonthsAgo = now.subtract(const Duration(days: 180));

    // Determine which filter is selected (if any)
    bool isOneMonthSelected = false;
    bool isThreeMonthsSelected = false;
    bool isSixMonthsSelected = false;

    if (tempFromDate != null && tempToDate != null) {
      // Check if dates match our predefined filters (allowing for small time differences)
      final fromDateOnly = DateTime(
        tempFromDate.year,
        tempFromDate.month,
        tempFromDate.day,
      );
      final oneMonthAgoDate = DateTime(
        oneMonthAgo.year,
        oneMonthAgo.month,
        oneMonthAgo.day,
      );
      final threeMonthsAgoDate = DateTime(
        threeMonthsAgo.year,
        threeMonthsAgo.month,
        threeMonthsAgo.day,
      );
      final sixMonthsAgoDate = DateTime(
        sixMonthsAgo.year,
        sixMonthsAgo.month,
        sixMonthsAgo.day,
      );

      isOneMonthSelected =
          fromDateOnly.isAtSameMomentAs(oneMonthAgoDate) ||
          (fromDateOnly.difference(oneMonthAgoDate).inDays.abs() <= 1);

      isThreeMonthsSelected =
          fromDateOnly.isAtSameMomentAs(threeMonthsAgoDate) ||
          (fromDateOnly.difference(threeMonthsAgoDate).inDays.abs() <= 1);

      isSixMonthsSelected =
          fromDateOnly.isAtSameMomentAs(sixMonthsAgoDate) ||
          (fromDateOnly.difference(sixMonthsAgoDate).inDays.abs() <= 1);
    }

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Warehouse Transactions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Quick filter options
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Quick Filters:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      _buildQuickFilterChip(
                        label: '1 Month',
                        isSelected: isOneMonthSelected,
                        onTap: () {
                          final now = DateTime.now();
                          tempFromDate = now.subtract(const Duration(days: 30));
                          tempToDate = now;

                          // Apply immediately and close dialog
                          setState(() {
                            _warehouseFromDate = tempFromDate;
                            _warehouseToDate = tempToDate;
                          });
                          _loadWarehouseStatement();
                          Navigator.of(context).pop();
                        },
                      ),
                      _buildQuickFilterChip(
                        label: '3 Months',
                        isSelected: isThreeMonthsSelected,
                        onTap: () {
                          final now = DateTime.now();
                          tempFromDate = now.subtract(const Duration(days: 90));
                          tempToDate = now;

                          // Apply immediately and close dialog
                          setState(() {
                            _warehouseFromDate = tempFromDate;
                            _warehouseToDate = tempToDate;
                          });
                          _loadWarehouseStatement();
                          Navigator.of(context).pop();
                        },
                      ),
                      _buildQuickFilterChip(
                        label: '6 Months',
                        isSelected: isSixMonthsSelected,
                        onTap: () {
                          final now = DateTime.now();
                          tempFromDate = now.subtract(
                            const Duration(days: 180),
                          );
                          tempToDate = now;

                          // Apply immediately and close dialog
                          setState(() {
                            _warehouseFromDate = tempFromDate;
                            _warehouseToDate = tempToDate;
                          });
                          _loadWarehouseStatement();
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Custom date range
            const Padding(
              padding: EdgeInsets.only(bottom: 8.0),
              child: Text(
                'Custom Date Range:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),

            // From date
            ListTile(
              title: const Text('From Date'),
              subtitle: Text(
                tempFromDate != null
                    ? _formatDate(tempFromDate?.toIso8601String())
                    : 'Select date',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: tempFromDate ?? DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: tempToDate ?? DateTime.now(),
                );
                if (picked != null) {
                  tempFromDate = picked;
                  // Force dialog to rebuild with new date
                  Navigator.of(context).pop();
                  _showWarehouseFilterDialog(context);
                }
              },
            ),

            // To date
            ListTile(
              title: const Text('To Date'),
              subtitle: Text(
                tempToDate != null
                    ? _formatDate(tempToDate?.toIso8601String())
                    : 'Select date',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: tempToDate ?? DateTime.now(),
                  firstDate: tempFromDate ?? DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  tempToDate = picked;
                  // Force dialog to rebuild with new date
                  Navigator.of(context).pop();
                  _showWarehouseFilterDialog(context);
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Reset to default (last 30 days)
              final now = DateTime.now();
              final defaultFromDate = now.subtract(const Duration(days: 30));

              setState(() {
                _warehouseFromDate = defaultFromDate;
                _warehouseToDate = now;
              });
              _loadWarehouseStatement();
              Navigator.of(context).pop();
            },
            child: const Text('Reset'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _warehouseFromDate = tempFromDate;
                _warehouseToDate = tempToDate;
              });
              _loadWarehouseStatement();
              Navigator.of(context).pop();
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  // Helper method to build quick filter chips
  Widget _buildQuickFilterChip({
    required String label,
    required VoidCallback onTap,
    bool isSelected = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? Theme.of(context).colorScheme.primary
                : Theme.of(
                    context,
                  ).colorScheme.primaryContainer.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.primary.withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? Theme.of(context).colorScheme.onPrimary
                  : Theme.of(context).colorScheme.onPrimaryContainer,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }

  void _handleMainTabChange() {
    // Only react when the tab selection changes (not during tab animation)
    if (!_mainTabController.indexIsChanging) {
      return;
    }

    // Load appropriate statements based on selected tab
    if (_mainTabController.index == 0) {
      // Trade Wallet
      _loadTradeStatement();
    } else if (_mainTabController.index == 1) {
      // Warehouse Wallet
      _loadWarehouseStatement();
    }
  }

  void _handleTradeTabChange() {
    // Only load statement when statement tab is selected and not during animation
    if (!_tradeTabController.indexIsChanging) {
      return;
    }

    // Only load when the statement tab (index 2) is selected
    if (_tradeTabController.index == 2) {
      _loadTradeStatement();
    }
  }

  void _handleWarehouseTabChange() {
    // Only load statement when statement tab is selected and not during animation
    if (!_warehouseTabController.indexIsChanging) {
      return;
    }

    // Only load when the statement tab (index 2) is selected
    if (_warehouseTabController.index == 2) {
      _loadWarehouseStatement();
    }
  }

  @override
  void dispose() {
    _tradeAmountController.dispose();
    _warehouseAmountController.dispose();
    _mainTabController.dispose();
    _tradeTabController.dispose();
    _warehouseTabController.dispose();
    super.dispose();
  }

  void _loadTradeStatement() {
    try {
      final fromDate = _tradeFromDate?.toIso8601String().split('T')[0];
      final toDate = _tradeToDate?.toIso8601String().split('T')[0];
      ref
          .read(walletProvider.notifier)
          .loadWalletStatement(
            "2", // Trade wallet type
            fromDate: fromDate,
            toDate: toDate,
          );
    } catch (e) {
      debugPrint('Error loading trade statement: $e');
    }
  }

  void _loadWarehouseStatement() {
    try {
      final fromDate = _warehouseFromDate?.toIso8601String().split('T')[0];
      final toDate = _warehouseToDate?.toIso8601String().split('T')[0];
      ref
          .read(walletProvider.notifier)
          .loadWalletStatement(
            "1", // Warehouse wallet type
            fromDate: fromDate,
            toDate: toDate,
          );
    } catch (e) {
      debugPrint('Error loading warehouse statement: $e');
    }
  }

  // Helper methods for date formatting and selection
  String _formatDate(String? date) {
    if (date == null) return 'Select Date';

    var localDate = DateTime.parse(date);
    return '${localDate.day.toString().padLeft(2, '0')} ${_getMonthName(localDate.month)} ${localDate.year}';
  }

  String _getMonthName(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  Future<void> _selectTradeFromDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tradeFromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _tradeFromDate) {
      setState(() {
        _tradeFromDate = picked;
      });
      _loadTradeStatement();
    }
  }

  Future<void> _selectTradeToDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _tradeToDate ?? DateTime.now(),
      firstDate: _tradeFromDate ?? DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _tradeToDate) {
      setState(() {
        _tradeToDate = picked;
      });
      _loadTradeStatement();
    }
  }

  Future<void> _selectWarehouseFromDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _warehouseFromDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _warehouseFromDate) {
      setState(() {
        _warehouseFromDate = picked;
      });
      _loadWarehouseStatement();
    }
  }

  Future<void> _selectWarehouseToDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _warehouseToDate ?? DateTime.now(),
      firstDate: _warehouseFromDate ?? DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _warehouseToDate) {
      setState(() {
        _warehouseToDate = picked;
      });
      _loadWarehouseStatement();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    // If not authenticated, show login prompt
    if (!authState.isAuthenticated) {
      return _buildLoginPrompt(context);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
        actions: const [ThemeToggleButton()],
        bottom: TabBar(
          controller: _mainTabController,
          tabs: const [
            Tab(icon: Icon(Icons.trending_up), text: 'Trade Wallet'),
            Tab(icon: Icon(Icons.warehouse), text: 'Warehouse Wallet'),
          ],
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Theme.of(context).primaryColor,
        ),
      ),
      body: TabBarView(
        controller: _mainTabController,
        children: [
          _buildTradeWallet(context, ref),
          _buildWarehouseWallet(context, ref),
        ],
      ),
    );
  }

  Widget _buildTradeWallet(BuildContext context, WidgetRef ref) {
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Balance Overview Card
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).primaryColor,
                        Theme.of(context).primaryColor.withValues(alpha: 0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CHIRAAG LOGISTICS PRIVATE LIMITED',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.start,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Trade Balance',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '₹${ref.watch(authProvider).user?.userDetails?.tradePower ?? 0.0}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Padding(
                              padding: EdgeInsetsGeometry.symmetric(),
                              child: _buildBalanceItem(
                                'Available',
                                '₹${ref.watch(authProvider).user?.userDetails?.tradePower ?? 0.0}',
                              ),
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildBalanceItem(
                                  'On Hold',
                                  '₹${ref.watch(authProvider).user?.userDetails?.tradeHoldPower ?? 0.0}',
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    _showHoldSummaryDialog(context, ref, true);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Theme.of(
                                      context,
                                    ).primaryColor,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    textStyle: const TextStyle(fontSize: 12),
                                  ),
                                  child: const Text('Hold Summary'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SliverPersistentHeader(
            delegate: _SliverTabBarDelegate(
              TabBar(
                controller: _tradeTabController,
                labelColor: Theme.of(context).primaryColor,
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: Theme.of(context).primaryColor,
                tabs: const [
                  Tab(icon: Icon(Icons.money_off, size: 20), text: 'Withdraw'),
                  Tab(icon: Icon(Icons.add_card, size: 20), text: 'Add Money'),
                  Tab(
                    icon: Icon(Icons.receipt_long, size: 20),
                    text: 'Statement',
                  ),
                ],
              ),
            ),
            pinned: true,
          ),
        ];
      },
      body: TabBarView(
        controller: _tradeTabController,
        children: [
          _buildTradeWithdrawScreen(context, ref),
          _buildTradeAddMoneyScreen(context, ref),
          _buildTradeStatementScreen(context, ref),
        ],
      ),
    );
  }

  Widget _buildWarehouseWallet(BuildContext context, WidgetRef ref) {
    return NestedScrollView(
      headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
        return [
          SliverToBoxAdapter(
            child: Column(
              children: [
                // Balance Overview Card
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.brown.shade600, Colors.brown.shade400],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Singodwala Warehousing and Logistics Pvt Ltd',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.start,
                      ),
                      SizedBox(height: 8),
                      const Text(
                        'Warehouse Value',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '₹${ref.watch(authProvider).user?.userDetails?.power ?? 0.0}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildBalanceItem(
                              'Available',
                              '₹${ref.watch(authProvider).user?.userDetails?.power ?? 0.0}',
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildBalanceItem(
                                  'On Hold',
                                  '₹${ref.watch(authProvider).user?.userDetails?.holdPower ?? 0.0}',
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    _showHoldSummaryDialog(context, ref, false);
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: Colors.brown.shade600,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    textStyle: const TextStyle(fontSize: 12),
                                  ),
                                  child: const Text('Hold Summary'),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SliverPersistentHeader(
            delegate: _SliverTabBarDelegate(
              TabBar(
                controller: _warehouseTabController,
                labelColor: Colors.brown.shade600,
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: Colors.brown.shade600,
                tabs: const [
                  Tab(icon: Icon(Icons.money_off, size: 20), text: 'Withdraw'),
                  Tab(icon: Icon(Icons.add_card, size: 20), text: 'Add Money'),
                  Tab(
                    icon: Icon(Icons.receipt_long, size: 20),
                    text: 'Statement',
                  ),
                ],
              ),
            ),
            pinned: true,
          ),
        ];
      },
      body: TabBarView(
        controller: _warehouseTabController,
        children: [
          _buildWarehouseWithdrawScreen(context, ref),
          _buildWarehouseAddMoneyScreen(context, ref),
          _buildWarehouseStatementScreen(context, ref),
        ],
      ),
    );
  }

  Widget _buildBalanceItem(String title, String amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        Text(
          amount,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // Trade Wallet Screen Methods
  Widget _buildTradeWithdrawScreen(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 32),

          // Enter Withdraw Amount
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: 'Enter Withdraw Amount',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                    ),
                    children: const [
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _tradeAmountController,
                  decoration: InputDecoration(
                    hintText: '0.00',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: context.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: context.borderColor),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: Color(0xFF2E7D32)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Withdraw Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final amount = _tradeAmountController.text.trim();
                  if (amount.isNotEmpty) {
                    ref
                        .watch(walletProvider.notifier)
                        .withdrawMoney('2', amount) // Trade = "2"
                        .then((value) {
                          if (value['status'].toString() == "1") {
                            _tradeAmountController.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  value['message']?.toString() ??
                                      'Withdrawal request submitted successfully for Trade wallet',
                                ),
                                backgroundColor: const Color(0xFF2E7D32),
                              ),
                            );
                          } else if (value['status'].toString() == "3") {
                            // Session expired or authentication issue - logout user
                            ref.read(authProvider.notifier).logout();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  value['message']?.toString() ??
                                      'Session expired. Please login again.',
                                ),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  value['message']?.toString() ??
                                      'Failed to submit withdrawal request for Trade wallet',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        })
                        .catchError((error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error: ${error.toString()}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter withdrawal amount'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Withdraw',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTradeAddMoneyScreen(BuildContext context, WidgetRef ref) {
    return Container(
      color: context.isDarkMode ? Colors.grey[850] : Colors.grey[100],
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 32),

            // Account Details Card
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Account Details',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildAccountDetailRow(
                    'Beneficiary Name',
                    ref.watch(authProvider).user?.userDetails?.firmName ?? "",
                  ),
                  const SizedBox(height: 16),

                  _buildAccountDetailRow(
                    'Account Number :',
                    'CHLPL6${ref.watch(authProvider).user?.userDetails?.phone}',
                  ),
                  const SizedBox(height: 16),

                  _buildAccountDetailRow('Bank Name :', 'HDFC Bank'),
                  const SizedBox(height: 16),

                  _buildAccountDetailRow('IFSC Code :', 'HDFC0000054'),
                  const SizedBox(height: 16),

                  _buildAccountDetailRow(
                    'UPI',
                    'CHLPL6${ref.watch(authProvider).user?.userDetails?.phone}@hdfcbank',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTradeStatementScreen(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletProvider);
    final isLoading = ref.watch(isWalletStatementLoadingProvider);
    final statementSummary = ref.watch(walletProvider).getWalletStatement;

    return RefreshIndicator(
      onRefresh: () async {
        _loadTradeStatement();
        // Wait a bit for the loading to complete
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Range Selector
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectTradeFromDate(context),
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      'From: ${_formatDate(_tradeFromDate.toString())}',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectTradeToDate(context),
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text('To: ${_formatDate(_tradeToDate.toString())}'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Statement Summary
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.white, Colors.grey.shade50],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: isLoading
                  ? Container(
                      height: 120,
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  : Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).primaryColor.withOpacity(0.1),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.analytics,
                                size: 18,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Statement Summary',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Theme.of(context).primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatementSummary(
                                'Opening',
                                '₹${statementSummary?.openingBalance ?? 0}',
                                Colors.blue,
                              ),

                              _buildStatementSummary(
                                'Closing',
                                '₹${statementSummary?.closingBalance ?? 0}',
                                Colors.purple,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 20),

            // Transactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Trade Transactions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                // Filter button
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => _showTradeFilterDialog(context),
                  tooltip: 'Filter transactions',
                ),
              ],
            ),

            // Date range indicator
            if (_tradeFromDate != null && _tradeToDate != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    const Icon(Icons.date_range, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'From: ${_formatDate(_tradeFromDate?.toIso8601String())} To: ${_formatDate(_tradeToDate?.toIso8601String())}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),

            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (walletState.walletStatementError != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  children: [
                    Icon(Icons.error, color: Colors.red.shade600),
                    const SizedBox(height: 8),
                    Text(
                      'Failed to load statement: ${walletState.walletStatementError}',
                      style: TextStyle(color: Colors.red.shade700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loadTradeStatement,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (walletState.getWalletStatementTransactions().isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'No transactions found for the selected period',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...walletState.getWalletStatementTransactions().map((
                transaction,
              ) {
                return _buildEnhancedStatementTransaction(
                  transaction: transaction,
                  walletType: '2',
                );
              }).toList(),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final walletState = ref.read(walletProvider);
                  final transactions = walletState
                      .getWalletStatementTransactions();
                  final summary = walletState.walletStatementSummary;

                  if (transactions.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No transactions available to download'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // Show loading indicator
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (BuildContext context) {
                      return const AlertDialog(
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Generating PDF...'),
                          ],
                        ),
                      );
                    },
                  );

                  // Use the fromDate and toDate for PDF generation
                  final fromDateStr = _tradeFromDate != null
                      ? _tradeFromDate!.toIso8601String().split('T')[0]
                      : '';
                  final toDateStr = _tradeToDate != null
                      ? _tradeToDate!.toIso8601String().split('T')[0]
                      : '';

                  try {
                    // Generate PDF
                    await PdfService.generateWalletStatementPdf(
                      walletType: "2", // Trade wallet
                      fromDate: fromDateStr,
                      toDate: toDateStr,
                      transactions: transactions,
                      summary: summary,
                      context: context,
                    );
                  } finally {
                    // Close loading dialog
                    Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.download),
                label: const Text('Download Statement'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Warehouse Wallet Screen Methods
  Widget _buildWarehouseWithdrawScreen(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const SizedBox(height: 32),

          // Enter Withdraw Amount
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    text: 'Enter Withdraw Amount',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: context.textPrimary,
                    ),
                    children: const [
                      TextSpan(
                        text: '*',
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _warehouseAmountController,
                  decoration: InputDecoration(
                    hintText: '0.00',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: context.borderColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.brown.shade600),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Withdraw Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  final amount = _warehouseAmountController.text.trim();
                  if (amount.isNotEmpty) {
                    ref
                        .watch(walletProvider.notifier)
                        .withdrawMoney('1', amount) // Warehouse = "1"
                        .then((value) {
                          if (value['status'].toString() == "1") {
                            _warehouseAmountController.clear();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  value['message']?.toString() ??
                                      'Withdrawal request submitted successfully for Warehouse wallet',
                                ),
                                backgroundColor: Colors.brown.shade600,
                              ),
                            );
                          } else if (value['status'].toString() == "3") {
                            // Session expired or authentication issue - logout user
                            ref.read(authProvider.notifier).logout();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  value['message']?.toString() ??
                                      'Session expired. Please login again.',
                                ),
                                backgroundColor: Colors.orange,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  value['message']?.toString() ??
                                      'Failed to submit withdrawal request for Warehouse wallet',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        })
                        .catchError((error) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Error: ${error.toString()}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Please enter withdrawal amount'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown.shade600,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Withdraw',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildWarehouseAddMoneyScreen(BuildContext context, WidgetRef ref) {
    return Container(
      color: Colors.grey[100],
      child: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 32),

            // Account Details Card
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 20,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 32),

                  // Account Details Card
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Account Details',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 24),

                      _buildAccountDetailRow(
                        'Beneficiary Name',
                        ref.watch(authProvider).user?.userDetails?.firmName ??
                            "",
                      ),
                      const SizedBox(height: 16),

                      _buildAccountDetailRow(
                        'Account Number :',
                        'SWLPLT${ref.watch(authProvider).user?.userDetails?.phone}',
                      ),
                      const SizedBox(height: 16),

                      _buildAccountDetailRow('Bank Name :', 'HDFC Bank'),
                      const SizedBox(height: 16),

                      _buildAccountDetailRow('IFSC Code :', 'HDFC0000054'),
                      const SizedBox(height: 16),

                      _buildAccountDetailRow(
                        'UPI',
                        'SWLPLT${ref.watch(authProvider).user?.userDetails?.phone}@hdfcbank',
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildWarehouseStatementScreen(BuildContext context, WidgetRef ref) {
    final walletState = ref.watch(walletProvider);
    final isLoading = ref.watch(isWalletStatementLoadingProvider);
    final statementSummary = ref.watch(walletStatementProvider);

    return RefreshIndicator(
      onRefresh: () async {
        _loadWarehouseStatement();
        // Wait a bit for the loading to complete
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Date Range Selector
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectWarehouseFromDate(context),
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      'From: ${_formatDate(_warehouseFromDate.toString())}',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _selectWarehouseToDate(context),
                    icon: const Icon(Icons.calendar_today, size: 16),
                    label: Text(
                      'To: ${_formatDate(_warehouseToDate.toString())}',
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Statement Summary
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.white, Colors.grey.shade50],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: isLoading
                  ? Container(
                      height: 120,
                      child: const Center(child: CircularProgressIndicator()),
                    )
                  : Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.brown.shade600.withOpacity(0.1),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.analytics,
                                size: 18,
                                color: Colors.brown.shade600,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Statement Summary',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.brown.shade600,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatementSummary(
                                'Opening',
                                '₹${statementSummary?.openingBalance ?? 0}',
                                Colors.blue,
                              ),
                              // _buildStatementSummary(
                              //   'Credit',
                              //   '₹${statementSummary?.openingBalance ?? 0}',
                              //   Colors.green,
                              // ),
                              // _buildStatementSummary(
                              //   'Debit',
                              //   '₹${statementSummary?.closingBalance ?? 0}',
                              //   Colors.red,
                              // ),
                              _buildStatementSummary(
                                'Closing',
                                '₹${statementSummary?.closingBalance ?? 0}',
                                Colors.purple,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),

            const SizedBox(height: 20),

            // Transactions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Warehouse Transactions',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                // Filter button
                IconButton(
                  icon: const Icon(Icons.filter_list),
                  onPressed: () => _showWarehouseFilterDialog(context),
                  tooltip: 'Filter transactions',
                ),
              ],
            ),

            // Date range indicator
            if (_warehouseFromDate != null && _warehouseToDate != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Row(
                  children: [
                    const Icon(Icons.date_range, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      'From: ${_formatDate(_warehouseFromDate?.toIso8601String())} To: ${_formatDate(_warehouseToDate?.toIso8601String())}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),

            if (isLoading)
              const Center(child: CircularProgressIndicator())
            else if (walletState.walletStatementError != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Column(
                  children: [
                    Icon(Icons.error, color: Colors.red.shade600),
                    const SizedBox(height: 8),
                    Text(
                      'Failed to load statement: ${walletState.walletStatementError}',
                      style: TextStyle(color: Colors.red.shade700),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _loadWarehouseStatement,
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              )
            else if (walletState.getWalletStatementTransactions().isEmpty)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'No transactions found for the selected period',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              )
            else
              ...walletState.getWalletStatementTransactions().map((
                transaction,
              ) {
                return _buildEnhancedStatementTransaction(
                  transaction: transaction,
                  walletType: "1", // Warehouse wallet
                );
              }).toList(),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () async {
                  final walletState = ref.read(walletProvider);
                  final transactions = walletState
                      .getWalletStatementTransactions();
                  final summary = walletState.walletStatementSummary;

                  if (transactions.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('No transactions available to download'),
                        backgroundColor: Colors.red,
                      ),
                    );
                    return;
                  }

                  // Show loading indicator
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (BuildContext context) {
                      return const AlertDialog(
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Generating PDF...'),
                          ],
                        ),
                      );
                    },
                  );

                  // Use the fromDate and toDate for PDF generation
                  final fromDateStr = _warehouseFromDate != null
                      ? _warehouseFromDate!.toIso8601String().split('T')[0]
                      : '';
                  final toDateStr = _warehouseToDate != null
                      ? _warehouseToDate!.toIso8601String().split('T')[0]
                      : '';

                  try {
                    // Generate PDF
                    await PdfService.generateWalletStatementPdf(
                      walletType: "1", // Warehouse wallet
                      fromDate: fromDateStr,
                      toDate: toDateStr,
                      transactions: transactions,
                      summary: summary,
                      context: context,
                    );
                  } finally {
                    // Close loading dialog
                    Navigator.of(context).pop();
                  }
                },
                icon: const Icon(Icons.download),
                label: const Text('Download Statement'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Dialog Methods
  void _showHoldSummaryDialog(
    BuildContext context,
    WidgetRef ref,
    bool isTradeWallet,
  ) {
    // Load the hold statement list when dialog opens
    // Updated wallet type mapping: Trade = "2", Warehouse = "1"
    final walletType = isTradeWallet ? "2" : "1";
    ref.read(walletProvider.notifier).getHoldStatementList(walletType);

    final walletName = isTradeWallet ? 'Trade' : 'Warehouse';
    final color = isTradeWallet
        ? Theme.of(context).primaryColor
        : Colors.brown.shade600;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Title bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(8),
                      topRight: Radius.circular(8),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$walletName Hold Summary',
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(Icons.close, color: color),
                      ),
                    ],
                  ),
                ),
                // Content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Consumer(
                      builder: (context, ref, child) {
                        final walletState = ref.watch(walletProvider);

                        if (walletState.isLoadingSbtHoldSummary) {
                          return const SizedBox(
                            width: 200,
                            height: 100,
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        if (walletState.sbtHoldSummaryError != null) {
                          return SizedBox(
                            width: 300,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  color: Colors.red,
                                  size: 48,
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Failed to load hold summary',
                                  style: TextStyle(color: Colors.red),
                                ),
                                SizedBox(height: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    // Updated wallet type mapping: Trade = "2", Warehouse = "1"
                                    final walletType = isTradeWallet
                                        ? "2"
                                        : "1";
                                    ref
                                        .read(walletProvider.notifier)
                                        .getHoldStatementList(walletType);
                                  },
                                  child: Text('Retry'),
                                ),
                              ],
                            ),
                          );
                        }

                        final data =
                            walletState.holdStatementListModel?.data ?? [];

                        if (data.isEmpty) {
                          return const SizedBox(
                            width: 300,
                            height: 100,
                            child: Center(
                              child: Text(
                                'No hold data available',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          );
                        }

                        return SingleChildScrollView(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minWidth:
                                    MediaQuery.of(context).size.width * 0.7,
                              ),
                              child: DataTable(
                                headingRowColor: MaterialStatePropertyAll(
                                  color,
                                ),
                                headingTextStyle: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                                dataRowHeight: 56,
                                columnSpacing: 16,
                                border: TableBorder(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(10),
                                  ),
                                  left: BorderSide(color: color),
                                  right: BorderSide(color: color),
                                  top: BorderSide(color: color),
                                  bottom: BorderSide(color: color),
                                ),
                                columns: [
                                  DataColumn(
                                    label: Text(
                                      'Reason',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Amount',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  DataColumn(
                                    label: Text(
                                      'Action',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                                rows: data
                                    .map(
                                      ((element) => DataRow(
                                        cells: <DataCell>[
                                          DataCell(
                                            Text(
                                              element.type
                                                          .toString()
                                                          .toLowerCase() ==
                                                      "entryload"
                                                  ? "Entry Load"
                                                  : element.type
                                                            .toString()
                                                            .toLowerCase() ==
                                                        "exitload"
                                                  ? "Exit Load"
                                                  : element.type
                                                            .toString()
                                                            .toLowerCase() ==
                                                        "sbt"
                                                  ? "SBT"
                                                  : element.type
                                                            .toString()
                                                            .toLowerCase() ==
                                                        "manditax"
                                                  ? "Mandi Tax"
                                                  : element.type
                                                            .toString()
                                                            .toLowerCase() ==
                                                        "wsa"
                                                  ? "WSA"
                                                  : "${element.type}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          //Extracting from Map element the value
                                          DataCell(
                                            Text(
                                              "\u{20B9} ${element.amount}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                          DataCell(
                                            InkWell(
                                              child: const Text(
                                                "summary",
                                                style: TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  decoration:
                                                      TextDecoration.underline,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              onTap: () {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        SbtSummaryScreen(
                                                          type: element.type
                                                              .toString(),
                                                          isTradeWallet:
                                                              isTradeWallet,
                                                        ),
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      )),
                                    )
                                    .toList(),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Helper Methods
  Widget _buildAccountDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Colors.black87,
              ),
              children: [],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatementSummary(String title, String amount, Color color) {
    IconData icon;
    switch (title.toLowerCase()) {
      case 'opening':
        icon = Icons.account_balance;
        break;
      case 'credit':
        icon = Icons.arrow_downward;
        break;
      case 'debit':
        icon = Icons.arrow_upward;
        break;
      case 'closing':
        icon = Icons.account_balance_wallet;
        break;
      default:
        icon = Icons.monetization_on;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: color),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            amount,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEnhancedStatementTransaction({
    required WalletStatementDatum transaction,
    required String walletType,
  }) {
    // Determine transaction type and amount
    final transactionTypeStr = transaction.type?.toString().toLowerCase() ?? '';
    final amount = double.tryParse(transaction.amount.toString()) ?? 0;
    final isCredit = transactionTypeStr == 'credit' || amount > 0;

    // Get transaction details
    final description = transaction.narration?.toString() ?? 'Transaction';
    final transactionId = transaction.referenceNo?.toString() ?? '';
    final referenceType = transaction.referenceNo?.toString() ?? '';

    // Format amount with proper sign
    final absAmount = amount.abs();
    final formattedAmount = isCredit
        ? '+₹${absAmount.toStringAsFixed(2)}'
        : '-₹${absAmount.toStringAsFixed(2)}';

    // Enhanced narration based on transaction type and reference
    String enhancedNarration = _getEnhancedNarration(
      description: description,
      referenceType: referenceType,
      walletType: walletType,
      isCredit: isCredit,
      amount: absAmount,
    );

    // Get appropriate icon and colors
    final transactionData = _getTransactionDisplayData(
      isCredit: isCredit,
      referenceType: referenceType,
      description: description,
    );

    return InkWell(
      onTap: () {
        ref
            .watch(walletProvider.notifier)
            .getWalletSummary(
              '2',
              "${_tradeFromDate?.day}-${_tradeFromDate?.month}-${_tradeFromDate?.year}",
              "${_tradeToDate?.day}-${_tradeToDate?.month}-${_tradeToDate?.year}",
            );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCredit ? Colors.green.shade200 : Colors.red.shade200,
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // Header with transaction type indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isCredit ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: isCredit
                          ? Colors.green.shade100
                          : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      transactionData['icon'],
                      size: 16,
                      color: isCredit
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isCredit ? 'CREDIT' : 'DEBIT',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isCredit
                                ? Colors.green.shade700
                                : Colors.red.shade700,
                            letterSpacing: 0.5,
                          ),
                        ),
                        Text(
                          transactionData['label'],
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    formattedAmount,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isCredit
                          ? Colors.green.shade700
                          : Colors.red.shade700,
                    ),
                  ),
                ],
              ),
            ),

            // Main content
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Enhanced description/narration
                  Text(
                    enhancedNarration,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Transaction details row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Date
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            _formatDate(
                              "${transaction.date ?? DateTime.now()}",
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      // Balance after transaction
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Balance',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            '₹${(transaction.balance ?? 0).toString()}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Colors.purple,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  // Transaction ID if available
                  if (transactionId.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '$transactionId',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getTransactionDisplayData({
    required bool isCredit,
    required String referenceType,
    required String description,
  }) {
    if (isCredit) {
      if (referenceType.toLowerCase().contains('deposit') ||
          description.toLowerCase().contains('added') ||
          description.toLowerCase().contains('deposit')) {
        return {'icon': Icons.add_circle, 'label': 'Money Added'};
      } else if (referenceType.toLowerCase().contains('sale') ||
          description.toLowerCase().contains('sale')) {
        return {'icon': Icons.trending_up, 'label': 'Sale Revenue'};
      } else if (description.toLowerCase().contains('refund')) {
        return {'icon': Icons.replay, 'label': 'Refund'};
      } else {
        return {'icon': Icons.account_balance_wallet, 'label': 'Credit Entry'};
      }
    } else {
      if (referenceType.toLowerCase().contains('withdraw') ||
          description.toLowerCase().contains('withdraw')) {
        return {'icon': Icons.remove_circle, 'label': 'Money Withdrawn'};
      } else if (referenceType.toLowerCase().contains('purchase') ||
          description.toLowerCase().contains('purchase')) {
        return {'icon': Icons.shopping_cart, 'label': 'Purchase Payment'};
      } else if (description.toLowerCase().contains('fee') ||
          description.toLowerCase().contains('charge')) {
        return {'icon': Icons.receipt_long, 'label': 'Service Fee'};
      } else {
        return {'icon': Icons.remove, 'label': 'Debit Entry'};
      }
    }
  }

  String _getEnhancedNarration({
    required String description,
    required String referenceType,
    required String walletType,
    required bool isCredit,
    required double amount,
  }) {
    final formattedAmount = '₹${amount.toStringAsFixed(2)}';

    // Enhanced narration based on transaction patterns
    if (isCredit) {
      if (description.toLowerCase().contains('added') ||
          description.toLowerCase().contains('deposit')) {
        return 'Money added to your $walletType wallet - $formattedAmount credited successfully';
      } else if (description.toLowerCase().contains('sale')) {
        return 'Sale proceeds received - $formattedAmount credited from commodity sale';
      } else if (description.toLowerCase().contains('refund')) {
        return 'Refund processed - $formattedAmount refunded to your account';
      } else {
        return 'Credit transaction - $formattedAmount added to your $walletType wallet';
      }
    } else {
      if (description.toLowerCase().contains('withdraw')) {
        return 'Money withdrawn from your $walletType wallet - $formattedAmount debited';
      } else if (description.toLowerCase().contains('purchase')) {
        return 'Purchase payment - $formattedAmount debited for commodity purchase';
      } else if (description.toLowerCase().contains('fee') ||
          description.toLowerCase().contains('charge')) {
        return 'Service charges - $formattedAmount debited as processing fee';
      } else {
        return 'Debit transaction - $formattedAmount deducted from your $walletType wallet';
      }
    }
  }

  Widget _buildLoginPrompt(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
        actions: const [ThemeToggleButton()],
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Wallet icon
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(60),
                ),
                child: Icon(
                  Icons.account_balance_wallet,
                  size: 60,
                  color: Theme.of(context).primaryColor,
                ),
              ),

              const SizedBox(height: 32),

              // Title
              Text(
                'Access Your Wallet',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              // Description
              Text(
                'Please log in to view your wallet balance,\ntransactions, and manage your funds.',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: context.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 40),

              // Login button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    // Import the auth bottom sheets
                    showLoginBottomSheet(context);
                  },
                  icon: const Icon(Icons.login),
                  label: const Text('Login to Continue'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Features preview
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: context.borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Wallet Features:',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: context.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureItem('💰', 'Check your wallet balance'),
                    _buildFeatureItem('📊', 'View transaction history'),
                    _buildFeatureItem('💳', 'Withdraw and deposit funds'),
                    _buildFeatureItem('📈', 'Track trade activities'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(color: context.textSecondary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// Helper method to create themed TextSpans
TextSpan themedTextSpan(
  BuildContext context,
  String text, {
  bool required = false,
}) {
  return TextSpan(
    text: text,
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: context.textPrimary,
    ),
    children: required
        ? [
            const TextSpan(
              text: '*',
              style: TextStyle(color: Colors.red),
            ),
          ]
        : null,
  );
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverTabBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;
  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: context.isDarkMode ? Colors.grey[850] : Colors.grey[100],
        border: Border(
          bottom: BorderSide(
            color: context.isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
          ),
        ),
      ),
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
