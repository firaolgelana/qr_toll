import 'package:dartz/dartz.dart';
import 'package:qr_toll/features/wallet/domain/entities/recipient_entity.dart';
import '../../../../core/errors/failure.dart';
import '../entities/wallet_entity.dart';
import '../entities/transaction_entity.dart';

abstract class WalletRepository {
  // Fetch current user's wallet
  Future<Either<Failure, WalletEntity>> getWallet();

  // Fetch all transactions (History)
  Future<Either<Failure, List<TransactionEntity>>> getTransactions();

  // Add money to wallet
  Future<Either<Failure, WalletEntity>> topUpWallet(double amount);
  Future<Either<Failure, RecipientEntity>> verifyRecipient(String email);
  Future<Either<Failure, String>> transferMoney(
    String recipientId,
    double amount,
  );
}
