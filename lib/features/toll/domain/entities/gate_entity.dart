class GateEntity {
  final String stationId;
  final String stationName;
  final String gateType; // 'entry' or 'exit'
  final int kmMarker;    // Used for distance calculation
  final double lat;      // GPS Latitude for anti-spoofing
  final double lng;      // GPS Longitude for anti-spoofing

  GateEntity({
    required this.stationId,
    required this.stationName,
    required this.gateType,
    required this.kmMarker,
    required this.lat,
    required this.lng,
  });
}