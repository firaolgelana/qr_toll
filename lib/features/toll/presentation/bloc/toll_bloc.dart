import 'package:flutter_bloc/flutter_bloc.dart';
import 'toll_event.dart';
import 'toll_state.dart';
import '../../domain/usecases/process_toll_scan_usecase.dart';

class TollBloc extends Bloc<TollEvent, TollState> {
  final ProcessTollScanUseCase processTollScanUseCase;

  TollBloc({required this.processTollScanUseCase}) : super(TollInitial()) {
    
    on<ProcessScanEvent>((event, emit) async {
      emit(TollLoading()); // Show loading spinner

      final result = await processTollScanUseCase(event.qrRawData);

      result.fold(
        (failure) => emit(TollError(failure.message)), // On Failure
        (receipt) {
          if (receipt == null) {
            // It was an entry gate, no receipt generated
            emit(TollEntrySuccess());
          } else {
            // It was an exit gate, receipt generated
            emit(TollExitSuccess(receipt));
          }
        },
      );
    });
  }
}