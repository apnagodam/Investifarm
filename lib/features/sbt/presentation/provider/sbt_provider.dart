import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:investifarm/features/sbt/domain/entities/QualityParametersModel.dart';
import 'package:investifarm/features/sbt/domain/entities/WarehouseListModel.dart';
import 'package:investifarm/features/sbt/domain/entities/PortfolioModel.dart';
import '../../domain/entities/sbt_commodity_model.dart';
import '../../domain/entities/buyer_seller_list_model.dart';
import '../../domain/repositories/sbt_repositories.dart';
import '../../data/repositories/sbt_repositries_impl.dart';

// SBT repository provider
final sbtRepositoryProvider = Provider<SbtRepository>((ref) {
  return SbtRepositriesImple();
});

/// SBT state class for managing loading states
class SbtState {
  final SbtCommodityModel? sbtCommodities;
  final BuyerSelletListModel? buyerSellerList;
  final ProductQualityModel? productQualityModel;
  final WarehouseListModel? warehouseListModel;
  final PortfolioModel? portfolio;
  final bool isLoading;
  final bool isBuyerSellerLoading;
  final bool isPortfolioLoading;
  final String? error;
  final String? buyerSellerError;
  final String? portfolioError;

  const SbtState({
    this.sbtCommodities,
    this.buyerSellerList,
    this.productQualityModel,
    this.warehouseListModel,
    this.portfolio,
    this.isLoading = false,
    this.isBuyerSellerLoading = false,
    this.isPortfolioLoading = false,
    this.error,
    this.buyerSellerError,
    this.portfolioError,
  });

  SbtState copyWith({
    SbtCommodityModel? sbtCommodities,
    BuyerSelletListModel? buyerSellerList,
    ProductQualityModel? productQualityModel,
    WarehouseListModel? warehouseListModel,
    PortfolioModel? portfolio,
    bool? isLoading,
    bool? isBuyerSellerLoading,
    bool? isPortfolioLoading,
    String? error,
    String? buyerSellerError,
    String? portfolioError,
  }) {
    return SbtState(
      sbtCommodities: sbtCommodities ?? this.sbtCommodities,
      buyerSellerList: buyerSellerList ?? this.buyerSellerList,
      productQualityModel: productQualityModel ?? this.productQualityModel,
      warehouseListModel: warehouseListModel ?? this.warehouseListModel,
      portfolio: portfolio ?? this.portfolio,
      isLoading: isLoading ?? this.isLoading,
      isBuyerSellerLoading: isBuyerSellerLoading ?? this.isBuyerSellerLoading,
      isPortfolioLoading: isPortfolioLoading ?? this.isPortfolioLoading,
      error: error ?? this.error,
      buyerSellerError: buyerSellerError ?? this.buyerSellerError,
      portfolioError: portfolioError ?? this.portfolioError,
    );
  }

  bool get hasDeliveryCenters =>
      warehouseListModel != null &&
      warehouseListModel!.data != null &&
      warehouseListModel!.data!.isNotEmpty;

  bool get hasQualityParams =>
      productQualityModel != null &&
      productQualityModel!.data != null &&
      productQualityModel!.data!.isNotEmpty;
  // Helper getter methods
  bool get hasSbtCommodities =>
      sbtCommodities != null &&
      sbtCommodities!.data != null &&
      sbtCommodities!.data!.isNotEmpty;

  List<SbtDatum> get commoditiesList =>
      hasSbtCommodities ? sbtCommodities!.data! : [];

  List<ProductDatum> get qualityParametersList =>
      hasQualityParams ? productQualityModel?.data ?? [] : [];

  List<WarehouseDatum> get deliveryCentersList =>
      hasDeliveryCenters ? warehouseListModel?.data ?? [] : [];
  // Buyer/Seller list helper methods
  bool get hasBuyerSellerData =>
      buyerSellerList != null &&
      ((buyerSellerList!.buyerData != null &&
              buyerSellerList!.buyerData!.isNotEmpty) ||
          (buyerSellerList!.sellerData != null &&
              buyerSellerList!.sellerData!.isNotEmpty));

