import 'package:equatable/equatable.dart';

abstract class WalletEvent extends Equatable {
  const WalletEvent();

  @override
  List<Object?> get props =>[];
}

class FetchWalletData extends WalletEvent {}

class TopUpWallet extends WalletEvent {
  final double amount;
  const TopUpWallet(this.amount);

  @override
  List<Object?> get props =>[amount];
}

// ==========================================
// 🔥 NEW: TRANSFER EVENTS
// ==========================================

class VerifyTransferRecipient extends WalletEvent {
  final String email;
  const VerifyTransferRecipient(this.email);

  @override
  List<Object?> get props => [email];
}

class SubmitTransfer extends WalletEvent {
  final String recipientId;
  final double amount;
  
  const SubmitTransfer({
    required this.recipientId, 
    required this.amount,
  });

  @override
  List<Object?> get props => [recipientId, amount];
}