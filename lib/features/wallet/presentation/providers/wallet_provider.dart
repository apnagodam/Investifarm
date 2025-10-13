import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:investifarm/features/auth/presentation/providers/auth_provider.dart';
import 'package:investifarm/features/wallet/domain/entities/HoldSettlementListModel.dart';
import 'package:investifarm/features/wallet/domain/entities/HoldSummaryModel.dart';
import 'package:investifarm/features/wallet/domain/entities/WalletStatementSummaryModel.dart';
import 'package:investifarm/features/wallet/domain/entities/wallet_statement_model.dart';
import 'package:investifarm/features/wallet/domain/entities/wallet_transactions_list_model.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../../data/repositories/wallet_repository_impl.dart';

import '../../../../core/network/network_service.dart';

// Data source provider

// Wallet repository provider
final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepositoryImpl(ref.watch(networkServiceProvider));
});

// Wallet state class for managing loading states
class WalletState {
  final Wallet? wallet;
  final bool isLoading;
  final String? error;

  // SBT Hold Summary related state
  final HoldSummaryModel? sbtHoldSummary;
  final HoldStatementListModel? holdStatementListModel;
  final bool isLoadingSbtHoldSummary;
  final String? sbtHoldSummaryError;

  // Wallet Statement related state
  final WalletTransactionListModel? walletStatement;
  final List<WalletStatementSummaryDatum>? walletStatementSummary;
  final bool isLoadingWalletStatement;
  final String? walletStatementError;

  const WalletState({
    this.wallet,
    this.isLoading = false,
    this.error,
    this.sbtHoldSummary,
    this.holdStatementListModel,
    this.isLoadingSbtHoldSummary = false,
    this.sbtHoldSummaryError,
    this.walletStatement,
    this.walletStatementSummary,
    this.isLoadingWalletStatement = false,
    this.walletStatementError,
  });

  WalletState copyWith({
    Wallet? wallet,
    bool? isLoading,
    String? error,
    HoldSummaryModel? sbtHoldSummary,
    HoldStatementListModel? holdStatementListModel,
    bool? isLoadingSbtHoldSummary,
    String? sbtHoldSummaryError,
    WalletTransactionListModel? walletStatement,
    List<WalletStatementSummaryDatum>? walletStatementSummary,
    bool? isLoadingWalletStatement,
    String? walletStatementError,
  }) {
    return WalletState(
      wallet: wallet ?? this.wallet,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      sbtHoldSummary: sbtHoldSummary ?? this.sbtHoldSummary,
      holdStatementListModel:
          holdStatementListModel ?? this.holdStatementListModel,
      isLoadingSbtHoldSummary:
          isLoadingSbtHoldSummary ?? this.isLoadingSbtHoldSummary,
      sbtHoldSummaryError: sbtHoldSummaryError ?? this.sbtHoldSummaryError,
      walletStatement: walletStatement ?? this.walletStatement,
      walletStatementSummary:
          walletStatementSummary ?? this.walletStatementSummary,
      isLoadingWalletStatement:
          isLoadingWalletStatement ?? this.isLoadingWalletStatement,
      walletStatementError: walletStatementError ?? this.walletStatementError,
    );
  }

  // Helper methods for SBT hold summary
  bool get hasSbtHoldSummary =>
      sbtHoldSummary != null && sbtHoldSummary!.data != null;

  HoldSummaryModel? get getSbtHoldSummary => sbtHoldSummary;

  List<WalletStatementSummaryDatum>? get getWalletStatementSummary =>
      walletStatementSummary;

  HoldStatementListModel? get getHoldStatementListModel =>
      holdStatementListModel;
  // Get hold summary by type (e.g., 'buy', 'sell')
  List<Datum> getHoldSummaryByType() {
    if (!hasSbtHoldSummary) return [];
    return sbtHoldSummary!.data!;
  }

  // Helper methods for wallet statement
  bool get hasWalletStatement =>
      walletStatement != null && walletStatement!.data != null;

  WalletTransactionListModel? get getWalletStatement => walletStatement;

  List<WalletStatementDatum> getWalletStatementTransactions() {
    if (!hasWalletStatement) return [];
    return walletStatement!.data!;
  }

  WalletTransactionListModel? get getStatementSummary => walletStatement;
}

// Wallet notifier for comprehensive state management
class WalletNotifier extends Notifier<WalletState> {
  late final WalletRepository _repository;

  @override
  WalletState build() {
    if (ref.read(authProvider).isAuthenticated) {
      _repository = ref.read(walletRepositoryProvider);
    }

    // Schedule loadSbtHoldSummary to run after the build is complete
    Future.microtask(() => loadSbtHoldSummary('1'));

    return const WalletState();
  }

  Future<HoldStatementListModel> getHoldStatementList(String walletType) async {
    try {
      final holdStatementListModel = await _repository.getHoldSettlement(
        walletType,
      );

      // Update state with successful data
      state = state.copyWith(
        holdStatementListModel: holdStatementListModel,
        isLoadingSbtHoldSummary: false,
        sbtHoldSummaryError: null,
      );

      return holdStatementListModel;
    } catch (e) {
      // Update state with error
      state = state.copyWith(
        isLoadingSbtHoldSummary: false,
        sbtHoldSummaryError: e.toString(),
        holdStatementListModel: null,
      );

      rethrow;
    }
  }

