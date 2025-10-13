import 'package:investifarm/features/sbt/domain/entities/PortfolioModel.dart';
import 'package:investifarm/features/sbt/domain/entities/QualityParametersModel.dart';
import 'package:investifarm/features/sbt/domain/entities/WarehouseListModel.dart';
import 'package:investifarm/features/sbt/domain/entities/sbt_commodity_model.dart';
import 'package:investifarm/features/sbt/domain/entities/buyer_seller_list_model.dart';

abstract class SbtRepository {
  Future<PortfolioModel> getPortfolio({String? type = ''});
  Future<WarehouseListModel> getDeliveryCenters(String productId);
  Future<ProductQualityModel> getCommodityParameters(String productId);
  Future<SbtCommodityModel> getSbtCommodities();
  Future<BuyerSelletListModel> getBuyerSellerList({
    required String commodityId,
    required String? productId,
  });
  Future<Map<String, dynamic>> postBid({
    required String? productId,
    required String? commodityId,
    required String? qty,
    required String? price,
    required String? districtId,
    required String? type,
    String? loanType,
    String? schemeId,
  });

  Future<Map<String, dynamic>> updateBid({
    required String bidId,
    required String? qty,
    required String? price,
  });

  Future<Map<String, dynamic>> deleteBid({required String bidId});
}
