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
        super(TripInitial()) {
    
    on<FetchTripHistory>(_onFetchTripHistory);
    on<FetchActiveTrip>(_onFetchActiveTrip);
  }

  Future<void> _onFetchTripHistory(
    FetchTripHistory event, 
    Emitter<TripState> emit
  ) async {
    emit(TripLoading());
    final result = await _getTripHistoryUseCase();

    result.fold(
      (failure) => emit(TripError(failure.message)),
      (trips) => emit(TripHistoryLoaded(trips)),
    );
  }

  Future<void> _onFetchActiveTrip(
    FetchActiveTrip event, 
    Emitter<TripState> emit
  ) async {
    // We don't always want a full-screen loader for background checks
    final result = await _getActiveTripUseCase();

    result.fold(
      (failure) => emit(TripError(failure.message)),
      (activeTrip) => emit(ActiveTripLoaded(activeTrip)),
    );
  }
}