import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/wallet/domain/entities/wallet_entity.dart';
import 'package:qr_toll/features/wallet/domain/repositories/wallet_repository.dart';

class GetWalletUseCase extends Equatable{
  final WalletRepository repository;
  const GetWalletUseCase(this.repository);
  Future<Either<Failure, WalletEntity>> call() async {
    return await repository.getWallet();
  }
  
  @override
  // TODO: implement props
  List<Object?> get props => [];
}