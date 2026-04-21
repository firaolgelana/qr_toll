import '../../domain/entities/gate_entity.dart';

class GateModel extends GateEntity {
  GateModel({
    required super.stationId,
    required super.gateType,
    required super.lat,
    required super.lng,
  });

  factory GateModel.fromJson(Map<String, dynamic> json) {
    return GateModel(
      stationId: json['station_id'],
      gateType: json['gate_type'],
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }

}