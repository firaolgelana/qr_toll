import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/profile/domain/entities/user_profile.dart';
import 'package:qr_toll/features/profile/domain/repositories/profile_repository.dart';


class GetProfileUsecase extends Equatable {
  final ProfileRepository repository;
  const GetProfileUsecase({required this.repository});
  Future<Either<Failure, UserProfile>> call() {
    return repository.getProfile();
  }

  @override
  List<Object?> get props => [];
}