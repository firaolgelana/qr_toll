import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_wallet_usecase.dart';
import '../../domain/usecases/get_transactions_usecase.dart';
import '../../domain/usecases/top_up_wallet_usecase.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWalletUseCase _getWalletUseCase;
  final GetTransactionsUseCase _getTransactionsUseCase;
  final TopUpWalletUseCase _topUpWalletUseCase;

  WalletBloc({
    required GetWalletUseCase getWalletUseCase,
    required GetTransactionsUseCase getTransactionsUseCase,
    required TopUpWalletUseCase topUpWalletUseCase,
  })  : _getWalletUseCase = getWalletUseCase,
        _getTransactionsUseCase = getTransactionsUseCase,
        _topUpWalletUseCase = topUpWalletUseCase,
        super(WalletInitial()) {
    on<FetchWalletData>(_onFetchWalletData);
    on<TopUpWallet>(_onTopUpWallet);
  }

  Future<void> _onFetchWalletData(
    FetchWalletData event,
    Emitter<WalletState> emit,
  ) async {
    emit(WalletLoading());

    // Call both UseCases
    final walletResult = await _getWalletUseCase();
    final transactionsResult = await _getTransactionsUseCase();

    // We use fold to handle results. 
    // We need both to be successful to emit WalletLoaded.
    walletResult.fold(
      (failure) => emit(WalletError(failure.message)),
      (wallet) {
        transactionsResult.fold(
          (failure) => emit(WalletError(failure.message)),
          (transactions) => emit(WalletLoaded(
            wallet: wallet,
            transactions: transactions,
          )),
        );
      },
    );
  }

  Future<void> _onTopUpWallet(
    TopUpWallet event,
    Emitter<WalletState> emit,
  ) async {
    // We don't necessarily want to show a full-screen loader during top-up 
    // but for simplicity, we use WalletLoading here.
    final result = await _topUpWalletUseCase(event.amount);

    result.fold(
      (failure) => emit(WalletError(failure.message)),
      (updatedWallet) {
        emit(const WalletTopUpSuccess("Wallet topped up successfully!"));
        // Refresh the data to show the new balance and the new transaction record
        add(FetchWalletData());
      },
    );
  }
}