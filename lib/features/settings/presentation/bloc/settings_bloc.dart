import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_toll/features/settings/domain/usecases/change_password_usecase.dart';
import 'package:qr_toll/features/settings/domain/usecases/change_username_usecase.dart';
import 'package:qr_toll/features/settings/domain/usecases/get_settings_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/delete_account_usecase.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final GetSettingsUsecase _getSettingsUseCase;
  final UpdatePasswordUseCase _updatePasswordUseCase;
  final ChangeUsernameUsecase _updateUsernameUseCase;
  final LogoutUsecase _logoutUseCase;
  final DeleteAccountUsecase _deleteAccountUseCase;

  SettingsBloc({
    required GetSettingsUsecase getSettingsUseCase,
    required UpdatePasswordUseCase updatePasswordUseCase,
    required ChangeUsernameUsecase updateUsernameUseCase,
    required LogoutUsecase logoutUseCase,
    required DeleteAccountUsecase deleteAccountUseCase,
  })  : _getSettingsUseCase = getSettingsUseCase,
        _updatePasswordUseCase = updatePasswordUseCase,
        _updateUsernameUseCase = updateUsernameUseCase,
        _logoutUseCase = logoutUseCase,
        _deleteAccountUseCase = deleteAccountUseCase,
        super(SettingsInitial()) {
    
    on<FetchSettings>(_onFetchSettings);
    on<UpdatePasswordEvent>(_onUpdatePassword);
    on<UpdateUsernameEvent>(_onUpdateUsername);
    on<LogoutRequested>(_onLogout);
    on<DeleteAccountRequested>(_onDeleteAccount);
  }

  Future<void> _onFetchSettings(FetchSettings event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    final result = await _getSettingsUseCase();
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (settings) => emit(SettingsLoaded(settings)),
    );
  }

  Future<void> _onUpdatePassword(UpdatePasswordEvent event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    final result = await _updatePasswordUseCase(event.newPassword);
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (_) => emit(const SettingsActionSuccess("Password updated successfully!")),
    );
  }

  Future<void> _onUpdateUsername(UpdateUsernameEvent event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    final result = await _updateUsernameUseCase(event.newUsername);
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (_) {
        emit(const SettingsActionSuccess("Username updated successfully!"));
        add(FetchSettings()); // Refresh settings to update the UI
      },
    );
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    final result = await _logoutUseCase();
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (_) => emit(SettingsLogoutSuccess()),
    );
  }

  Future<void> _onDeleteAccount(DeleteAccountRequested event, Emitter<SettingsState> emit) async {
    emit(SettingsLoading());
    final result = await _deleteAccountUseCase();
    result.fold(
      (failure) => emit(SettingsError(failure.message)),
      (_) => emit(SettingsDeleteSuccess()),
    );
  }
}