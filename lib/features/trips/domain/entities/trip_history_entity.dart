import 'package:equatable/equatable.dart';

class TripHistoryEntity extends Equatable {
  final String id;
  final String entryGateName;
  final String? exitGateName; // Null if trip is still 'active'
  final DateTime entryTime;
  final DateTime? exitTime;
  final double? tollFee;
  final double? distance;
  final String status; // 'active', 'completed', 'cancelled'

  const TripHistoryEntity({
    required this.id,
    required this.entryGateName,
    this.exitGateName,
    required this.entryTime,
    this.exitTime,
    this.tollFee,
    this.distance,
    required this.status,
  });

  @override
  List<Object?> get props => [
        id,
        entryGateName,
        exitGateName,
        entryTime,
        exitTime,
        tollFee,
        distance,
        status,
      ];
}