import 'package:equatable/equatable.dart';
import '../../domain/entities/trip_history_entity.dart';

class TripState extends Equatable {
  final List<TripHistoryEntity> history;
  final TripHistoryEntity? activeTrip;
  final bool isLoading;
  final String? errorMessage;

  const TripState({
    this.history = const [],
    this.activeTrip,
    this.isLoading = false,
    this.errorMessage,
  });

  // This is the magic method that allows us to update only one part of the state
  TripState copyWith({
    List<TripHistoryEntity>? history,
    TripHistoryEntity? activeTrip,
    bool? isLoading,
    String? errorMessage,
  }) {
    return TripState(
      history: history ?? this.history,
      activeTrip: activeTrip ?? this.activeTrip,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [history, activeTrip, isLoading, errorMessage];
}