import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/features/settings/domain/entities/settings_entity.dart';
import 'package:qr_toll/features/settings/domain/repositories/settings_repository.dart';

class GetSettingsUsecase extends Equatable {
  final SettingsRepository repository;
  const GetSettingsUsecase({required this.repository});
  Future<Either<Failure, SettingsEntity>> call() {
    return repository.getSettings();
  }

  @override
  // TODO: implement props
  List<Object?> get props => throw UnimplementedError();
}
