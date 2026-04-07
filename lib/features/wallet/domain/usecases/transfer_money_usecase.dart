import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import '../repositories/wallet_repository.dart';

class TransferMoneyUseCase {
  final WalletRepository repository;

  TransferMoneyUseCase(this.repository);

  Future<Either<Failure, String>> call(String recipientId, double amount) async {
    // Basic business logic validation
    if (amount <= 0) {
      return Left(FormatFailure(message: 'Amount must be greater than zero.'));
    }
    
    if (recipientId.isEmpty) {
      return Left(FormatFailure(message: 'Invalid recipient ID.'));
    }

    return await repository.transferMoney(recipientId, amount);
  }
}