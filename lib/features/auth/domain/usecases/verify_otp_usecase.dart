import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/auth/domain/entities/user.dart';
import 'package:qr_toll/features/auth/domain/repositories/auth_repository.dart';

class VerifyOtpUsecase {
  final AuthRepository repository;
  VerifyOtpUsecase({required this.repository});
  Future<Either<Failure, User>> call({required String email, required String otp}) {
    return repository.verifyOtp(email: email, otp: otp);
  }
}
