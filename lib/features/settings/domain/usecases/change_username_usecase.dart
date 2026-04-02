import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/settings/domain/repositories/settings_repository.dart';

class ChangeUsernameUsecase extends Equatable {
  final SettingsRepository repository;
  const ChangeUsernameUsecase({required this.repository});
  Future<Either<Failure, void>> call(String newUsername) {
    return repository.updateUsername(newUsername);
  }

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
