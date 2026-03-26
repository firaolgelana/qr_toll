import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/wallet/domain/entities/transaction_entity.dart';
import 'package:qr_toll/features/wallet/domain/repositories/wallet_repository.dart';

class GetTransactionsUseCase extends Equatable {
  final WalletRepository repository;
  const GetTransactionsUseCase(this.repository);
  Future<Either<Failure, List<TransactionEntity>>> call() async {
    return await repository.getTransactions();
  }
  
  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}