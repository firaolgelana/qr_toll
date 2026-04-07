import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import '../entities/recipient_entity.dart';
import '../repositories/wallet_repository.dart';

class VerifyRecipientUseCase {
  final WalletRepository repository;

  VerifyRecipientUseCase(this.repository);

  Future<Either<Failure, RecipientEntity>> call(String email) async {
    // Basic validation before even hitting the database
    if (email.isEmpty || !email.contains('@')) {
      return Left(FormatFailure(message: 'Please enter a valid email address.'));
    }

    return await repository.verifyRecipient(email);
  }
}