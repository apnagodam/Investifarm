import 'dart:convert';

import 'package:investifarm/core/constants/api_constants.dart';
import 'package:investifarm/core/network/network_service.dart';
import 'package:investifarm/features/wallet/domain/entities/HoldSettlementListModel.dart';
import 'package:investifarm/features/wallet/domain/entities/HoldSummaryModel.dart';
import 'package:investifarm/features/wallet/domain/entities/WalletStatementSummaryModel.dart';
import 'package:investifarm/features/wallet/domain/entities/wallet_statement_model.dart';
import 'package:investifarm/features/wallet/domain/entities/wallet_transactions_list_model.dart';

import '../../domain/repositories/wallet_repository.dart';

class WalletRepositoryImpl implements WalletRepository {
  NetworkService _networkService;

  WalletRepositoryImpl(this._networkService);

  @override
  Future<HoldSummaryModel> getHoldSummary(String walletType) async {
    try {
      final response = await _networkService.post(
        UrlHelper.getSbtHoldSummary,
        queryParameters: {'type': walletType},
      );

      final result = holdSummaryModelFromMap(jsonEncode(response.data));
      return result;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<HoldStatementListModel> getHoldSettlement(String walletType) async {
    try {
      final response = await _networkService.post(
        UrlHelper.getSbtHoldStatement,
        queryParameters: {'type': walletType},
      );

      final result = holdStatementListModelFromMap(jsonEncode(response.data));
      return result;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> withdrawMoney(
    String walletType,
    String amount,
  ) async {
    final response = await _networkService.post(
      UrlHelper.withdrawAmount,
      queryParameters: {'wallet_type': walletType, 'requested_amount': amount},
    );
    return response.data;
  }

  @override
  Future<WalletTransactionListModel> getWalletStatement(
    String walletType, {
    String? fromDate,
    String? toDate,
  }) async {
    try {
      final queryParameters = <String, dynamic>{'wallet_type': walletType};

      if (fromDate != null) {
        queryParameters['from_date'] = fromDate;
      }

      if (toDate != null) {
        queryParameters['to_date'] = toDate;
      }

      final response = await _networkService.get(
        UrlHelper.walletStatement,
        queryParameters: queryParameters,
      );

      final result = walletTransactionListModelFromMap(
        jsonEncode(response.data),
      );
      return result;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<WalletStatementSummaryModel> getWalletSummary(
    String walletType, {
    String? fromDate,
    String? toDate,
  }) async {
    final response = await _networkService.post(
      UrlHelper.walletSummary,
      queryParameters: {
        'from_date': fromDate,
        'to_date': toDate,
        'wallet_type': walletType,
      },
    );
    return walletStatementSummaryModelFromJson(jsonEncode(response.data));
  }
}
