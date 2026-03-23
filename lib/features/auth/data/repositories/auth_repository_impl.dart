import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import 'package:qr_toll/core/network/network_info.dart';
import 'package:qr_toll/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:qr_toll/features/auth/domain/entities/user.dart';
import 'package:qr_toll/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDatasource remoteDatasource;
  final NetworkInfo networkInfo;

  AuthRepositoryImpl({
    required this.remoteDatasource,
    required this.networkInfo,
  });

  // ================= SIGN UP =================
  @override
  Future<Either<Failure, User>> singUpUser(User user) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDatasource.signUpUser(user);
        return Right(result);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No Internet Connection'));
    }
  }

  // ================= SIGN IN =================
  @override
  Future<Either<Failure, User>> signInWithEmailPassword({required String email, required String password}) async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDatasource.signInWithEmailPassword(email: email, password: password);
        return Right(result);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No Internet Connection'));
    }
  }

  // ================= GOOGLE SIGN IN =================
  @override
  Future<Either<Failure, User>> singInWithGoogle() async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDatasource.signInWithGoogle();
        return Right(result);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No Internet Connection'));
    }
  }

  // ================= PHONE SIGN IN =================
  @override
  Future<Either<Failure, User>> singInWithPhone() async {
    if (await networkInfo.isConnected) {
      try {
        final result = await remoteDatasource.signInWithPhone();
        return Right(result);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No Internet Connection'));
    }
  }

  // ================= SIGN OUT =================
  @override
  Future<Either<Failure, void>> signOUt() async {
    if (await networkInfo.isConnected) {
      try {
        await remoteDatasource.signOut();
        return const Right(null);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No Internet Connection'));
    }
  }

  @override
  Future<Either<Failure, User>> verifyOtp({
    required String email,
    required String otp,
  }) async {
    if (await networkInfo.isConnected) {
      try {
        final user = await remoteDatasource.verifyOtp(
          email: email,
          otp: otp,
        );
        return Right(user);
      } catch (e) {
        return Left(Failure(message: e.toString()));
      }
    } else {
      return const Left(NetworkFailure(message: 'No Internet connection'));
    }
  }

  @override
  Future<Either<Failure, User>> getCurrentUser() async {
    try {
      final user = await remoteDatasource.getCurrentUser();
      if (user == null) {
        return const Left(Failure(message: 'No authenticated user'));
      }
      return Right(user);
    } catch (e) {
      return Left(Failure(message: e.toString()));
    }
  }

}