  Future<WalletStatementSummaryModel> getWalletSummary(
    String walletType,
    String fromDate,
    String toDate,
  ) async {
    try {
      final walletStatementSummary = await _repository.getWalletSummary(
        walletType,
        fromDate: fromDate,
        toDate: toDate,
      );

      // Update state with successful data
      state = state.copyWith(
        walletStatementSummary: walletStatementSummary.data,
        isLoadingWalletStatement: false,
        walletStatementError: null,
      );

      return walletStatementSummary;
    } catch (e) {
      // Update state with error
      state = state.copyWith(
        isLoadingWalletStatement: false,
        walletStatementError: e.toString(),
        walletStatementSummary: null,
      );

      rethrow;
    }
  }

  // Load SBT hold summary for specified wallet type
  Future<HoldSummaryModel?> loadSbtHoldSummary(String walletType) async {
    // Set loading state
    state = state.copyWith(
      isLoadingSbtHoldSummary: true,
      sbtHoldSummaryError: null,
    );

    try {
      final holdSummary = await _repository.getHoldSummary(walletType);

      // Update state with successful data
      state = state.copyWith(
        sbtHoldSummary: holdSummary,
        isLoadingSbtHoldSummary: false,
        sbtHoldSummaryError: null,
      );

      return holdSummary;
    } catch (e) {
      // Update state with error
      state = state.copyWith(
        isLoadingSbtHoldSummary: false,
        sbtHoldSummaryError: e.toString(),
        sbtHoldSummary: null,
      );

      return null;
    }
  }

  // Refresh hold summary data
  Future<void> refreshSbtHoldSummary(String walletType) async {
    await loadSbtHoldSummary(walletType);
  }

  Future<Map<String, dynamic>> withdrawMoney(
    String walletType,
    String amount,
  ) async {
    try {
      final response = await _repository.withdrawMoney(walletType, amount);
      return response;
    } catch (e) {
      rethrow;
    }
  }

  // Load wallet statement for specified wallet type
  Future<WalletTransactionListModel?> loadWalletStatement(
    String walletType, {
    String? fromDate,
    String? toDate,
  }) async {
    // Set loading state
    state = state.copyWith(
      isLoadingWalletStatement: true,
      walletStatementError: null,
    );

    try {
      final walletStatement = await _repository.getWalletStatement(
        walletType,
        fromDate: fromDate,
        toDate: toDate,
      );

      // Update state with successful data
      state = state.copyWith(
        walletStatement: walletStatement,
        isLoadingWalletStatement: false,
        walletStatementError: null,
      );

      return walletStatement;
    } catch (e) {
      // Update state with error
      state = state.copyWith(
        isLoadingWalletStatement: false,
        walletStatementError: e.toString(),
        walletStatement: null,
      );

      return null;
    }
  }

  // Refresh wallet statement data
  Future<void> refreshWalletStatement(
    String walletType, {
    String? fromDate,
    String? toDate,
  }) async {
    await loadWalletStatement(walletType, fromDate: fromDate, toDate: toDate);
  }

  // Clear SBT hold summary data
  void clearSbtHoldSummary() {
    state = state.copyWith(
      sbtHoldSummary: null,
      isLoadingSbtHoldSummary: false,
      sbtHoldSummaryError: null,
    );
  }

  // Clear wallet statement data
  void clearWalletStatement() {
    state = state.copyWith(
      walletStatement: null,
      isLoadingWalletStatement: false,
      walletStatementError: null,
    );
  }

  // Load wallet basic info (if needed)
  Future<void> loadWallet() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Add wallet loading logic here if needed
      // final wallet = await _repository.getWallet();
      // state = state.copyWith(wallet: wallet, isLoading: false);

      // For now, just clear loading state
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      rethrow;
    }
  }

  /// Reset all wallet data on logout
  void resetWalletData() {
    state = const WalletState();
    print('✅ Wallet data reset completed');
  }
}

// Wallet state provider
final walletProvider = NotifierProvider<WalletNotifier, WalletState>(
  () => WalletNotifier(),
);

final sbtHoldSummaryProvider = Provider<HoldSummaryModel?>((ref) {
  return ref.watch(walletProvider).sbtHoldSummary;
});

final isSbtHoldSummaryLoadingProvider = Provider<bool>((ref) {
  return ref.watch(walletProvider).isLoadingSbtHoldSummary;
});

// Wallet statement providers
final walletStatementProvider = Provider<WalletTransactionListModel?>((ref) {
  return ref.watch(walletProvider).walletStatement;
});

final isWalletStatementLoadingProvider = Provider<bool>((ref) {
  return ref.watch(walletProvider).isLoadingWalletStatement;
});

final walletStatementErrorProvider = Provider<String?>((ref) {
  return ref.watch(walletProvider).walletStatementError;
});