  List<ErDatum> get buyersList => buyerSellerList?.buyerData ?? [];

  List<ErDatum> get sellersList => buyerSellerList?.sellerData ?? [];

  // Portfolio helper methods
  bool get hasPortfolio =>
      portfolio != null &&
      portfolio!.data != null &&
      portfolio!.data!.isNotEmpty;

  List<PortfolioDatum> get portfolioList =>
      hasPortfolio ? portfolio!.data! : [];

  double get totalPortfolioValue => portfolio?.todayValue ?? 0.0;

  String get totalWeight {
    if (!hasPortfolio) return '0';
    return portfolioList.fold('0', (previous, item) {
      final weight = double.tryParse(item.totalWeight ?? '0') ?? 0.0;
      final prevWeight = double.tryParse(previous) ?? 0.0;
      return (prevWeight + weight).toString();
    });
  }

  String get totalBags {
    if (!hasPortfolio) return '0';
    return portfolioList.fold('0', (previous, item) {
      final bags = double.tryParse(item.totalBags ?? '0') ?? 0.0;
      final prevBags = double.tryParse(previous) ?? 0.0;
      return (prevBags + bags).toString();
    });
  }

  // Get commodities by district
  List<SbtDatum> getCommoditiesByDistrict(String district) {
    if (!hasSbtCommodities) return [];
    return sbtCommodities!.data!
        .where((commodity) => commodity.district == district)
        .toList();
  }

  // Get commodities by commodity name
  List<SbtDatum> getCommoditiesByName(String commodityName) {
    if (!hasSbtCommodities) return [];
    return sbtCommodities!.data!
        .where(
          (commodity) =>
              commodity.commodity?.toString().toLowerCase().contains(
                commodityName.toLowerCase(),
              ) ??
              false,
        )
        .toList();
  }

  // Get unique districts
  List<String> get uniqueDistricts {
    if (!hasSbtCommodities) return [];
    final districts = <String>{};
    for (final commodity in sbtCommodities!.data!) {
      if (commodity.district != null) {
        districts.add(commodity.district.toString());
      }
    }
    return districts.toList()..sort();
  }

  // Get unique commodities
  List<String> get uniqueCommodities {
    if (!hasSbtCommodities) return [];
    final commodities = <String>{};
    for (final commodity in sbtCommodities!.data!) {
      if (commodity.commodity != null) {
        commodities.add(commodity.commodity.toString());
      }
    }
    return commodities.toList()..sort();
  }

  // Get commodities by SBT type
  List<SbtDatum> getCommoditiesBySbtType(String sbtType) {
    if (!hasSbtCommodities) return [];
    return sbtCommodities!.data!
        .where((commodity) => commodity.sbtType == sbtType)
        .toList();
  }

  // Get commodities within price range
  List<SbtDatum> getCommoditiesInPriceRange({
    required double minPrice,
    required double maxPrice,
  }) {
    if (!hasSbtCommodities) return [];
    return sbtCommodities!.data!.where((commodity) {
      final upperCircuit = (commodity.upperCircuit ?? 0).toDouble();
      final lowerCircuit = (commodity.lowerCircuit ?? 0).toDouble();
      return (upperCircuit >= minPrice && upperCircuit <= maxPrice) ||
          (lowerCircuit >= minPrice && lowerCircuit <= maxPrice);
    }).toList();
  }
}

/// SBT notifier for comprehensive state management
class SbtNotifier extends Notifier<SbtState> {
  late final SbtRepository _repository;

  @override
  SbtState build() {
    _repository = ref.read(sbtRepositoryProvider);

    // Note: SBT commodities will be loaded on-demand when needed
    // Removed automatic loading to prevent blocking the splash screen

    return const SbtState();
  }

