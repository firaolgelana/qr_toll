import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User>> singUpUser(User user);
  Future<Either<Failure, User>> signInWithEmailPassword({required String email, required String password});
  Future<Either<Failure, void>> signOUt();
  Future<Either<Failure, User>> singInWithGoogle();
  Future<Either<Failure, User>> singInWithPhone();
  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String otp,
  });

  Future<Either<Failure, User>> getCurrentUser();
}
