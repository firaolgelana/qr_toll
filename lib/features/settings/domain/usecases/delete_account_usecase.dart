import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/settings/domain/repositories/settings_repository.dart';

class DeleteAccountUsecase extends Equatable {
  final SettingsRepository repository;
  const DeleteAccountUsecase({required this.repository});
  Future<Either<Failure, void>> call() {
    return repository.deleteAccount();
  }

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
