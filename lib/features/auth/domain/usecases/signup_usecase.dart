import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/auth/domain/entities/user.dart';
import 'package:qr_toll/features/auth/domain/repositories/auth_repository.dart';

class SignupUsecase {
  final AuthRepository repository;
  SignupUsecase({required this.repository});
  Future<Either<Failure, User>> call(User user) {
    return repository.singUpUser(user);
  }
}
