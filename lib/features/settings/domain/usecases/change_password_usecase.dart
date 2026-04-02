import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/settings/domain/repositories/settings_repository.dart';

class UpdatePasswordUseCase extends Equatable {
  final SettingsRepository repository;
  const UpdatePasswordUseCase(this.repository);

  Future<Either<Failure, void>> call(String newPassword) async {
    return await repository.updatePassword(newPassword);
  }
  
  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}