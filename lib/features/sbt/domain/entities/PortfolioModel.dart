// To parse this JSON data, do
//
//     final portfolioModel = portfolioModelFromJson(jsonString);

import 'dart:convert';

PortfolioModel portfolioModelFromJson(String str) =>
    PortfolioModel.fromJson(json.decode(str));

String portfolioModelToJson(PortfolioModel data) => json.encode(data.toJson());

class PortfolioModel {
  dynamic? status;
  dynamic? message;
  List<PortfolioDatum>? data;
  dynamic? todayValue;

  PortfolioModel({this.status, this.message, this.data, this.todayValue});

  factory PortfolioModel.fromJson(Map<String, dynamic> json) => PortfolioModel(
    status: json["status"],
    message: json["message"],
    data: json["data"] == null
        ? []
        : List<PortfolioDatum>.from(
            json["data"]!.map((x) => PortfolioDatum.fromJson(x)),
          ),
    todayValue: json["today_value"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "message": message,
    "data": data == null
        ? []
        : List<dynamic>.from(data!.map((x) => x.toJson())),
    "today_value": todayValue,
  };
}

class PortfolioDatum {
  dynamic? totalWeight;
  dynamic? totalBags;

  PortfolioDatum({this.totalWeight, this.totalBags});

  factory PortfolioDatum.fromJson(Map<String, dynamic> json) => PortfolioDatum(
    totalWeight: json["total_weight"],
    totalBags: json["total_bags"],
  );

  Map<String, dynamic> toJson() => {
    "total_weight": totalWeight,
    "total_bags": totalBags,
  };
}
