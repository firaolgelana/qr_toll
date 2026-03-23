import 'package:dartz/dartz.dart';
import 'package:qr_toll/features/profile/domain/entities/user_profile.dart';
import '../../../../core/errors/failure.dart';

abstract class ProfileRepository {
  Future<Either<Failure, UserProfile>> getProfile();
  
  Future<Either<Failure, UserProfile>> updateProfile(UserProfile profile);

  Future<Either<Failure, void>> setCredentials({
    required String username,
    required String password,
  });
}