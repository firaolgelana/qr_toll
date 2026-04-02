import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/settings/domain/repositories/settings_repository.dart';

class LogoutUsecase extends Equatable {
  final SettingsRepository repository;
  const LogoutUsecase({required this.repository});
  Future<Either<Failure, void>> call() {
    return repository.logout();
  }

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
