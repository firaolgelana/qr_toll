class TollReceiptEntity {
  final String tripId;
  final String entryStation;
  final String exitStation;
  final double distanceKm;
  final double fee;
  final DateTime exitTime;

  TollReceiptEntity({
    required this.tripId,
    required this.entryStation,
    required this.exitStation,
    required this.distanceKm,
    required this.fee,
    required this.exitTime,
  });
}