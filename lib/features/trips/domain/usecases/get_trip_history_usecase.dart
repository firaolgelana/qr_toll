import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/errors/failure.dart';
import '../entities/trip_history_entity.dart';
import '../repositories/trip_repository.dart';

class GetTripHistoryUseCase extends Equatable{
  final TripRepository repository;
  const GetTripHistoryUseCase(this.repository);
  Future<Either<Failure, List<TripHistoryEntity>>> call() async {
    return await repository.getTripHistory();
  }
  
  @override
  // TODO: implement props
  List<Object?> get props => [];
}