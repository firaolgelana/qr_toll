import 'package:dartz/dartz.dart';
import 'package:qr_toll/features/wallet/domain/entities/recipient_entity.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/entities/wallet_entity.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/wallet_remote_datasource.dart';

class WalletRepositoryImpl implements WalletRepository {
  final WalletRemoteDataSource remoteDataSource;
  WalletRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, WalletEntity>> getWallet() async {
    try {
      final wallet = await remoteDataSource.getWallet();
      return Right(wallet);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, List<TransactionEntity>>> getTransactions() async {
    try {
      // We first need the wallet ID
      final wallet = await remoteDataSource.getWallet();
      final transactions = await remoteDataSource.getTransactions(wallet.id);
      return Right(transactions);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, WalletEntity>> topUpWallet(double amount) async {
    try {
      final wallet = await remoteDataSource.topUpWallet(amount);
      return Right(wallet);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, RecipientEntity>> verifyRecipient(String email) async {
    try {
      final recipient = await remoteDataSource.verifyRecipient(email);
      return Right(recipient);
    } catch (e) {
      // 🔥 THIS CATCHES THE ERROR AND SAFELY SENDS IT TO THE BLOC!
      // Using .replaceAll to make the error message cleaner for the user
      return Left(
        ServerFailure(message: e.toString().replaceAll('Exception: ', '')),
      );
    }
  }

  @override
  Future<Either<Failure, String>> transferMoney(
    String recipientId,
    double amount,
  ) async {
    try {
      final successMessage = await remoteDataSource.transferMoney(
        recipientId,
        amount,
      );
      return Right(successMessage);
    } catch (e) {
      // 🔥 SAFELY CATCHES TRANSFER ERRORS (LIKE INSUFFICIENT BALANCE)
      return Left(
        ServerFailure(message: e.toString().replaceAll('Exception: ', '')),
      );
    }
  }
}
