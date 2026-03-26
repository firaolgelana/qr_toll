import 'package:equatable/equatable.dart';

class WalletEntity extends Equatable {
  final String id;
  final String userId;
  final double balance;
  final DateTime updatedAt;

  const WalletEntity({
    required this.id,
    required this.userId,
    required this.balance,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, userId, balance, updatedAt];
}