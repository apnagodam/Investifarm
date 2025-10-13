import '../../domain/entities/portfolio.dart';
import '../../domain/repositories/portfolio_repository.dart';
import '../datasources/portfolio_data_source.dart';

class PortfolioRepositoryImpl implements PortfolioRepository {
  final PortfolioRemoteDataSource _remoteDataSource;
  final PortfolioLocalDataSource? _localDataSource;

  PortfolioRepositoryImpl({
    required PortfolioRemoteDataSource remoteDataSource,
    PortfolioLocalDataSource? localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  @override
  Future<Portfolio> getPortfolio() async {
    try {
      // Try to get data from remote source
      final portfolio = await _remoteDataSource.getPortfolio();

      // Cache the data locally if local data source is available
      await _localDataSource?.cachePortfolio(portfolio);

      return portfolio;
    } catch (e) {
      // If remote fails, try to get cached data
      final cachedPortfolio = await _localDataSource?.getCachedPortfolio();
      if (cachedPortfolio != null) {
        return cachedPortfolio;
      }
      rethrow;
    }
  }

  @override
  Future<Portfolio> updatePortfolioBalance(double newBalance) async {
    try {
      final updatedPortfolio = await _remoteDataSource.updatePortfolioBalance(
        newBalance,
      );
      await _localDataSource?.cachePortfolio(updatedPortfolio);
      return updatedPortfolio;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Transaction>> getTransactionHistory() async {
    try {
      final transactions = await _remoteDataSource.getTransactionHistory();
      await _localDataSource?.cacheTransactions(transactions);
      return transactions;
    } catch (e) {
      final cachedTransactions = await _localDataSource
          ?.getCachedTransactions();
      if (cachedTransactions != null) {
        return cachedTransactions;
      }
      rethrow;
    }
  }

  @override
  Future<Transaction> addTransaction(Transaction transaction) async {
    try {
      return await _remoteDataSource.addTransaction(transaction);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Holding>> getHoldings() async {
    try {
      return await _remoteDataSource.getHoldings();
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Holding> addHolding(Holding holding) async {
    try {
      return await _remoteDataSource.addHolding(holding);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Holding> updateHolding(Holding holding) async {
    try {
      return await _remoteDataSource.updateHolding(holding);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> removeHolding(String symbol) async {
    try {
      await _remoteDataSource.removeHolding(symbol);
    } catch (e) {
      rethrow;
    }
  }
}
