import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/auth/domain/entities/user.dart';
import 'package:qr_toll/features/auth/domain/repositories/auth_repository.dart';

class SigninUsecase {
  final AuthRepository repository;
  SigninUsecase({required this.repository});
  Future<Either<Failure, User>> call({required String email, required String password}) {
    return repository.signInWithEmailPassword(email: email, password: password);
  }
}