  Future<void> loadDeliveryCenters(String productId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final warehouseListModel = await _repository.getDeliveryCenters(
        productId,
      );
      state = state.copyWith(
        warehouseListModel: warehouseListModel,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      // Handle API-specific errors
      final errorMessage = 'API Error: ${e.message}';
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        warehouseListModel: null,
      );
      print(
        'API Error loading SBT commodities: ${e.message} (Status: ${e.status})',
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load quality parameters: ${e.toString()}',
        warehouseListModel: null,
      );
      print('Error loading quality parameters: $e');
      rethrow;
    }
  }

  Future<void> loadQualityParams(String productId) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      final productQualityModel = await _repository.getCommodityParameters(
        productId,
      );
      state = state.copyWith(
        productQualityModel: productQualityModel,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      // Handle API-specific errors
      final errorMessage = 'API Error: ${e.message}';
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        sbtCommodities: null,
      );
      print(
        'API Error loading SBT commodities: ${e.message} (Status: ${e.status})',
      );
      rethrow;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load quality parameters: ${e.toString()}',
        productQualityModel: null,
      );
      print('Error loading quality parameters: $e');
      rethrow;
    }
  }

  /// Load SBT commodities
  Future<void> loadSbtCommodities() async {
    try {
      // Set loading state
      state = state.copyWith(isLoading: true, error: null);

      // Fetch data from repository
      final sbtCommodities = await _repository.getSbtCommodities();

      // Update state with successful data
      state = state.copyWith(
        sbtCommodities: sbtCommodities,
        isLoading: false,
        error: null,
      );
    } on ApiException catch (e) {
      // Handle API-specific errors
      final errorMessage = 'API Error: ${e.message}';
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
        sbtCommodities: null,
      );
      print(
        'API Error loading SBT commodities: ${e.message} (Status: ${e.status})',
      );
      rethrow;
    } catch (e) {
      // Handle other errors
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load commodities: ${e.toString()}',
        sbtCommodities: null,
      );
      print('Error loading SBT commodities: $e');
      rethrow;
    }
  }

  /// Load buyer/seller list for a specific commodity
  Future<void> loadBuyerSellerList({
    required String commodityId,
    required String? productId,
  }) async {
    try {
      // Set loading state for buyer/seller data
      state = state.copyWith(
        isBuyerSellerLoading: true,
        buyerSellerError: null,
      );

      // Fetch data from repository
      final buyerSellerList = await _repository.getBuyerSellerList(
        commodityId: commodityId,
        productId: productId,
      );

      // Update state with successful data
      state = state.copyWith(
        buyerSellerList: buyerSellerList,
        isBuyerSellerLoading: false,
        buyerSellerError: null,
      );
    } on ApiException catch (e) {
      // Handle API-specific errors
      final errorMessage = 'API Error: ${e.message}';
      state = state.copyWith(
        isBuyerSellerLoading: false,
        buyerSellerError: errorMessage,
        buyerSellerList: null,
      );
      print(
        'API Error loading buyer/seller list: ${e.message} (Status: ${e.status})',
      );
      rethrow;
    } catch (e) {
      // Handle other errors
      state = state.copyWith(
        isBuyerSellerLoading: false,
        buyerSellerError: 'Failed to load trading data: ${e.toString()}',
        buyerSellerList: null,
      );
      print('Error loading buyer/seller list: $e');
      rethrow;
    }
  }

  /// Post a bid (buy or sell)
  Future<Map<String, dynamic>> postBid({
    required String? productId,
    required String? commodityId,
    required String? qty,
    required String? price,
    required String? districtId,
    required String? type, // "1" for buy, "2" for sell
    String? loanType,
    String? schemeId,
  }) async {
    try {
      final result = await _repository.postBid(
        productId: productId,
        commodityId: commodityId,
        qty: qty,
        price: price,
        districtId: districtId,
        type: type,
        loanType: loanType,
        schemeId: schemeId,
      );

      // Refresh the buyer/seller list after successful bid
      if (commodityId != null && districtId != null) {
        await loadBuyerSellerList(
          commodityId: commodityId,
          productId: productId,
        );
      }

      return result;
    } catch (e) {
      print('Error posting bid: $e');
      rethrow; // Let UI handle the error display
    }
  }

  /// Update an existing bid
  Future<Map<String, dynamic>> updateBid({
    required String bidId,
    required String? qty,
    required String? price,
    required String commodityId,
    required String productId,
  }) async {
    try {
      final result = await _repository.updateBid(
        bidId: bidId,
        qty: qty,
        price: price,
      );

      // Refresh the buyer/seller list after successful update
      await loadBuyerSellerList(commodityId: commodityId, productId: productId);

      return result;
    } catch (e) {
      print('Error updating bid: $e');
      rethrow; // Let UI handle the error display
    }
  }

  /// Delete an existing bid
  Future<Map<String, dynamic>> deleteBid({
    required String bidId,
    required String commodityId,
    required String productId,
  }) async {
    try {
      final result = await _repository.deleteBid(bidId: bidId);

      // Refresh the buyer/seller list after successful deletion
      await loadBuyerSellerList(commodityId: commodityId, productId: productId);

      return result;
    } catch (e) {
      print('Error deleting bid: $e');
      rethrow; // Let UI handle the error display
    }
  }

  /// Refresh SBT commodities (pull-to-refresh functionality)
  Future<void> refreshSbtCommodities() async {
    await loadSbtCommodities();
  }

  /// Clear error state
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// Clear buyer/seller error state
  void clearBuyerSellerError() {
    state = state.copyWith(buyerSellerError: null);
  }

  /// Clear buyer/seller data
  void clearBuyerSellerData() {
    state = state.copyWith(
      buyerSellerList: null,
      buyerSellerError: null,
      isBuyerSellerLoading: false,
    );
  }

  /// Reset SBT state (useful for logout scenarios)
  void resetSbtState() {
    state = const SbtState();
  }

  /// Search commodities by query string
  List<SbtDatum> searchCommodities(String query) {
    if (query.isEmpty || !state.hasSbtCommodities) return state.commoditiesList;

    final lowercaseQuery = query.toLowerCase();
    return state.commoditiesList
        .where(
          (commodity) =>
              commodity.commodity?.toString().toLowerCase().contains(
                    lowercaseQuery,
                  ) ==
                  true ||
              commodity.district?.toString().toLowerCase().contains(
                    lowercaseQuery,
                  ) ==
                  true ||
              commodity.sbtType?.toString().toLowerCase().contains(
                    lowercaseQuery,
                  ) ==
                  true,
        )
        .toList();
  }

  /// Load portfolio data
  Future<void> loadPortfolio({String? type = ''}) async {
    try {
      // Set loading state for portfolio
      state = state.copyWith(isPortfolioLoading: true, portfolioError: null);

      // Fetch portfolio data from repository
      final portfolio = await _repository.getPortfolio(type: type);

      // Update state with successful data
      state = state.copyWith(
        portfolio: portfolio,
        isPortfolioLoading: false,
        portfolioError: null,
      );
    } on ApiException catch (e) {
      // Handle API-specific errors
      final errorMessage = 'API Error: ${e.message}';
      state = state.copyWith(
        isPortfolioLoading: false,
        portfolioError: errorMessage,
        portfolio: null,
      );
      print('API Error loading portfolio: ${e.message} (Status: ${e.status})');
      rethrow;
    } catch (e) {
      // Handle other errors
      state = state.copyWith(
        isPortfolioLoading: false,
        portfolioError: 'Failed to load portfolio: ${e.toString()}',
        portfolio: null,
      );
      print('Error loading portfolio: $e');
      rethrow;
    }
  }

  /// Refresh portfolio data
  Future<void> refreshPortfolio({String? type}) async {
    await loadPortfolio(type: type);
  }

  /// Clear portfolio error state
  void clearPortfolioError() {
    state = state.copyWith(portfolioError: null);
  }
}

