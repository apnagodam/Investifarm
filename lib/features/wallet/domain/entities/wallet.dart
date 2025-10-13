class Wallet {
  final double availableBalance;
  final double cashBalance;
  final double pendingBalance;
  final List<WalletTransaction> recentTransactions;
  final AssetAllocation assetAllocation;

  const Wallet({
    this.availableBalance = 0.0,
    this.cashBalance = 0.0,
    this.pendingBalance = 0.0,
    this.recentTransactions = const [],
    this.assetAllocation = const AssetAllocation(),
  });

  Wallet copyWith({
    double? availableBalance,
    double? cashBalance,
    double? pendingBalance,
    List<WalletTransaction>? recentTransactions,
    AssetAllocation? assetAllocation,
  }) {
    return Wallet(
      availableBalance: availableBalance ?? this.availableBalance,
      cashBalance: cashBalance ?? this.cashBalance,
      pendingBalance: pendingBalance ?? this.pendingBalance,
      recentTransactions: recentTransactions ?? this.recentTransactions,
      assetAllocation: assetAllocation ?? this.assetAllocation,
    );
  }

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      availableBalance: (json['availableBalance'] as num?)?.toDouble() ?? 0.0,
      cashBalance: (json['cashBalance'] as num?)?.toDouble() ?? 0.0,
      pendingBalance: (json['pendingBalance'] as num?)?.toDouble() ?? 0.0,
      recentTransactions:
          (json['recentTransactions'] as List<dynamic>?)
              ?.map(
                (e) => WalletTransaction.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      assetAllocation: AssetAllocation.fromJson(
        json['assetAllocation'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'availableBalance': availableBalance,
      'cashBalance': cashBalance,
      'pendingBalance': pendingBalance,
      'recentTransactions': recentTransactions.map((e) => e.toJson()).toList(),
      'assetAllocation': assetAllocation.toJson(),
    };
  }
}

class WalletTransaction {
  final String id;
  final String title;
  final String type; // 'deposit', 'withdrawal', 'transfer', 'purchase', 'sale'
  final double amount;
  final DateTime timestamp;
  final String description;
  final String iconType;

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.type,
    required this.amount,
    required this.timestamp,
    this.description = '',
    this.iconType = 'default',
  });

  WalletTransaction copyWith({
    String? id,
    String? title,
    String? type,
    double? amount,
    DateTime? timestamp,
    String? description,
    String? iconType,
  }) {
    return WalletTransaction(
      id: id ?? this.id,
      title: title ?? this.title,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      timestamp: timestamp ?? this.timestamp,
      description: description ?? this.description,
      iconType: iconType ?? this.iconType,
    );
  }

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as String,
      title: json['title'] as String,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      timestamp: DateTime.parse(json['timestamp'] as String),
      description: json['description'] as String? ?? '',
      iconType: json['iconType'] as String? ?? 'default',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'type': type,
      'amount': amount,
      'timestamp': timestamp.toIso8601String(),
      'description': description,
      'iconType': iconType,
    };
  }
}

class AssetAllocation {
  final double stocks;
  final double bonds;
  final double etfs;
  final double cash;

  const AssetAllocation({
    this.stocks = 0.0,
    this.bonds = 0.0,
    this.etfs = 0.0,
    this.cash = 0.0,
  });

  AssetAllocation copyWith({
    double? stocks,
    double? bonds,
    double? etfs,
    double? cash,
  }) {
    return AssetAllocation(
      stocks: stocks ?? this.stocks,
      bonds: bonds ?? this.bonds,
      etfs: etfs ?? this.etfs,
      cash: cash ?? this.cash,
    );
  }

  factory AssetAllocation.fromJson(Map<String, dynamic> json) {
    return AssetAllocation(
      stocks: (json['stocks'] as num?)?.toDouble() ?? 0.0,
      bonds: (json['bonds'] as num?)?.toDouble() ?? 0.0,
      etfs: (json['etfs'] as num?)?.toDouble() ?? 0.0,
      cash: (json['cash'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {'stocks': stocks, 'bonds': bonds, 'etfs': etfs, 'cash': cash};
  }
}
