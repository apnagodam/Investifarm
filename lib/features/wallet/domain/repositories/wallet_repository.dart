import 'package:investifarm/features/wallet/domain/entities/HoldSettlementListModel.dart';
import 'package:investifarm/features/wallet/domain/entities/HoldSummaryModel.dart';
import 'package:investifarm/features/wallet/domain/entities/WalletStatementSummaryModel.dart';
import 'package:investifarm/features/wallet/domain/entities/sbt_trade_model.dart';
import 'package:investifarm/features/wallet/domain/entities/wallet_statement_model.dart';
import 'package:investifarm/features/wallet/domain/entities/wallet_transactions_list_model.dart';

abstract class WalletRepository {
  Future<HoldSummaryModel> getHoldSummary(String walletType);
  Future<HoldStatementListModel> getHoldSettlement(String walletType);
  Future<Map<String, dynamic>> withdrawMoney(String walletType, String amount);
  Future<WalletTransactionListModel> getWalletStatement(
    String walletType, {
    String? fromDate,
    String? toDate,
  });

  Future<WalletStatementSummaryModel> getWalletSummary(
    String walletType, {
    String? fromDate,
    String? toDate,
  });
}
