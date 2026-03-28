import 'package:equatable/equatable.dart';

abstract class TripEvent extends Equatable {
  const TripEvent();

  @override
  List<Object?> get props => [];
}

// Used on the History Page
class FetchTripHistory extends TripEvent {}

// Used on the Dashboard to check if user is currently traveling
class FetchActiveTrip extends TripEvent {}