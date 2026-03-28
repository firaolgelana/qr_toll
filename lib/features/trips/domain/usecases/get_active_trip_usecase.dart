import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../entities/trip_history_entity.dart';
import '../repositories/trip_repository.dart';

class GetActiveTripUseCase extends Equatable{
  final TripRepository repository;
  const GetActiveTripUseCase(this.repository);
  Future<Either<Failure, TripHistoryEntity?>> call() async {
    return await repository.getActiveTrip();
  }
  
  @override
  // TODO: implement props
  List<Object?> get props => [];
}