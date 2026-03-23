import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/profile/domain/repositories/profile_repository.dart';

class SetCredentialsUseCase extends Equatable {
  final ProfileRepository repository;
  const SetCredentialsUseCase({required this.repository});
  Future<Either<Failure, void>> call(String username, String password) {
    return repository.setCredentials(username: username, password: password);
  }

  @override
  List<Object?> get props => [];
}