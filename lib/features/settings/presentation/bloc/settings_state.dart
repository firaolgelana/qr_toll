import 'package:equatable/equatable.dart';
import '../../domain/entities/settings_entity.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final SettingsEntity settings;
  const SettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

// Success states for specific actions to trigger SnackBars/Toasts
class SettingsActionSuccess extends SettingsState {
  final String message;
  const SettingsActionSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

// Special states for navigation
class SettingsLogoutSuccess extends SettingsState {}
class SettingsDeleteSuccess extends SettingsState {}

class SettingsError extends SettingsState {
  final String message;
  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}