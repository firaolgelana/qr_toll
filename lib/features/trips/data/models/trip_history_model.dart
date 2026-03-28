import '../../domain/entities/trip_history_entity.dart';

class TripHistoryModel extends TripHistoryEntity {
  const TripHistoryModel({
    required super.id,
    required super.entryGateName,
    super.exitGateName,
    required super.entryTime,
    super.exitTime,
    super.tollFee,
    required super.status,
  });

  factory TripHistoryModel.fromJson(Map<String, dynamic> json) {
    return TripHistoryModel(
      id: json['id'],
      // Extracting gate_name from the joined 'toll_gates' table
      entryGateName: json['entry_gate'] != null 
          ? json['entry_gate']['gate_name'] 
          : 'Unknown Gate',
      exitGateName: json['exit_gate'] != null 
          ? json['exit_gate']['gate_name'] 
          : null,
      entryTime: DateTime.parse(json['entry_time']),
      exitTime: json['exit_time'] != null 
          ? DateTime.parse(json['exit_time']) 
          : null,
      tollFee: json['toll_fee'] != null 
          ? (json['toll_fee'] as num).toDouble() 
          : null,
      status: json['status'] ?? 'active',
    );
  }
}