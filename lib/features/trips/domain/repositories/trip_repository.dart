import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/trip_history_entity.dart';

abstract class TripRepository {
  // Fetches all trips for the current logged-in user
  Future<Either<Failure, List<TripHistoryEntity>>> getTripHistory();

  // Fetches only the currently active trip (if any)
  Future<Either<Failure, TripHistoryEntity?>> getActiveTrip();
}