import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String id;
  final String? username;
  final String? fullName;
  final String? vehiclePlateNumber;
  final String? vehicleClass; // e.g., 'Class 1', 'Class 2'
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    this.username,
    required this.fullName,
    this.vehiclePlateNumber,
    this.vehicleClass,
    required this.createdAt,
  });

  // Helper to check if the user has completed their profile setup
  bool get isVehicleInfoComplete => 
      vehiclePlateNumber != null && vehicleClass != null && vehiclePlateNumber!.isNotEmpty;

  @override
  List<Object?> get props => [
        id,
        username,
        fullName,
        vehiclePlateNumber,
        vehicleClass,
        createdAt,
      ];
}