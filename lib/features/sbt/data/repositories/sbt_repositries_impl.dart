import 'dart:convert';

import 'package:investifarm/core/constants/api_constants.dart';
import 'package:investifarm/core/network/dio_singleton.dart';
import 'package:investifarm/core/network/network_service.dart';
import 'package:investifarm/features/sbt/domain/entities/PortfolioModel.dart';
import 'package:investifarm/features/sbt/domain/entities/QualityParametersModel.dart';
import 'package:investifarm/features/sbt/domain/entities/WarehouseListModel.dart';
import 'package:investifarm/features/sbt/domain/entities/sbt_commodity_model.dart';
import 'package:investifarm/features/sbt/domain/entities/buyer_seller_list_model.dart';
import 'package:investifarm/features/sbt/domain/repositories/sbt_repositories.dart';

/// Exception class for API error responses
class ApiException implements Exception {
  final String message;
  final String? status;

  ApiException(this.message, [this.status]);

  @override
  String toString() => 'ApiException: $message';
}

class SbtRepositriesImple extends SbtRepository {
  final DioSingleton _dioSingleton = DioSingleton.getInstance();
  late final NetworkService _networkService;

  SbtRepositriesImple() {
    _networkService = NetworkService(_dioSingleton.dio);
  }

  @override
  Future<ProductQualityModel> getCommodityParameters(String productId) async {
    final response = await _networkService.post(
      UrlHelper.commodityQuality,
      queryParameters: {'product_id': productId},
    );

    return productQualityModelFromMap(jsonEncode(response.data));
  }

  /// Validates API response status and throws exception if status != "1"
  void _validateApiResponse(Map<String, dynamic> responseData) {
    final status = responseData['status']?.toString();
    if (status != "1") {
      final message =
          responseData['message']?.toString() ?? 'Unknown error occurred';
      throw ApiException(message, status);
    }
  }

  @override
  Future<SbtCommodityModel> getSbtCommodities() async {
    final response = await _networkService.get(UrlHelper.sbtCommodities);

    // Validate API response status
    _validateApiResponse(response.data);

    return sbtCommodityModelFromMap(jsonEncode(response.data));
  }

  @override
  Future<BuyerSelletListModel> getBuyerSellerList({
    required String commodityId,
    required String? productId,
  }) async {
    final queryParams = <String, dynamic>{
      'commodity': commodityId,
      if (productId != null) 'product_id': productId,
    };

    final response = await _networkService.get(
      UrlHelper.buyerSellerList,
      queryParameters: queryParams,
    );

    // Validate API response status
    _validateApiResponse(response.data);

    return buyerSelletListModelFromMap(jsonEncode(response.data));
  }

  @override
  Future<Map<String, dynamic>> postBid({
    required String? productId,
    required String? commodityId,
    required String? qty,
    required String? price,
    required String? districtId,
    required String? type,
    String? loanType,
    String? schemeId,
  }) async {
    final queryParams = <String, dynamic>{
      "product_id": productId,
      "commodity": commodityId,
      "qty": qty,
      "price": price,
      "district_id": districtId,
      "type": type,
      "loan_type": loanType ?? "0",
      "scheme_id": schemeId ?? "0",
    };

    final response = await _networkService.post(
      UrlHelper.postBid,
      queryParameters: queryParams,
    );

    // Validate API response status
    _validateApiResponse(response.data);

    return response.data;
  }

  @override
  Future<Map<String, dynamic>> updateBid({
    required String bidId,
    required String? qty,
    required String? price,
  }) async {
    final queryParams = <String, dynamic>{
      "bid_id": bidId,
      "qty": qty,
      "price": price,
    };

    final response = await _networkService.post(
      UrlHelper.updateBid,
      queryParameters: queryParams,
    );

    // Validate API response status
    _validateApiResponse(response.data);

    return response.data;
  }

  @override
  Future<Map<String, dynamic>> deleteBid({required String bidId}) async {
    final queryParams = <String, dynamic>{"order_id": bidId};

    final response = await _networkService.get(
      UrlHelper.deleteBid,
      queryParameters: queryParams,
    );

    // Validate API response status
    _validateApiResponse(response.data);

    return response.data;
  }

  @override
  Future<WarehouseListModel> getDeliveryCenters(String productId) async {
    final response = await _networkService.post(
      UrlHelper.deliveryCenters,
      queryParameters: {'product_id': productId},
    );

    return warehouseListModelFromMap(jsonEncode(response.data));
  }

  @override
  Future<PortfolioModel> getPortfolio({String? type = ''}) async {
    final response = await _networkService.post(
      UrlHelper.portfolioUrl,
      queryParameters: {'type': type},
    );

    return portfolioModelFromJson(jsonEncode(response.data));
  }
}