/// Main SBT provider
final sbtProvider = NotifierProvider<SbtNotifier, SbtState>(
  () => SbtNotifier(),
);

/// Convenience providers for specific data access

/// SBT commodities list provider
final sbtCommoditiesProvider = Provider<List<SbtDatum>>((ref) {
  return ref.watch(sbtProvider).commoditiesList;
});

/// SBT loading state provider
final isSbtLoadingProvider = Provider<bool>((ref) {
  return ref.watch(sbtProvider).isLoading;
});

/// SBT error provider
final sbtErrorProvider = Provider<String?>((ref) {
  return ref.watch(sbtProvider).error;
});

/// Unique districts provider
final sbtDistrictsProvider = Provider<List<String>>((ref) {
  return ref.watch(sbtProvider).uniqueDistricts;
});

/// Unique commodities provider
final sbtCommodityNamesProvider = Provider<List<String>>((ref) {
  return ref.watch(sbtProvider).uniqueCommodities;
});

/// Has SBT data provider
final hasSbtDataProvider = Provider<bool>((ref) {
  return ref.watch(sbtProvider).hasSbtCommodities;
});

/// SBT commodities by district provider
final sbtCommoditiesByDistrictProvider =
    Provider.family<List<SbtDatum>, String>((ref, district) {
      return ref.watch(sbtProvider).getCommoditiesByDistrict(district);
    });

