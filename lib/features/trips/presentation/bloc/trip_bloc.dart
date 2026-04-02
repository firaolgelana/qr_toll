import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_trip_history_usecase.dart';
import '../../domain/usecases/get_active_trip_usecase.dart';
import 'trip_event.dart';
import 'trip_state.dart';

class TripBloc extends Bloc<TripEvent, TripState> {
  final GetTripHistoryUseCase _getTripHistoryUseCase;
  final GetActiveTripUseCase _getActiveTripUseCase;

  TripBloc({
    required GetTripHistoryUseCase getTripHistoryUseCase,
    required GetActiveTripUseCase getActiveTripUseCase,
  })  : _getTripHistoryUseCase = getTripHistoryUseCase,
        _getActiveTripUseCase = getActiveTripUseCase,
        super(const TripState()) { // Initialize with empty state
    
    on<FetchTripHistory>(_onFetchTripHistory);
    on<FetchActiveTrip>(_onFetchActiveTrip);
  }

  Future<void> _onFetchTripHistory(
    FetchTripHistory event, 
    Emitter<TripState> emit
  ) async {
    emit(state.copyWith(isLoading: true));
    
    final result = await _getTripHistoryUseCase();

    result.fold(
      (failure) => emit(state.copyWith(isLoading: false, errorMessage: failure.message)),
      (trips) => emit(state.copyWith(
        history: trips, 
        isLoading: false, 
        errorMessage: null,
      )),
    );
  }

  Future<void> _onFetchActiveTrip(
    FetchActiveTrip event, 
    Emitter<TripState> emit
  ) async {
    // We don't necessarily want to set isLoading to true here 
    // to avoid flickering the history list
    final result = await _getActiveTripUseCase();

    result.fold(
      (failure) => emit(state.copyWith(errorMessage: failure.message)),
      (activeTrip) => emit(state.copyWith(
        activeTrip: activeTrip, 
        errorMessage: null,
      )),
    );
  }
}