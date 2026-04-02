import 'package:dartz/dartz.dart';
import 'package:qr_toll/core/errors/failure.dart';
import '../../domain/entities/gate_entity.dart';
import '../../domain/entities/toll_receipt_entity.dart';
import '../../domain/repositories/toll_repository.dart';
import '../datasources/location_local_data_source.dart';
import '../datasources/toll_remote_data_source.dart';
import '../models/gate_model.dart';

class TollRepositoryImpl implements TollRepository {
  final TollRemoteDataSource remoteDataSource;
  final LocationLocalDataSource localDataSource;

  TollRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, bool>> verifyUserLocation(double gateLat, double gateLng) async {
    try {
      final isAtGate = await localDataSource.isUserAtGate(gateLat, gateLng);
      if (isAtGate) {
        return const Right(true);
      } else {
        return Left(LocationFailure(message: 'You are not physically at the toll gate! Please move closer.'));
      }
    } catch (e) {
      return Left(LocationFailure(message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> processEntryScan(GateEntity gate) async {
    try {
      // Map Entity to Model
      final gateModel = GateModel(
        stationId: gate.stationId,
        stationName: gate.stationName,
        gateType: gate.gateType,
        kmMarker: gate.kmMarker,
        lat: gate.lat,
        lng: gate.lng,
      );

      await remoteDataSource.processEntryScan(gateModel);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(message:'Failed to process entry: ${e.toString()}'));
    }
  }

  @override
  Future<Either<Failure, TollReceiptEntity>> processExitScan(GateEntity gate) async {
    try {
      final gateModel = GateModel(
        stationId: gate.stationId,
        stationName: gate.stationName,
        gateType: gate.gateType,
        kmMarker: gate.kmMarker,
        lat: gate.lat,
        lng: gate.lng,
      );

      final receiptModel = await remoteDataSource.processExitScan(gateModel);
      return Right(receiptModel); // Implicitly cast as Entity
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to process exit: ${e.toString()}'));
    }
  }
}