/// SBT commodities by name provider
final sbtCommoditiesByNameProvider = Provider.family<List<SbtDatum>, String>((
  ref,
  commodityName,
) {
  return ref.watch(sbtProvider).getCommoditiesByName(commodityName);
});

/// SBT commodities by type provider
final sbtCommoditiesBySbtTypeProvider = Provider.family<List<SbtDatum>, String>(
  (ref, sbtType) {
    return ref.watch(sbtProvider).getCommoditiesBySbtType(sbtType);
  },
);

/// SBT commodities in price range provider
final sbtCommoditiesInPriceRangeProvider =
    Provider.family<List<SbtDatum>, Map<String, double>>((ref, priceRange) {
      return ref
          .watch(sbtProvider)
          .getCommoditiesInPriceRange(
            minPrice: priceRange['minPrice'] ?? 0.0,
            maxPrice: priceRange['maxPrice'] ?? double.infinity,
          );
    });

/// Delete order provider
final deleteOrderProvider =
    FutureProvider.family<Map<String, dynamic>, String?>((ref, tradeId) async {
      if (tradeId == null || tradeId.isEmpty) {
        throw Exception('Trade ID is required for deletion');
      }

      final repository = ref.watch(sbtRepositoryProvider);
      return await repository.deleteBid(bidId: tradeId);
    });

/// Portfolio providers

/// Portfolio data provider
final portfolioProvider = Provider<PortfolioModel?>((ref) {
  return ref.watch(sbtProvider).portfolio;
});

/// Portfolio loading state provider
final isPortfolioLoadingProvider = Provider<bool>((ref) {
  return ref.watch(sbtProvider).isPortfolioLoading;
});

/// Portfolio error provider
final portfolioErrorProvider = Provider<String?>((ref) {
  return ref.watch(sbtProvider).portfolioError;
});

/// Portfolio list provider
final portfolioListProvider = Provider<List<PortfolioDatum>>((ref) {
  return ref.watch(sbtProvider).portfolioList;
});

/// Total portfolio value provider
final totalPortfolioValueProvider = Provider<dynamic>((ref) {
  return ref.watch(sbtProvider).totalPortfolioValue;
});

/// Total weight provider
final totalWeightProvider = Provider<String>((ref) {
  return ref.watch(sbtProvider).totalWeight;
});

/// Total bags provider
final totalBagsProvider = Provider<String>((ref) {
  return ref.watch(sbtProvider).totalBags;
});

/// Has portfolio data provider
final hasPortfolioProvider = Provider<bool>((ref) {
  return ref.watch(sbtProvider).hasPortfolio;
});
