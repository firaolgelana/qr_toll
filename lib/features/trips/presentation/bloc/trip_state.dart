import 'package:equatable/equatable.dart';
import '../../domain/entities/trip_history_entity.dart';

abstract class TripState extends Equatable {
  const TripState();

  @override
  List<Object?> get props => [];
}

class TripInitial extends TripState {}

class TripLoading extends TripState {}

// State for the History Page
class TripHistoryLoaded extends TripState {
  final List<TripHistoryEntity> trips;
  const TripHistoryLoaded(this.trips);

  @override
  List<Object?> get props => [trips];
}

// State for the Dashboard
class ActiveTripLoaded extends TripState {
  final TripHistoryEntity? activeTrip;
  const ActiveTripLoaded(this.activeTrip);

  @override
  List<Object?> get props => [activeTrip];
}

class TripError extends TripState {
  final String message;
  const TripError(this.message);

  @override
  List<Object?> get props => [message];
}