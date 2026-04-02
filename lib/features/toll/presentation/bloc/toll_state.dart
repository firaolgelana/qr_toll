import '../../domain/entities/toll_receipt_entity.dart';

abstract class TollState {}

class TollInitial extends TollState {}

class TollLoading extends TollState {}

class TollEntrySuccess extends TollState {}

class TollExitSuccess extends TollState {
  final TollReceiptEntity receipt;
  TollExitSuccess(this.receipt);
}

class TollError extends TollState {
  final String message;
  TollError(this.message);
}