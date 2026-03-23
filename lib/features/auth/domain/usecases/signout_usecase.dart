import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/auth/domain/repositories/auth_repository.dart';

class SignoutUsecase {
  final AuthRepository repository;
  const SignoutUsecase({required this.repository});
  Future<Either<Failure, void>> call() {
    return repository.signOUt();
  }
}
