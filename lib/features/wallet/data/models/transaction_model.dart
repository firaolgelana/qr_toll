import '../../domain/entities/transaction_entity.dart';

class TransactionModel extends TransactionEntity {
  const TransactionModel({
    required super.id,
    required super.walletId,
    super.tripId,
    required super.amount,
    required super.type,
    required super.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      walletId: json['wallet_id'],
      tripId: json['trip_id'],
      amount: (json['amount'] as num).toDouble(),
      type: json['transaction_type'] == 'toll_payment'
          ? TransactionType.tollPayment
          : TransactionType.walletTopup,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}