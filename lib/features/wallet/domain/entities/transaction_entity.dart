import 'package:equatable/equatable.dart';

enum TransactionType { tollPayment, walletTopup }

class TransactionEntity extends Equatable {
  final String id;
  final String walletId;
  final String? tripId; // Nullable because top-ups aren't linked to trips
  final double amount;
  final TransactionType type;
  final DateTime createdAt;

  const TransactionEntity({
    required this.id,
    required this.walletId,
    this.tripId,
    required this.amount,
    required this.type,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, walletId, tripId, amount, type, createdAt];
}