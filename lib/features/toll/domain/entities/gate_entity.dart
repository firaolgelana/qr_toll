class GateEntity {
  final String stationId; // This is the UUID
  final String gateType;  // 'entry' or 'exit'
  final double lat;
  final double lng;

  GateEntity({
    required this.stationId,
    required this.gateType,
    required this.lat,
    required this.lng,
  });
}