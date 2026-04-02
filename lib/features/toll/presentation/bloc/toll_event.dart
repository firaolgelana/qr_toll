abstract class TollEvent {}

class ProcessScanEvent extends TollEvent {
  final String qrRawData;
  ProcessScanEvent(this.qrRawData);
}