class ApiConstants {
  // Base URLs
  static const String baseUrl = 'https://apnagodam.com/';
  static const String testBaseUrl = 'https://demoaws.apnagodam.com/';

  // API Endpoints
  static const String portfolio = 'user_api/stock_data?type=';
  static const String wallet = '/wallet';
  static const String transactions = '/transactions';
  static const String stocks = '/stocks';
  static const String marketData = '/market-data';

  // Mock endpoints for development
  static const String mockPortfolio = '/users/1';
  static const String mockTransactions = '/posts';

  // Headers
  static const Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Timeouts
  static const int connectTimeout = 30000; // 30 seconds
  static const int receiveTimeout = 25000; // 25 seconds
  static const int sendTimeout = 15000; // 15 seconds
}

/// URL Helper class for building complete API URLs
class UrlHelper {
  static const String _baseUrl = ApiConstants.baseUrl;
  static const String _testBaseUrl = ApiConstants.testBaseUrl;
  static bool _useMockApi = true; // Toggle for development

  /// Get the current base URL (mock or production)
  static String get baseUrl => _useMockApi ? _testBaseUrl : _baseUrl;

  /// Toggle between mock and production API
  static void setUseMockApi(bool useMock) {
    _useMockApi = useMock;
  }

  /// Build complete URL for given endpoint
  static String buildUrl(String endpoint) {
    return '$baseUrl$endpoint';
  }

  // Portfolio URLs
  static String get portfolioUrl => buildUrl('user_api/stock_data?type=');
  static String get mockPortfolioUrl => buildUrl(ApiConstants.mockPortfolio);
  static String portfolioByIdUrl(String id) =>
      buildUrl('${ApiConstants.portfolio}/$id');

  // Wallet URLs
  static String get withdrawAmount => buildUrl('user_api/withdrawal-request');
  static String get walletStatement => buildUrl('user_api/wallet-statement');
  static String get walletSummary =>
      buildUrl('user_api/wallet-statement-summery');
  //
  static String get logoutUrl => buildUrl('/auth/logout');
  static String get sendOtp => buildUrl('api/v1_apna_send_otp');
  static String get verifyOtp => buildUrl('api/apna_verify_otp');
  static String get userDetails => buildUrl('user_api/apna_u_user_details');
  static String get getSbtHoldSummary => buildUrl('user_api/hold-data-summery');
  static String get getSbtHoldStatement => buildUrl('user_api/hold-data-list');

  // User URLs
  static String get userProfileUrl => buildUrl('/user/profile');
  static String get userSettingsUrl => buildUrl('/user/settings');
  static String userByIdUrl(String id) => buildUrl('/user/$id');
  static String get getPortfolio => buildUrl('user_api/stock_data');
  //Sbt Apis
  static String get sbtCommodities => buildUrl('sbt_api/sbt_product_list');
  static String get deliveryCenters =>
      buildUrl('user_api/product-delivery-center');
  static String get buyerSellerList => buildUrl('sbt_api/sbt_trade_list');
  static String get postBid => buildUrl('sbt_api/sbt_trade_save');
  static String get updateBid => buildUrl('sbt_api/sbt_trade_edit');
  static String get deleteBid => buildUrl('sbt_api/sbt_trade_order_cancelled');
  static String get deleteSbtOrder =>
      buildUrl('sbt_api/sbt_trade_order_cancelled');
  static String get commodityQuality =>
      buildUrl('user_api/product-quality-parameter');
}
