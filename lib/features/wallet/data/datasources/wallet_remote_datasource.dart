import 'package:qr_toll/features/wallet/data/models/recipient_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/wallet_model.dart';
import '../models/transaction_model.dart';

abstract class WalletRemoteDataSource {
  Future<WalletModel> getWallet();
  Future<List<TransactionModel>> getTransactions(String walletId);
  Future<WalletModel> topUpWallet(double amount);
  Future<RecipientModel> verifyRecipient(String email);
  Future<String> transferMoney(String recipientId, double amount);
}

class WalletRemoteDataSourceImpl implements WalletRemoteDataSource {
  final SupabaseClient supabaseClient;
  WalletRemoteDataSourceImpl(this.supabaseClient);

  String get _currentUserId => supabaseClient.auth.currentUser!.id;

  @override
  Future<WalletModel> getWallet() async {
    try {
      final response = await supabaseClient
          .from('wallets')
          .select()
          .eq('user_id', _currentUserId)
          .single();
      return WalletModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<List<TransactionModel>> getTransactions(String walletId) async {
    try {
      final response = await supabaseClient
          .from('transactions')
          .select()
          .eq('wallet_id', walletId)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => TransactionModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<WalletModel> topUpWallet(double amount) async {
    try {
      // 1. Get the current wallet first
      final wallet = await getWallet();

      // 2. Perform Top-up and create Transaction record
      // In a real app, use a Supabase RPC function for security.
      // For this project, we update directly.
      final newBalance = wallet.balance + amount;

      final updatedWallet = await supabaseClient
          .from('wallets')
          .update({'balance': newBalance})
          .eq('id', wallet.id)
          .select()
          .single();

      // 3. Log the transaction
      await supabaseClient.from('transactions').insert({
        'wallet_id': wallet.id,
        'amount': amount,
        'transaction_type': 'wallet_topup',
      });

      return WalletModel.fromJson(updatedWallet);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<RecipientModel> verifyRecipient(String email) async {
    try {
      final response = await supabaseClient.rpc(
        'get_recipient_by_email',
        params: {'p_email': email},
      );

      // If the RPC returns null or an empty list, throw a clean exception
      if (response == null || (response is List && response.isEmpty)) {
        throw Exception("No user found with this email address.");
      }

      final data = (response as List).first;
      return RecipientModel(id: data['user_id'], fullName: data['full_name']);
    } catch (e) {
      // Re-throw the exact error message so the UI can display it
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<String> transferMoney(String recipientId, double amount) async {
    final senderId = supabaseClient.auth.currentUser!.id;

    try {
      final response = await supabaseClient.rpc(
        'transfer_funds',
        params: {
          'p_sender_id': senderId,
          'p_recipient_id': recipientId,
          'p_amount': amount,
        },
      );
      return response.toString();
    } catch (e) {
      throw Exception('Transfer failed: $e');
    }
  }
}
