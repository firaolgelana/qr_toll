import 'package:dartz/dartz.dart';
import 'package:qr_toll/features/profile/domain/entities/user_profile.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;

  ProfileRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, UserProfile>> getProfile() async {
    try {
      final profileModel = await remoteDataSource.getProfile();
      return Right(profileModel);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, UserProfile>> updateProfile(
    UserProfile userProfile,
  ) async {
    try {
      final fullName = userProfile.fullName ?? '';
      final username = userProfile.username ?? '';
      final vehiclePlate = userProfile.vehiclePlateNumber ?? '';
      final vehicleClass = userProfile.vehicleClass ?? '';
      final profileModel = await remoteDataSource.updateProfile(
        fullName: fullName,
        username: username,
        vehiclePlate: vehiclePlate,
        vehicleClass: vehicleClass,
      );
      return Right(profileModel);
    } on ServerException catch (e) {
      // This catches database errors like "Duplicate Plate Number"
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setCredentials({
    required String username,
    required String password,
  }) async {
    try {
      await remoteDataSource.setCredentials(
        username: username,
        password: password,
      );
      return const Right(null);
    } on ServerException catch (e) {
      // This catches errors like "Password too weak" or "Username taken"
      return Left(ServerFailure(message: e.message));
    } catch (e) {
      return Left(ServerFailure(message: e.toString()));
    }
  }
}
