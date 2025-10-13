// To parse this JSON data, do
//
//     final walletStatementModel = walletStatementModelFromMap(jsonString);

import 'dart:convert';

WalletStatementModel walletStatementModelFromMap(String str) =>
    WalletStatementModel.fromMap(json.decode(str));

String walletStatementModelToMap(WalletStatementModel data) =>
    json.encode(data.toMap());

class WalletStatementModel {
  List<WalletStatementData>? data;
  dynamic status;
  dynamic message;
  StatementSummary? summary;

  WalletStatementModel({this.data, this.status, this.message, this.summary});

  factory WalletStatementModel.fromMap(Map<String, dynamic> json) =>
      WalletStatementModel(
        data: json["data"] == null
            ? []
            : List<WalletStatementData>.from(
                json["data"]!.map((x) => WalletStatementData.fromMap(x)),
              ),
        status: json["status"],
        message: json["message"],
        summary: json["summary"] == null
            ? null
            : StatementSummary.fromMap(json["summary"]),
      );

  Map<String, dynamic> toMap() => {
    "data": data == null ? [] : List<dynamic>.from(data!.map((x) => x.toMap())),
    "status": status,
    "message": message,
    "summary": summary?.toMap(),
  };
}

class WalletStatementData {
  dynamic id;
  dynamic transactionId;
  dynamic userId;
  dynamic walletType;
  dynamic transactionType;
  dynamic amount;
  dynamic previousBalance;
  dynamic currentBalance;
  dynamic description;
  dynamic referenceId;
  dynamic referenceType;
  dynamic status;
  DateTime? createdAt;
  DateTime? updatedAt;

  WalletStatementData({
    this.id,
    this.transactionId,
    this.userId,
    this.walletType,
    this.transactionType,
    this.amount,
    this.previousBalance,
    this.currentBalance,
    this.description,
    this.referenceId,
    this.referenceType,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  factory WalletStatementData.fromMap(Map<String, dynamic> json) =>
      WalletStatementData(
        id: json["id"],
        transactionId: json["transaction_id"],
        userId: json["user_id"],
        walletType: json["wallet_type"],
        transactionType: json["transaction_type"],
        amount: json["amount"],
        previousBalance: json["previous_balance"],
        currentBalance: json["current_balance"],
        description: json["description"],
        referenceId: json["reference_id"],
        referenceType: json["reference_type"],
        status: json["status"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toMap() => {
    "id": id,
    "transaction_id": transactionId,
    "user_id": userId,
    "wallet_type": walletType,
    "transaction_type": transactionType,
    "amount": amount,
    "previous_balance": previousBalance,
    "current_balance": currentBalance,
    "description": description,
    "reference_id": referenceId,
    "reference_type": referenceType,
    "status": status,
    "created_at": createdAt?.toIso8601String(),
    "updated_at": updatedAt?.toIso8601String(),
  };
}

class StatementSummary {
  dynamic openingBalance;
  dynamic totalCredit;
  dynamic totalDebit;
  dynamic closingBalance;
  dynamic totalTransactions;

  StatementSummary({
    this.openingBalance,
    this.totalCredit,
    this.totalDebit,
    this.closingBalance,
    this.totalTransactions,
  });

  factory StatementSummary.fromMap(Map<String, dynamic> json) =>
      StatementSummary(
        openingBalance: json["opening_balance"],
        totalCredit: json["total_credit"],
        totalDebit: json["total_debit"],
        closingBalance: json["closing_balance"],
        totalTransactions: json["total_transactions"],
      );

  Map<String, dynamic> toMap() => {
    "opening_balance": openingBalance,
    "total_credit": totalCredit,
    "total_debit": totalDebit,
    "closing_balance": closingBalance,
    "total_transactions": totalTransactions,
  };
}
