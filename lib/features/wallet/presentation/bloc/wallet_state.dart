import 'package:equatable/equatable.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/entities/transaction_entity.dart';
// 🔥 IMPORT YOUR NEW RECIPIENT ENTITY HERE
import '../../domain/entities/recipient_entity.dart'; 

abstract class WalletState extends Equatable {
  const WalletState();

  @override
  List<Object?> get props =>[];
}

class WalletInitial extends WalletState {}

class WalletLoading extends WalletState {}

class WalletLoaded extends WalletState {
  final WalletEntity wallet;
  final List<TransactionEntity> transactions;

  const WalletLoaded({required this.wallet, required this.transactions});

  @override
  List<Object?> get props => [wallet, transactions];
}

class WalletError extends WalletState {
  final String message;
  const WalletError(this.message);

  @override
  List<Object?> get props => [message];
}

// Special state to show a success message after top-up
class WalletTopUpSuccess extends WalletState {
  final String message;
  const WalletTopUpSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

// ==========================================
// 🔥 NEW: TRANSFER STATES
// ==========================================

class WalletTransferLoading extends WalletState {}

class WalletRecipientVerified extends WalletState {
  final RecipientEntity recipient;
  
  const WalletRecipientVerified(this.recipient);

  @override
  List<Object?> get props => [recipient];
}

class WalletTransferSuccess extends WalletState {
  final String message;
  
  const WalletTransferSuccess(this.message);

  @override
  List<Object?> get props => [message];
}