import 'package:qr_toll/features/wallet/domain/entities/recipient_entity.dart';

class RecipientModel extends RecipientEntity {
  RecipientModel({
    required super.fullName,
    required super.id
  });

  factory RecipientModel.fromJson(Map<String, dynamic> json) {
    return RecipientModel(
      fullName: json['fullName'],
      id: json['id']
    );
  }
}