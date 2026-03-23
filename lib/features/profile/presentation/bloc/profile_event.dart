import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class FetchProfile extends ProfileEvent {}

class UpdateProfile extends ProfileEvent {
  final String? fullName;
  final String? vehiclePlate;
  final String? vehicleClass;

  const UpdateProfile({this.fullName, this.vehiclePlate, this.vehicleClass});

  @override
  List<Object?> get props => [fullName, vehiclePlate, vehicleClass];
}

class SetProfileCredentials extends ProfileEvent {
  final String username;
  final String password;

  const SetProfileCredentials({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];
}