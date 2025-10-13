import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/portfolio.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../../data/repositories/portfolio_repository_impl.dart';
import '../../data/datasources/portfolio_remote_data_source.dart';
import '../../data/datasources/portfolio_data_source.dart';
import '../../../../core/network/network_service.dart';

// Data source provider
final portfolioRemoteDataSourceProvider = Provider<PortfolioRemoteDataSource>((
  ref,
) {
  final networkService = ref.read(networkServiceProvider);
  return PortfolioRemoteDataSourceImpl(networkService);
});

// Portfolio repository provider
final portfolioRepositoryProvider = Provider<PortfolioRepository>((ref) {
  final remoteDataSource = ref.read(portfolioRemoteDataSourceProvider);
  return PortfolioRepositoryImpl(remoteDataSource: remoteDataSource);
});

// Portfolio state provider
final portfolioProvider = FutureProvider<Portfolio>((ref) async {
  final repository = ref.read(portfolioRepositoryProvider);
  return repository.getPortfolio();
});

// Portfolio balance provider (for quick access)
final portfolioBalanceProvider = Provider<double>((ref) {
  final portfolioAsync = ref.watch(portfolioProvider);
  return portfolioAsync.maybeWhen(
    data: (portfolio) => portfolio.balance,
    orElse: () => 0.0,
  );
});

// Holdings provider
final holdingsProvider = Provider<List<Holding>>((ref) {
  final portfolioAsync = ref.watch(portfolioProvider);
  return portfolioAsync.maybeWhen(
    data: (portfolio) => portfolio.holdings,
    orElse: () => [],
  );
});

// Recent transactions provider
final recentTransactionsProvider = Provider<List<Transaction>>((ref) {
  final portfolioAsync = ref.watch(portfolioProvider);
  return portfolioAsync.maybeWhen(
    data: (portfolio) => portfolio.recentTransactions,
    orElse: () => [],
  );
});

// Portfolio state class for managing loading states
class PortfolioState {
  final Portfolio? portfolio;
  final bool isLoading;
  final String? error;

  const PortfolioState({this.portfolio, this.isLoading = false, this.error});

  PortfolioState copyWith({
    Portfolio? portfolio,
    bool? isLoading,
    String? error,
  }) {
    return PortfolioState(
      portfolio: portfolio ?? this.portfolio,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

// Portfolio controller for managing actions
class PortfolioController {
  final PortfolioRepository _repository;

  PortfolioController(this._repository);

  Future<void> updateBalance(double newBalance) async {
    await _repository.updatePortfolioBalance(newBalance);
  }

  Future<void> addTransaction(Transaction transaction) async {
    await _repository.addTransaction(transaction);
  }

  Future<void> buyStock(String symbol, double amount, double price) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'buy',
      symbol: symbol,
      amount: amount,
      price: price,
      timestamp: DateTime.now(),
      description: 'Bought $symbol',
    );

    await addTransaction(transaction);
  }

  Future<void> sellStock(String symbol, double amount, double price) async {
    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: 'sell',
      symbol: symbol,
      amount: amount,
      price: price,
      timestamp: DateTime.now(),
      description: 'Sold $symbol',
    );

    await addTransaction(transaction);
  }
}

// Portfolio controller provider
final portfolioControllerProvider = Provider<PortfolioController>((ref) {
  final repository = ref.read(portfolioRepositoryProvider);
  return PortfolioController(repository);
});
