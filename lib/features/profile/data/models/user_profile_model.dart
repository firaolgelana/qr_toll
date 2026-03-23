
import 'package:qr_toll/features/profile/domain/entities/user_profile.dart';

class ProfileModel extends UserProfile {
  const ProfileModel({
    required super.id,
    super.username,
    required super.fullName,
    super.vehiclePlateNumber,
    super.vehicleClass,
    required super.createdAt,
  });

  // Convert Supabase Map to Model
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'],
      username: json['username'],
      fullName: json['full_name'] ?? 'Unknown User',
      vehiclePlateNumber: json['vehicle_plate_number'],
      vehicleClass: json['vehicle_class'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  // Convert Model to Map for Updates
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'full_name': fullName,
      'vehicle_plate_number': vehiclePlateNumber,
      'vehicle_class': vehicleClass,
    };
  }
}