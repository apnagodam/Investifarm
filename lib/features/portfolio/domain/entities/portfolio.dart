class Portfolio {
  final double balance;
  final double totalValue;
  final double dailyChange;
  final double dailyChangePercentage;
  final List<Holding> holdings;
  final List<Transaction> recentTransactions;

  const Portfolio({
    this.balance = 0.0,
    this.totalValue = 0.0,
    this.dailyChange = 0.0,
    this.dailyChangePercentage = 0.0,
    this.holdings = const [],
    this.recentTransactions = const [],
  });

  Portfolio copyWith({
    double? balance,
    double? totalValue,
    double? dailyChange,
    double? dailyChangePercentage,
    List<Holding>? holdings,
    List<Transaction>? recentTransactions,
  }) {
    return Portfolio(
      balance: balance ?? this.balance,
      totalValue: totalValue ?? this.totalValue,
      dailyChange: dailyChange ?? this.dailyChange,
      dailyChangePercentage:
          dailyChangePercentage ?? this.dailyChangePercentage,
      holdings: holdings ?? this.holdings,
      recentTransactions: recentTransactions ?? this.recentTransactions,
    );
  }

  factory Portfolio.fromJson(Map<String, dynamic> json) {
    return Portfolio(
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      totalValue: (json['totalValue'] as num?)?.toDouble() ?? 0.0,
      dailyChange: (json['dailyChange'] as num?)?.toDouble() ?? 0.0,
      dailyChangePercentage:
          (json['dailyChangePercentage'] as num?)?.toDouble() ?? 0.0,
      holdings:
          (json['holdings'] as List<dynamic>?)
              ?.map((e) => Holding.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      recentTransactions:
          (json['recentTransactions'] as List<dynamic>?)
              ?.map((e) => Transaction.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'balance': balance,
      'totalValue': totalValue,
      'dailyChange': dailyChange,
      'dailyChangePercentage': dailyChangePercentage,
      'holdings': holdings.map((e) => e.toJson()).toList(),
      'recentTransactions': recentTransactions.map((e) => e.toJson()).toList(),
    };
  }
}

class Holding {
  final String symbol;
  final String name;
  final double quantity;
  final double currentPrice;
  final double totalValue;
  final double changePercentage;
  final String logoUrl;

  const Holding({
    required this.symbol,
    required this.name,
    required this.quantity,
    required this.currentPrice,
    required this.totalValue,
    required this.changePercentage,
    this.logoUrl = '',
  });

  Holding copyWith({
    String? symbol,
    String? name,
    double? quantity,
    double? currentPrice,
    double? totalValue,
    double? changePercentage,
    String? logoUrl,
  }) {
    return Holding(
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      currentPrice: currentPrice ?? this.currentPrice,
      totalValue: totalValue ?? this.totalValue,
      changePercentage: changePercentage ?? this.changePercentage,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      name: json['name'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      currentPrice: (json['currentPrice'] as num).toDouble(),
      totalValue: (json['totalValue'] as num).toDouble(),
      changePercentage: (json['changePercentage'] as num).toDouble(),
      logoUrl: json['logoUrl'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'name': name,
      'quantity': quantity,
      'currentPrice': currentPrice,
      'totalValue': totalValue,
      'changePercentage': changePercentage,
      'logoUrl': logoUrl,
    };
  }
}

class Transaction {
  final String id;
  final String type; // 'buy', 'sell', 'dividend'
  final String symbol;
  final double amount;
  final double price;
  final DateTime timestamp;
  final String description;

  const Transaction({
    required this.id,
    required this.type,
    required this.symbol,
    required this.amount,
    required this.price,
    required this.timestamp,
    this.description = '',
  });

  Transaction copyWith({
    String? id,
    String? type,
    String? symbol,
    double? amount,
    double? price,
    DateTime? timestamp,
    String? description,
  }) {
    return Transaction(
      id: id ?? this.id,
      type: type ?? this.type,
      symbol: symbol ?? this.symbol,
      amount: amount ?? this.amount,
      price: price ?? this.price,
      timestamp: timestamp ?? this.timestamp,
      description: description ?? this.description,
    );
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      type: json['type'] as String,
      symbol: json['symbol'] as String,
      amount: (json['amount'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'symbol': symbol,
      'amount': amount,
      'price': price,
      'timestamp': timestamp.toIso8601String(),
      'description': description,
    };
  }
}
