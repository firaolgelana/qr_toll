import '../../domain/entities/gate_entity.dart';

class GateModel extends GateEntity {
  GateModel({
    required super.stationId,
    required super.stationName,
    required super.gateType,
    required super.kmMarker,
    required super.lat,
    required super.lng,
  });

  factory GateModel.fromJson(Map<String, dynamic> json) {
    return GateModel(
      stationId: json['station_id'],
      stationName: json['station_name'],
      gateType: json['gate_type'],
      kmMarker: json['km_marker'],
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
    );
  }
}