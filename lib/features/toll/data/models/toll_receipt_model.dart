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
      tripId: json['trip_id'],
      entryStation: json['entry_station'],
      exitStation: json['exit_station'],
      distanceKm: (json['distance_km'] as num).toDouble(),
      fee: (json['fee'] as num).toDouble(),
      exitTime: DateTime.parse(json['exit_time']),
    );
  }
}