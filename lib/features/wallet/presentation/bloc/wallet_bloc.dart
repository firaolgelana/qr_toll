import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_toll/features/wallet/domain/usecases/transfer_money_usecase.dart';
import 'package:qr_toll/features/wallet/domain/usecases/verify_recipient_usecase.dart';
import '../../domain/usecases/get_wallet_usecase.dart';
import '../../domain/usecases/get_transactions_usecase.dart';
import '../../domain/usecases/top_up_wallet_usecase.dart';
import 'wallet_event.dart';
import 'wallet_state.dart';

class WalletBloc extends Bloc<WalletEvent, WalletState> {
  final GetWalletUseCase _getWalletUseCase;
  final GetTransactionsUseCase _getTransactionsUseCase;
  final TopUpWalletUseCase _topUpWalletUseCase;
  final VerifyRecipientUseCase _verifyRecipientUseCase;
  final TransferMoneyUseCase _transferMoneyUseCase;

  WalletBloc({
    required GetWalletUseCase getWalletUseCase,
    required GetTransactionsUseCase getTransactionsUseCase,
    required TopUpWalletUseCase topUpWalletUseCase,
    required VerifyRecipientUseCase verifyRecipientsUseCase,
    required TransferMoneyUseCase transferMoneyUseCase,
  })  : _getWalletUseCase = getWalletUseCase,
        _getTransactionsUseCase = getTransactionsUseCase,
        _topUpWalletUseCase = topUpWalletUseCase,
        _verifyRecipientUseCase = verifyRecipientsUseCase,
        _transferMoneyUseCase = transferMoneyUseCase,
        super(WalletInitial()) {
    
    // Existing Handlers
    on<FetchWalletData>(_onFetchWalletData);
    on<TopUpWallet>(_onTopUpWallet);
    
    // 🔥 NEW: Transfer Handlers
    on<VerifyTransferRecipient>(_onVerifyTransferRecipient);
    on<SubmitTransfer>(_onSubmitTransfer);
  }

  // ==========================================
  // EXISTING METHODS
  // ==========================================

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
    final result = await _topUpWalletUseCase(event.amount);

    result.fold(
      (failure) => emit(WalletError(failure.message)),
      (updatedWallet) {
        emit(const WalletTopUpSuccess("Wallet topped up successfully!"));
        add(FetchWalletData());
      },
    );
  }

  // ==========================================
  // 🔥 NEW: TRANSFER METHODS
  // ==========================================

  Future<void> _onVerifyTransferRecipient(
    VerifyTransferRecipient event,
    Emitter<WalletState> emit,
  ) async {
    emit(WalletTransferLoading()); // Show a loading spinner on UI

    final result = await _verifyRecipientUseCase(event.email);

    result.fold(
      (failure) => emit(WalletError(failure.message)), // Show error if email not found
      (recipient) => emit(WalletRecipientVerified(recipient)), // Show recipient name
    );
  }

  Future<void> _onSubmitTransfer(
    SubmitTransfer event,
    Emitter<WalletState> emit,
  ) async {
    emit(WalletTransferLoading()); // Show a loading spinner on UI

    final result = await _transferMoneyUseCase(event.recipientId, event.amount);

    result.fold(
      (failure) => emit(WalletError(failure.message)), // Show error (e.g., insufficient funds)
      (successMessage) {
        // 1. Show the success state (UI will show dialog/snackbar)
        emit(WalletTransferSuccess(successMessage));
        
        // 2. Fetch the latest wallet data so the new balance appears instantly!
        add(FetchWalletData());
      },
    );
  }
}