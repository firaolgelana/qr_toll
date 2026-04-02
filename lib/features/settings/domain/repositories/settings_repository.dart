import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/settings_entity.dart';

abstract class SettingsRepository {
  // Fetch current setting status
  Future<Either<Failure, SettingsEntity>> getSettings();

  // Update Account Credentials
  Future<Either<Failure, void>> updatePassword(String newPassword);
  Future<Either<Failure, void>> updateUsername(String newUsername);

  // The Big One: Delete Account
  Future<Either<Failure, void>> deleteAccount();
  Future<Either<Failure, void>> logout();
}