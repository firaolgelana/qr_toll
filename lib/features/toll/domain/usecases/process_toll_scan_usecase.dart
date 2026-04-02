import 'dart:convert';
import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import '../entities/gate_entity.dart';
import '../entities/toll_receipt_entity.dart';
import '../repositories/toll_repository.dart';

class ProcessTollScanUseCase {
  final TollRepository repository;

  ProcessTollScanUseCase(this.repository);

  /// Takes the raw string from the QR Scanner.
  /// Returns a[TollReceiptEntity] if it was an EXIT gate.
  /// Returns [null] if it was an ENTRY gate (no receipt generated yet).
  Future<Either<Failure, TollReceiptEntity?>> call(String qrRawData) async {
    try {
      // 1. Decode the JSON from the QR Code
      final Map<String, dynamic> qrJson = jsonDecode(qrRawData);
      
      final gate = GateEntity(
        stationId: qrJson['station_id'],
        stationName: qrJson['station_name'],
        gateType: qrJson['gate_type'],
        kmMarker: qrJson['km_marker'],
        lat: (qrJson['lat'] as num).toDouble(),
        lng: (qrJson['lng'] as num).toDouble(),
      );

      // 2. Anti-Spoofing: Verify the user is physically at the gate
      final locationCheck = await repository.verifyUserLocation(gate.lat, gate.lng);
      
      // If location verification failed, stop the process and return the failure
      if (locationCheck.isLeft()) {
        return Left(locationCheck.fold((l) => l, (r) => ServerFailure(message: 'Location mismatch')));
      }

      // 3. Business Logic: Route to Entry or Exit process
      if (gate.gateType == 'entry') {
        // Handle Entry
        final entryResult = await repository.processEntryScan(gate);
        return entryResult.fold(
          (failure) => Left(failure),
          (_) => const Right(null), // Entry is successful, but returns no receipt
        );

      } else if (gate.gateType == 'exit') {
        // Handle Exit
        final exitResult = await repository.processExitScan(gate);
        return exitResult.fold(
          (failure) => Left(failure),
          (receipt) => Right(receipt), // Return the receipt to show on the UI
        );

      } else {
        // Unknown gate type
        return Left(FormatFailure(message: 'Invalid gate type in QR code.'));
      }

    } catch (e) {
      // If jsonDecode fails, it means they scanned an invalid QR code
      return Left(FormatFailure(message: 'Invalid QR Code format. Please scan a valid Toll Gate QR.'));
    }
  }
}