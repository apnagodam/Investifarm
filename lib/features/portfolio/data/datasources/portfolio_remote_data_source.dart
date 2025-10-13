import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/network_service.dart';
import '../../domain/entities/portfolio.dart';
import 'portfolio_data_source.dart';

class PortfolioRemoteDataSourceImpl implements PortfolioRemoteDataSource {
  final NetworkService _networkService;

  PortfolioRemoteDataSourceImpl(this._networkService);

  @override
  Future<Portfolio> getPortfolio() async {
    try {
      // For development, we'll return mock data
      // In production, this would make an actual API call
      await Future.delayed(
        const Duration(milliseconds: 500),
      ); // Simulate network delay

      return Portfolio(
        balance: 250000.0,
        totalValue: 265000.0,
        dailyChange: 15000.0,
        dailyChangePercentage: 2.5,
        holdings: [
          const Holding(
            symbol: 'AAPL',
            name: 'Apple Inc.',
            quantity: 50.0,
            currentPrice: 175.50,
            totalValue: 8775.0,
            changePercentage: 1.2,
          ),
          const Holding(
            symbol: 'GOOGL',
            name: 'Alphabet Inc.',
            quantity: 25.0,
            currentPrice: 125.30,
            totalValue: 3132.50,
            changePercentage: -0.8,
          ),
          const Holding(
            symbol: 'TSLA',
            name: 'Tesla, Inc.',
            quantity: 30.0,
            currentPrice: 215.75,
            totalValue: 6472.50,
            changePercentage: 3.2,
          ),
        ],
        recentTransactions: [
          Transaction(
            id: '1',
            type: 'buy',
            symbol: 'AAPL',
            amount: 2500.0,
            price: 175.50,
            timestamp: DateTime.now().subtract(const Duration(hours: 2)),
            description: 'Bought AAPL',
          ),
          Transaction(
            id: '2',
            type: 'sell',
            symbol: 'GOOGL',
            amount: 1800.0,
            price: 125.30,
            timestamp: DateTime.now().subtract(const Duration(days: 1)),
            description: 'Sold GOOGL',
          ),
          Transaction(
            id: '3',
            type: 'dividend',
            symbol: 'AAPL',
            amount: 150.0,
            price: 0.0,
            timestamp: DateTime.now().subtract(const Duration(days: 3)),
            description: 'Dividend received',
          ),
        ],
      );
    } catch (e) {
      throw Exception('Failed to fetch portfolio: $e');
    }
  }

  @override
  Future<Portfolio> updatePortfolioBalance(double newBalance) async {
    try {
      // In a real app, this would make an API call
      await Future.delayed(const Duration(milliseconds: 300));

      final currentPortfolio = await getPortfolio();
      return currentPortfolio.copyWith(balance: newBalance);
    } catch (e) {
      throw Exception('Failed to update portfolio balance: $e');
    }
  }

  @override
  Future<List<Transaction>> getTransactionHistory() async {
    try {
      final portfolio = await getPortfolio();
      return portfolio.recentTransactions;
    } catch (e) {
      throw Exception('Failed to fetch transaction history: $e');
    }
  }

  @override
  Future<Transaction> addTransaction(Transaction transaction) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      return transaction;
    } catch (e) {
      throw Exception('Failed to add transaction: $e');
    }
  }

  @override
  Future<List<Holding>> getHoldings() async {
    try {
      final portfolio = await getPortfolio();
      return portfolio.holdings;
    } catch (e) {
      throw Exception('Failed to fetch holdings: $e');
    }
  }

  @override
  Future<Holding> addHolding(Holding holding) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      return holding;
    } catch (e) {
      throw Exception('Failed to add holding: $e');
    }
  }

  @override
  Future<Holding> updateHolding(Holding holding) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      return holding;
    } catch (e) {
      throw Exception('Failed to update holding: $e');
    }
  }

  @override
  Future<void> removeHolding(String symbol) async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
    } catch (e) {
      throw Exception('Failed to remove holding: $e');
    }
  }
}

// Providers
final portfolioRemoteDataSourceProvider = Provider<PortfolioRemoteDataSource>((
  ref,
) {
  final networkService = ref.read(networkServiceProvider);
  return PortfolioRemoteDataSourceImpl(networkService);
});
