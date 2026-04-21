import '../../domain/entities/toll_receipt_entity.dart';

class TollReceiptModel extends TollReceiptEntity {
  TollReceiptModel({
    required super.tripId,
    required super.entryStation,
    required super.exitStation,
    required super.distanceKm,
    required super.fee,
    required super.exitTime,
  });

factory TollReceiptModel.fromJson(Map<String, dynamic> json) {
    return TollReceiptModel(
      tripId: json['trip_id'] ?? '',
      entryStation: json['entry_station'] ?? 'Unknown Station',
      exitStation: json['exit_station'] ?? 'Unknown Station',
      distanceKm: (json['distance_km'] as num?)?.toDouble() ?? 0.0,
      fee: (json['fee'] as num?)?.toDouble() ?? 0.0,
      // If exit_time is null, use the current time instead of crashing!
      exitTime: json['exit_time'] != null 
          ? DateTime.parse(json['exit_time']) 
          : DateTime.now(),
    );
  }
}