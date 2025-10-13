import '../../domain/entities/portfolio.dart';

abstract class PortfolioRemoteDataSource {
  Future<Portfolio> getPortfolio();
  Future<Portfolio> updatePortfolioBalance(double newBalance);
  Future<List<Transaction>> getTransactionHistory();
  Future<Transaction> addTransaction(Transaction transaction);
  Future<List<Holding>> getHoldings();
  Future<Holding> addHolding(Holding holding);
  Future<Holding> updateHolding(Holding holding);
  Future<void> removeHolding(String symbol);
}

abstract class PortfolioLocalDataSource {
  Future<Portfolio?> getCachedPortfolio();
  Future<void> cachePortfolio(Portfolio portfolio);
  Future<List<Transaction>?> getCachedTransactions();
  Future<void> cacheTransactions(List<Transaction> transactions);
}
