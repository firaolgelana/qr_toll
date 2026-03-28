import 'package:dartz/dartz.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/trip_history_entity.dart';
import '../../domain/repositories/trip_repository.dart';
import '../datasources/trip_remote_datasource.dart';

class TripRepositoryImpl implements TripRepository {
  final TripRemoteDataSource remoteDataSource;

  TripRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<TripHistoryEntity>>> getTripHistory() async {
    try {
      final trips = await remoteDataSource.getTripHistory();
      return Right(trips);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }

  @override
  Future<Either<Failure, TripHistoryEntity?>> getActiveTrip() async {
    try {
      final trip = await remoteDataSource.getActiveTrip();
      return Right(trip);
    } on ServerException catch (e) {
      return Left(ServerFailure(message: e.message));
    }
  }
}