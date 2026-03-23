import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/profile/domain/entities/user_profile.dart';
import 'package:qr_toll/features/profile/domain/repositories/profile_repository.dart';

class UpdateProfileUsecase extends Equatable {
  final ProfileRepository repository;
  const UpdateProfileUsecase({required this.repository});
  Future<Either<Failure, UserProfile>> call(UserProfile userProfile) {
    return repository.updateProfile(userProfile);
  }

  @override
  List<Object?> get props => [];
}