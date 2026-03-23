import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/auth/domain/entities/user.dart';
import 'package:qr_toll/features/auth/domain/repositories/auth_repository.dart';

class GetCurrentUserUsecase {
  final AuthRepository repository;
  const GetCurrentUserUsecase({required this.repository});
  Future<Either<Failure, User>> call() {
    return repository.getCurrentUser();
  }
}
