import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:input_quantity/input_quantity.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_colors.dart';
import '../core/services/location_service.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import '../features/auth/presentation/widgets/auth_bottom_sheets.dart';
import '../features/sbt/domain/entities/sbt_commodity_model.dart';
import '../features/sbt/domain/entities/buyer_seller_list_model.dart';
import '../features/sbt/presentation/provider/sbt_provider.dart';

class SbtCommodityDetailScreen extends ConsumerStatefulWidget {
  final SbtDatum commodity;

  const SbtCommodityDetailScreen({super.key, required this.commodity});

  @override
  ConsumerState<SbtCommodityDetailScreen> createState() =>
      _SbtCommodityDetailScreenState();
}

class _SbtCommodityDetailScreenState
    extends ConsumerState<SbtCommodityDetailScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  int _selectedQuantity = 1;
  double _selectedAmount = 0.0;
  final TextEditingController _amountController = TextEditingController();
  final LocationService _locationService = LocationService();

  /// Shows error dialog with dismiss and contact IVR options
  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.red.shade600, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade700,
                  ),
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(message, style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.phone, color: Colors.blue.shade600, size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Need help? Contact our support team',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Dismiss',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                _contactIVR();
              },
              icon: const Icon(Icons.phone, size: 18),
              label: const Text('Contact IVR'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade600,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        );
      },
    );
  }

  /// Handles contact IVR action
  void _contactIVR() {
    // You can implement actual IVR contact logic here
    // For now, showing a simple info dialog
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Contact Support'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Call our support helpline:'),
              SizedBox(height: 8),
              Text(
                '📞 1800-123-4567',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 12),
              Text('Available 24/7 for trading support'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                // Here you could implement actual phone dialing
                // using url_launcher package: launch('tel:18001234567')
              },
              child: const Text('Call Now'),
            ),
          ],
        );
      },
    );
  }

  /// Shows charges popup for delivery center
  void _showChargesPopup(dynamic warehouseData) {
    if (warehouseData == null) return;

    // Get the sbt type from commodity
    final sbtType = widget.commodity.sbtType.toString();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Colors.green,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12),
                  ),
                ),
                child: Text(
                  'Charges - ${warehouseData.warehouseName}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),

              // Charges Table
              Container(
                color: Colors.white,
                child: sbtType == "1"
                    ? _buildWarehouseChargesTable(warehouseData)
                    : _buildNonWarehouseChargesTable(warehouseData),
              ),
            ],
          ),
          actions: [
            // Locate Button - Same design as card
            InkWell(
              onTap: () {
                Navigator.pop(context); // Close dialog first
                _openLocationOnMap(warehouseData); // Then open map
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: Colors.green.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Locate',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Close Button
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close', style: TextStyle(color: Colors.grey)),
            ),
          ],
        );
      },
    );
  }

  Widget _buildWarehouseChargesTable(dynamic item) {
    return Table(
      border: TableBorder.all(color: Colors.green),
      children: [
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                'Labour Rate - ${item?.labourRate ?? 0}₹ / per Qtl.',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text.rich(
                TextSpan(
                  text: 'Entry Load - ${item?.entryLoad ?? 0}% ',
                  children: const [
                    TextSpan(
                      text: '\nSeller',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text.rich(
                TextSpan(
                  text: 'Exit Load - rent lock-in applicable',
                  children: const [
                    TextSpan(
                      text: '\nOutwards',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text.rich(
                TextSpan(
                  text: 'Weight Shortage Allowance - ${item?.wsa ?? 0}%',
                  children: const [
                    TextSpan(
                      text: '\nStockist',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text.rich(
                TextSpan(
                  text: 'Rent - ${item?.rent ?? 0}₹ / per Qtl. / per month',
                  children: const [
                    TextSpan(
                      text: '\nStockist',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                'Balance space in mixed Stacks - ${item?.emptySpace ?? 0} (in Qtl.)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNonWarehouseChargesTable(dynamic item) {
    return Table(
      border: TableBorder.all(color: Colors.green),
      children: [
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                'Labour Rate - ${item?.labourRate ?? 0}₹ / per Qtl.',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text.rich(
                TextSpan(
                  text: 'Entry Load - ${item?.entryLoad ?? 0}% ',
                  children: const [
                    TextSpan(
                      text: '\nSeller',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        TableRow(
          children: [
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text(
                'Balance space in mixed Stacks - ${item?.emptySpace ?? 0} (in Qtl.)',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Text.rich(
                TextSpan(
                  text: '',
                  children: const [
                    TextSpan(
                      text: '',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    // Initialize with default length of 3, will be rebuilt based on auth state
    _tabController = TabController(length: 3, vsync: this);

    // Load buyer/seller data when screen opens and initialize location
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Initialize location service for distance calculation
      _locationService.getCurrentLocation().catchError((error) {
        print('Location initialization failed: $error');
        // Continue without location - distances will show as unavailable
        return null;
      });

      ref
          .read(sbtProvider.notifier)
          .loadDeliveryCenters(widget.commodity.productId.toString());
      ref
          .read(sbtProvider.notifier)
          .loadQualityParams(widget.commodity.productId.toString());
      ref
          .read(sbtProvider.notifier)
          .loadBuyerSellerList(
            commodityId: widget.commodity.commodityId.toString(),
            productId: widget.commodity.productId.toString(),
          )
          .catchError((error) {
            // Handle initial loading errors
            if (mounted) {
              // Extract meaningful error message
              String errorMessage = error.toString();
              if (errorMessage.startsWith('Exception: ')) {
                errorMessage = errorMessage.substring(11);
              } else if (errorMessage.startsWith('ApiException: ')) {
                errorMessage = errorMessage.substring(14);
              }

              _showErrorDialog(
                'Loading Failed',
                'Unable to load trading data for ${widget.commodity.commodity}.\n\n$errorMessage',
              );
            }
          });
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final commodity = widget.commodity;
    final sbtType = commodity.sbtType.toString();

    Color typeColor;
    IconData typeIcon;
    String typeLabel;

    switch (sbtType) {
      case "2":
        typeColor = Colors.amber.shade700;
        typeIcon = Icons.factory;
        typeLabel = "Outside Warehouse";
        break;
      case "1":
        typeColor = Colors.green.shade700;
        typeIcon = Icons.warehouse;
        typeLabel = "Warehouse";
        break;
      default:
        typeColor = Colors.red.shade700;
        typeIcon = Icons.store;
        typeLabel = "Store";
    }

    return Scaffold(
      body: NestedScrollView(
        headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
          return <Widget>[
            // App Bar
            SliverAppBar(
              title: Text('Trade'),
              backgroundColor: typeColor,
              foregroundColor: Colors.white,
              elevation: 0,
              floating: false,
              pinned: true,
              expandedHeight: 0,
            ),

            // Header Section
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [typeColor, typeColor.withOpacity(0.8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(typeIcon, color: Colors.white, size: 24),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                commodity.commodity ?? 'N/A',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: Colors.white70,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    commodity.district ?? 'N/A',
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        typeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Price Cards
                    Row(
                      children: [
                        Expanded(
                          child: _buildPriceCard(
                            'Best Buyer',
                            '₹${num.parse('${commodity.bestBuyer ?? 0.0}').toStringAsFixed(2)}',
                            Colors.green.shade600,
                            Icons.trending_up,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildPriceCard(
                            'Best Seller',
                            '₹${num.parse('${commodity.bestSeller ?? 0.0}').toStringAsFixed(2)}',
                            Colors.blue.shade600,
                            Icons.trending_down,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Tab Section
            SliverPersistentHeader(
              pinned: true,
              delegate: _SliverTabBarDelegate(
                TabBar(
                  controller: _tabController,
                  labelColor: typeColor,
                  unselectedLabelColor: context.textSecondary,
                  indicatorColor: typeColor,
                  tabs: const [
                    Tab(text: 'Trading'),
                    Tab(text: 'Details'),
                    Tab(text: 'Delivery'),
                  ],
                ),
                context.cardColor,
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            _buildTradingTab(),
            _buildDetailsTab(),
            _buildCentersTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceCard(
    String title,
    String price,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: Colors.white, size: 16),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            price,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsTab() {
    final commodity = widget.commodity;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quality Parameters Section
          _buildSectionTitle('Quality Parameters'),
          const SizedBox(height: 16),

          // Parameters Table
          Container(
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: context.isDarkMode
                      ? Colors.black.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                // Table Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: context.isDarkMode
                        ? Colors.grey.shade800
                        : Colors.grey.shade50,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(12),
                      topRight: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          'Parameter',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Min Value',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          'Max Value',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: context.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Parameters List
                ...ref
                    .watch(sbtProvider)
                    .qualityParametersList
                    .asMap()
                    .entries
                    .map(
                      (entry) => _buildParameterRow(
                        entry.value.parameters?.parameter ?? 'N/A',
                        entry.value.min?.toString() ?? 'N/A',
                        entry.value.max?.toString() ?? 'N/A',
                        entry.key % 2 == 0,
                      ),
                    )
                    .toList(),
              ],
            ),
          ),

          const SizedBox(height: 24),
          // Commodity Basic Information
          _buildSectionTitle('Commodity Information'),
          const SizedBox(height: 16),

          _buildInfoCard(
            'Upper Circuit',
            '₹${commodity.upperCircuit ?? 'N/A'}',
            Icons.trending_up,
            Colors.green.shade600,
          ),
          _buildInfoCard(
            'Lower Circuit',
            '₹${commodity.lowerCircuit ?? 'N/A'}',
            Icons.trending_down,
            Colors.red.shade600,
          ),
          _buildInfoCard(
            'Quantity Limit',
            '${commodity.quantityLimit ?? 'N/A'} quintals',
            Icons.scale,
            Colors.blue.shade600,
          ),

          _buildInfoCard(
            'District',
            '${commodity.district ?? 'N/A'}',
            Icons.location_on,
            Colors.teal.shade600,
          ),

          const SizedBox(height: 24),

          // Additional Information
          _buildSectionTitle('Trading Information'),
          const SizedBox(height: 16),

          _buildInfoCard(
            'Minimum Order',
            '1 quintal',
            Icons.shopping_cart,
            Colors.indigo.shade600,
          ),
          _buildInfoCard(
            'Delivery Time',
            '2-3 working days',
            Icons.access_time,
            Colors.amber.shade600,
          ),
        ],
      ),
    );
  }

  Widget _buildCentersTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSectionTitle('Delivery Centers'),
              Column(
                children: [
                  _buildLocationRefreshButton(),
                  const SizedBox(height: 4),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildLocationStatusInfo(),
          const SizedBox(height: 16),
          Column(
            children: ref
                .watch(sbtProvider)
                .deliveryCentersList
                .map((e) => _buildCenterCardWithDistance(e))
                .toList(),
          ),

          // Mock delivery centers - in real app, this would come from API
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildTradingTab() {
    // Check if user is authenticated
    if (!ref.watch(authProvider).isAuthenticated) {
      return _buildAuthPrompt();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Trading Options'),
          const SizedBox(height: 16),

          // Quantity Selector
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: context.isDarkMode
                      ? Colors.black.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Quantity (Quintals)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: InputQty(
                    maxVal: 1000,
                    initVal: _selectedQuantity,
                    minVal: 1,
                    steps: 1,
                    onQtyChanged: (val) {
                      setState(() {
                        _selectedQuantity = val;
                      });
                    },
                    decoration: QtyDecorationProps(
                      isBordered: true,
                      borderShape: BorderShapeBtn.square,
                      btnColor: Colors.green.shade900,
                      plusBtn: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.green.shade900,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      minusBtn: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.red.shade900,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.remove,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      width: 60,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Amount Input Field
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: context.cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: context.isDarkMode
                      ? Colors.black.withOpacity(0.2)
                      : Colors.grey.withOpacity(0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Amount (₹)',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: context.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(0),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.green, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: InputQty.double(
                    maxVal: 100000,
                    initVal: _selectedAmount,
                    minVal: 0,
                    steps: 100,
                    onQtyChanged: (val) {
                      setState(() {
                        _selectedAmount = val;
                        _amountController.text = val.toStringAsFixed(2);
                      });
                    },
                    decoration: QtyDecorationProps(
                      isBordered: true,
                      borderShape: BorderShapeBtn.square,
                      btnColor: Colors.green.shade900,
                      plusBtn: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.green.shade900,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      minusBtn: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.red.shade900,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.remove,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      width: 60,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showBuyDialog(),
                  icon: const Icon(Icons.shopping_cart),
                  label: const Text('Buy Now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade900,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showSellDialog(),
                  icon: const Icon(Icons.sell),
                  label: const Text('Sell Now'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade900,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Buyer and Seller Lists
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Buyers'),
                    const SizedBox(height: 12),
                    _buildBuyerSellerList(true), // true for buyers
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionTitle('Sellers'),
                    const SizedBox(height: 12),
                    _buildBuyerSellerList(false), // false for sellers
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: context.textPrimary,
      ),
    );
  }

  /// Builds an information card with icon and styling
  Widget _buildInfoCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: context.isDarkMode
                ? Colors.black.withOpacity(0.2)
                : Colors.grey.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: context.textSecondary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 16,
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

  /// Builds a parameter row for the quality parameters table
  Widget _buildParameterRow(
    String parameter,
    String minValue,
    String maxValue,
    bool isEven,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isEven
            ? (context.isDarkMode ? Colors.grey.shade900 : Colors.grey.shade50)
            : Colors.transparent,
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              parameter,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: context.textPrimary,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                minValue,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.1),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                maxValue,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCenterCard(
    String name,
    String distance,
    String timing,
    IconData icon,
    Color color, {
    dynamic warehouseData,
  }) {
    return InkWell(
      onTap: () => _showChargesPopup(warehouseData),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: context.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
          boxShadow: [
            BoxShadow(
              color: context.isDarkMode
                  ? Colors.black.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on,
                        size: 14,
                        color: context.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        distance,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.textSecondary,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'View Charges',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.blue.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Locate button
                // InkWell(
                //   onTap: () => _openLocationOnMap(warehouseData),
                //   borderRadius: BorderRadius.circular(8),
                //   child: Container(
                //     padding: const EdgeInsets.all(8),
                //     decoration: BoxDecoration(
                //       color: Colors.green.shade50,
                //       borderRadius: BorderRadius.circular(8),
                //       border: Border.all(color: Colors.green.shade200),
                //     ),
                //     child: Row(
                //       mainAxisSize: MainAxisSize.min,
                //       children: [
                //         Icon(
                //           Icons.location_on_outlined,
                //           size: 16,
                //           color: Colors.green.shade700,
                //         ),
                //         const SizedBox(width: 4),
                //         Text(
                //           'Locate',
                //           style: TextStyle(
                //             fontSize: 12,
                //             color: Colors.green.shade700,
                //             fontWeight: FontWeight.w500,
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),
                // ),
                const SizedBox(width: 8),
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
    );
  }

  Widget _buildCenterCardWithDistance(dynamic warehouseData) {
    return FutureBuilder<String>(
      future: _calculateDistance(warehouseData),
      builder: (context, snapshot) {
        String distance = snapshot.data ?? 'Calculating...';
        if (snapshot.connectionState == ConnectionState.waiting) {
          distance = 'Calculating...';
        } else if (snapshot.hasError) {
          distance = 'Distance unavailable';
        }

        return _buildCenterCard(
          '${warehouseData.warehouseName}',
          distance,
          'Open 9 AM - 6 PM',
          Icons.warehouse,
          Colors.green.shade600,
          warehouseData: warehouseData,
        );
      },
    );
  }

  Future<String> _calculateDistance(dynamic warehouseData) async {
    try {
      // Check if warehouse data is valid
      if (warehouseData == null) {
        return 'Location unavailable';
      }

      // Check if lat/long are available
      if (warehouseData.lat == null || warehouseData.long == null) {
        return 'Location unavailable';
      }

      // Parse coordinates with better error handling
      double? lat = double.tryParse(warehouseData.lat.toString());
      double? lng = double.tryParse(warehouseData.long.toString());

      // Validate coordinates
      if (lat == null || lng == null || lat == 0.0 || lng == 0.0) {
        return 'Location unavailable';
      }

      // Check if coordinates are within valid range
      if (lat.abs() > 90 || lng.abs() > 180) {
        return 'Invalid coordinates';
      }

      // Get distance from current location
      return await _locationService.getDistanceFromCurrentLocation(lat, lng);
    } catch (e) {
      print('Error calculating distance: $e');
      return 'Distance unavailable';
    }
  }

  Future<void> _openLocationOnMap(dynamic warehouseData) async {
    try {
      // Validate warehouse data
      if (warehouseData == null ||
          warehouseData.lat == null ||
          warehouseData.long == null) {
        _showErrorSnackBar('Location information not available');
        return;
      }

      // Parse coordinates
      double? lat = double.tryParse(warehouseData.lat.toString());
      double? lng = double.tryParse(warehouseData.long.toString());

      // Validate coordinates
      if (lat == null || lng == null || lat == 0.0 || lng == 0.0) {
        _showErrorSnackBar('Invalid location coordinates');
        return;
      }

      // Check coordinate bounds
      if (lat.abs() > 90 || lng.abs() > 180) {
        _showErrorSnackBar('Invalid location coordinates');
        return;
      }

      // Create map URLs for different platforms
      final String warehouseName =
          warehouseData.warehouseName ?? 'Delivery Center';
      final String encodedName = Uri.encodeComponent(warehouseName);

      // Try Google Maps first (works on both iOS and Android)
      final String googleMapsUrl =
          'https://www.google.com/maps/search/?api=1&query=$lat,$lng&query_place_id=$encodedName';

      // Alternative: Apple Maps for iOS (more native experience)
      final String appleMapsUrl =
          'https://maps.apple.com/?ll=$lat,$lng&q=$encodedName';

      // Try to launch Google Maps first
      final Uri googleMapsUri = Uri.parse(googleMapsUrl);
      if (await canLaunchUrl(googleMapsUri)) {
        await launchUrl(googleMapsUri, mode: LaunchMode.externalApplication);
      } else {
        // Fallback to Apple Maps on iOS
        final Uri appleMapsUri = Uri.parse(appleMapsUrl);
        if (await canLaunchUrl(appleMapsUri)) {
          await launchUrl(appleMapsUri, mode: LaunchMode.externalApplication);
        } else {
          _showErrorSnackBar('No map app available to open location');
        }
      }
    } catch (e) {
      print('Error opening map: $e');
      _showErrorSnackBar('Failed to open map location');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade600,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Widget _buildLocationRefreshButton() {
    return TextButton.icon(
      onPressed: () async {
        // First check and request permissions explicitly
        final permission = await _locationService.requestLocationPermission();

        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text(
                  'Location permission is required to calculate distances. Please enable location access in Settings.',
                ),
                backgroundColor: Colors.orange.shade600,
                duration: const Duration(seconds: 4),
                action: SnackBarAction(
                  label: 'Open Settings',
                  textColor: Colors.white,
                  onPressed: () {
                    Geolocator.openAppSettings();
                  },
                ),
              ),
            );
          }
          return;
        }

        // If permission granted, refresh location
        setState(() {
          _locationService
              .refreshLocation()
              .then((position) {
                if (mounted) {
                  if (position != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Location updated successfully!'),
                        backgroundColor: Colors.green.shade600,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                  setState(() {}); // Trigger rebuild to recalculate distances
                }
              })
              .catchError((error) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Failed to get location: ${error.toString()}',
                      ),
                      backgroundColor: Colors.red.shade600,
                    ),
                  );
                }
                return null;
              });
        });
      },
      icon: Icon(Icons.refresh, size: 16, color: Colors.blue.shade600),
      label: Text(
        'Refresh Location',
        style: TextStyle(fontSize: 12, color: Colors.blue.shade600),
      ),
    );
  }

  Widget _buildLocationStatusInfo() {
    return FutureBuilder<String>(
      future: _locationService.getLocationPermissionStatus(),
      builder: (context, snapshot) {
        final String statusText =
            snapshot.data ?? 'Checking location status...';
        final bool hasLocation = _locationService.isLocationInitialized;

        // Determine color and icon based on status
        Color backgroundColor;
        Color iconColor;
        Color textColor;
        IconData icon;

        if (statusText.contains('granted')) {
          backgroundColor = Colors.green.shade50;
          iconColor = Colors.green.shade600;
          textColor = Colors.green.shade700;
          icon = Icons.location_on;
        } else if (statusText.contains('denied') ||
            statusText.contains('disabled')) {
          backgroundColor = Colors.red.shade50;
          iconColor = Colors.red.shade600;
          textColor = Colors.red.shade700;
          icon = Icons.location_disabled;
        } else {
          backgroundColor = Colors.orange.shade50;
          iconColor = Colors.orange.shade600;
          textColor = Colors.orange.shade700;
          icon = Icons.location_searching;
        }

        return statusText.contains('denied') || statusText.contains('disabled')
            ? Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: iconColor.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(icon, color: iconColor, size: 16),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            statusText,
                            style: TextStyle(
                              fontSize: 12,
                              color: textColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          if (hasLocation &&
                              _locationService.currentPosition != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Lat: ${_locationService.currentPosition!.latitude.toStringAsFixed(4)}, '
                              'Lng: ${_locationService.currentPosition!.longitude.toStringAsFixed(4)}',
                              style: TextStyle(
                                fontSize: 10,
                                color: textColor.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : SizedBox();
      },
    );
  }

  Widget _buildBuyerSellerList(bool isBuyers) {
    return Consumer(
      builder: (context, ref, child) {
        final sbtState = ref.watch(sbtProvider);

        // Show loading indicator
        if (sbtState.isBuyerSellerLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        // Show error message
        if (sbtState.buyerSellerError != null) {
          return Center(
            child: Column(
              children: [
                Icon(Icons.error_outline, color: Colors.red.shade600, size: 48),
                const SizedBox(height: 8),
                Text(
                  'Failed to load data',
                  style: TextStyle(
                    color: Colors.red.shade600,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  sbtState.buyerSellerError!,
                  style: TextStyle(color: context.textSecondary, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    ref
                        .read(sbtProvider.notifier)
                        .loadBuyerSellerList(
                          commodityId: widget.commodity.commodityId.toString(),
                          productId: widget.commodity.productId.toString(),
                        );
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        // Get the appropriate list based on buyers/sellers
        final List<ErDatum> bids = isBuyers
            ? sbtState.buyersList
            : sbtState.sellersList;

        // Show empty state if no data
        if (bids.isEmpty) {
          return Center(
            child: Column(
              children: [
                Icon(
                  isBuyers
                      ? Icons.person_search
                      : Icons.store_mall_directory_outlined,
                  color: context.textSecondary,
                  size: 48,
                ),
                const SizedBox(height: 8),
                Text(
                  'No ${isBuyers ? 'buyers' : 'sellers'} found',
                  style: TextStyle(
                    color: context.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          );
        }

        // Sort by price - highest for buyers, lowest for sellers
        final sortedBids = List<ErDatum>.from(bids);
        sortedBids.sort((a, b) {
          final priceA = num.tryParse(a.rate.toString()) ?? 0;
          final priceB = num.tryParse(b.rate.toString()) ?? 0;
          return isBuyers ? priceB.compareTo(priceA) : priceA.compareTo(priceB);
        });

        return Column(
          children: sortedBids.map((bid) {
            final bool isMyBid = bid.type.toString() == '1';

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isMyBid
                    ? (isBuyers ? Colors.green : Colors.blue).withOpacity(0.05)
                    : context.cardColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isMyBid
                      ? (isBuyers ? Colors.green : Colors.blue).withOpacity(0.6)
                      : (isBuyers ? Colors.green : Colors.blue).withOpacity(
                          0.3,
                        ),
                  width: isMyBid ? 2 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: context.isDarkMode
                        ? Colors.black.withOpacity(0.1)
                        : Colors.grey.withOpacity(0.05),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          isMyBid ? 'My Bid' : '',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isMyBid
                                ? (isBuyers
                                      ? Colors.green.shade700
                                      : Colors.blue.shade700)
                                : context.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isMyBid) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: (isBuyers ? Colors.green : Colors.blue)
                                .withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'My Bid',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isBuyers
                                  ? Colors.green.shade700
                                  : Colors.blue.shade700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '₹${bid.rate}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: isBuyers
                                    ? Colors.green.shade600
                                    : Colors.blue.shade600,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${bid.qty} quintals',
                              style: TextStyle(
                                fontSize: 12,
                                color: context.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (bid.type.toString() == "1")
                    _buildMyBidActions(bid, isBuyers)
                  else
                    _buildOtherBidActions(bid, isBuyers),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  void _showBuyDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Purchase'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Commodity: ${widget.commodity.commodity}',
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Quantity: $_selectedQuantity quintals',
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Price per quintal: ₹${widget.commodity.bestSeller}',
              overflow: TextOverflow.ellipsis,
            ),
            if (_selectedAmount > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Custom Amount: ₹${_selectedAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Total Amount: ₹${(num.parse('${widget.commodity.bestSeller ?? 0.0}') * _selectedQuantity).toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processBuyOrder();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  void _showSellDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Sale'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Commodity: ${widget.commodity.commodity}',
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Quantity: $_selectedQuantity quintals',
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              'Price per quintal: ₹${widget.commodity.bestBuyer}',
              overflow: TextOverflow.ellipsis,
            ),
            if (_selectedAmount > 0) ...[
              const SizedBox(height: 8),
              Text(
                'Custom Amount: ₹${_selectedAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Total Amount: ₹${(num.parse('${widget.commodity.bestBuyer ?? 0.0}') * _selectedQuantity).toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processSellOrder();
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
  }

  Future<void> _processBuyOrder() async {
    try {
      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Placing buy order...'),
          backgroundColor: Colors.blue,
        ),
      );

      ref
          .read(sbtProvider.notifier)
          .postBid(
            productId: widget.commodity.productId.toString(),
            commodityId: widget.commodity.commodityId.toString(),
            qty: _selectedQuantity.toString(),
            price: _amountController.text.toString(),
            districtId: widget.commodity.districtId.toString(),
            type: "1", // 1 for buy
          )
          .then((value) {
            if (value['status'].toString() == "1") {
              if (mounted) {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Buy order placed for $_selectedQuantity quintals',
                    ),
                    backgroundColor: Colors.green.shade600,
                  ),
                );
              }
            }
          });

      // Show success message
    } catch (e) {
      // Hide loading snackbar and show error dialog
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        // Extract meaningful error message
        String errorMessage = e.toString();
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.substring(11);
        } else if (errorMessage.startsWith('ApiException: ')) {
          errorMessage = errorMessage.substring(14);
        }

        _showErrorDialog(
          'Buy Order Failed',
          'Unable to place your buy order for $_selectedQuantity quintals.\n\n$errorMessage',
        );
      }
    }
  }

  Future<void> _processSellOrder() async {
    try {
      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Placing sell order...'),
          backgroundColor: Colors.blue,
        ),
      );

      await ref
          .read(sbtProvider.notifier)
          .postBid(
            productId: widget.commodity.productId.toString(),
            commodityId: widget.commodity.commodityId.toString(),
            qty: _selectedQuantity.toString(),
            price: _amountController.text.toString(),
            districtId: widget.commodity.districtId.toString(),
            type: "2", // 2 for sell
          );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sell order placed for $_selectedQuantity quintals'),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } catch (e) {
      // Hide loading snackbar and show error dialog
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        // Extract meaningful error message
        String errorMessage = e.toString();
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.substring(11);
        } else if (errorMessage.startsWith('ApiException: ')) {
          errorMessage = errorMessage.substring(14);
        }

        _showErrorDialog(
          'Sell Order Failed',
          'Unable to place your sell order for $_selectedQuantity quintals.\n\n$errorMessage',
        );
      }
    }
  }

  Widget _buildMyBidActions(ErDatum bid, bool isBuyers) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _updateBid(bid, isBuyers),
            icon: const Icon(Icons.edit, size: 14),
            label: const Text('Update', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: isBuyers
                  ? Colors.green.shade600
                  : Colors.blue.shade600,
              side: BorderSide(
                color: (isBuyers ? Colors.green : Colors.blue).withOpacity(0.5),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _deleteBid(bid, isBuyers),
            icon: const Icon(Icons.delete_outline, size: 14),
            label: const Text('Delete', style: TextStyle(fontSize: 12)),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade600,
              side: BorderSide(color: Colors.red.withOpacity(0.5)),
              padding: const EdgeInsets.symmetric(vertical: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOtherBidActions(ErDatum bid, bool isBuyers) {
    return const SizedBox.shrink(); // No action buttons for other users' bids
  }

  void _updateBid(ErDatum bid, bool isBuyers) {
    final TextEditingController priceController = TextEditingController(
      text: bid.rate.toString(),
    );
    final TextEditingController quantityController = TextEditingController(
      text: bid.qty.toString(),
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Update ${isBuyers ? 'Buy' : 'Sell'} Bid'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Price per quintal (₹)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity (quintals)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processBidUpdate(
                bid.bidId,
                priceController.text,
                quantityController.text,
                isBuyers,
              );
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _deleteBid(ErDatum bid, bool isBuyers) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bid'),
        content: Text(
          'Are you sure you want to delete your ${isBuyers ? 'buy' : 'sell'} bid?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _processBidDeletion(
                bid.tradeId?.toString() ?? bid.bidId.toString(),
                isBuyers,
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _processBidUpdate(
    String bidId,
    String price,
    String quantity,
    bool isBuyers,
  ) async {
    try {
      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Updating bid...'),
          backgroundColor: Colors.blue,
        ),
      );

      await ref
          .read(sbtProvider.notifier)
          .updateBid(
            bidId: bidId,
            qty: quantity,
            price: price,
            commodityId: widget.commodity.commodityId.toString(),
            productId: widget.commodity.productId.toString(),
          );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${isBuyers ? 'Buy' : 'Sell'} bid updated successfully',
            ),
            backgroundColor: isBuyers
                ? Colors.green.shade600
                : Colors.blue.shade600,
          ),
        );
      }
    } catch (e) {
      // Hide loading snackbar and show error dialog
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        // Extract meaningful error message
        String errorMessage = e.toString();
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.substring(11);
        } else if (errorMessage.startsWith('ApiException: ')) {
          errorMessage = errorMessage.substring(14);
        }

        _showErrorDialog(
          'Update Failed',
          'Unable to update your ${isBuyers ? 'buy' : 'sell'} bid.\n\n$errorMessage',
        );
      }
    }
  }

  Future<void> _processBidDeletion(String tradeId, bool isBuyers) async {
    try {
      // Show loading
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Deleting order...'),
          backgroundColor: Colors.blue,
        ),
      );

      await ref.read(deleteOrderProvider(tradeId).future);

      // Refresh the buyer/seller list after successful deletion
      await ref
          .read(sbtProvider.notifier)
          .loadBuyerSellerList(
            commodityId: widget.commodity.commodityId.toString(),
            productId: widget.commodity.productId.toString(),
          );

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${isBuyers ? 'Buy' : 'Sell'} order deleted successfully',
            ),
            backgroundColor: Colors.red.shade600,
          ),
        );
      }
    } catch (e) {
      // Hide loading snackbar and show error dialog
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();

        // Extract meaningful error message
        String errorMessage = e.toString();
        if (errorMessage.startsWith('Exception: ')) {
          errorMessage = errorMessage.substring(11);
        } else if (errorMessage.startsWith('ApiException: ')) {
          errorMessage = errorMessage.substring(14);
        }

        _showErrorDialog(
          'Delete Failed',
          'Unable to delete your ${isBuyers ? 'buy' : 'sell'} order.\n\n$errorMessage',
        );
      }
    }
  }

  /// Build authentication prompt for non-authenticated users
  Widget _buildAuthPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_outline, size: 64, color: Colors.grey.shade400),
            const SizedBox(height: 24),
            Text(
              'Sign In Required',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: context.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Please sign in to access trading features and start buying or selling commodities.',
              style: TextStyle(
                fontSize: 16,
                color: context.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                OutlinedButton(
                  onPressed: () => showLoginBottomSheet(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    side: BorderSide(color: Colors.green.shade600),
                  ),
                  child: Text(
                    'Sign In',
                    style: TextStyle(
                      color: Colors.green.shade600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => showRegisterBottomSheet(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade600,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                  child: const Text(
                    'Sign Up',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.blue.shade600,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'You can still view commodity details and delivery centers without signing in.',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.blue.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SliverTabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar _tabBar;
  final Color _backgroundColor;

  _SliverTabBarDelegate(this._tabBar, this._backgroundColor);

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
    return Container(color: _backgroundColor, child: _tabBar);
  }

  @override
  bool shouldRebuild(_SliverTabBarDelegate oldDelegate) {
    return false;
  }
}
