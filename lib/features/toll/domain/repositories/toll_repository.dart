import 'package:dartz/dartz.dart'; // Make sure to run: flutter pub add dartz
import 'package:qr_toll/core/errors/failure.dart';
import '../entities/gate_entity.dart';
import '../entities/toll_receipt_entity.dart';

abstract class TollRepository {
  /// Ensures the user's phone GPS matches the gate's GPS location
  Future<Either<Failure, bool>> verifyUserLocation(double gateLat, double gateLng);

  /// Processes an entry scan (creates active trip, triggers IoT gate)
  Future<Either<Failure, void>> processEntryScan(GateEntity gate);

  /// Processes an exit scan (calculates fee, deducts wallet, triggers IoT gate)
  Future<Either<Failure, TollReceiptEntity>> processExitScan(GateEntity gate);
}