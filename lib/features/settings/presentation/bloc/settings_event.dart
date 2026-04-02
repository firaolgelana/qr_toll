import 'package:equatable/equatable.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class FetchSettings extends SettingsEvent {}

class UpdatePasswordEvent extends SettingsEvent {
  final String newPassword;
  const UpdatePasswordEvent(this.newPassword);

  @override
  List<Object?> get props => [newPassword];
}

class UpdateUsernameEvent extends SettingsEvent {
  final String newUsername;
  const UpdateUsernameEvent(this.newUsername);

  @override
  List<Object?> get props => [newUsername];
}

class LogoutRequested extends SettingsEvent {}

class DeleteAccountRequested extends SettingsEvent {}