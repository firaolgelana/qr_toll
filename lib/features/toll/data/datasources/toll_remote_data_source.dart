import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/gate_model.dart';
import '../models/toll_receipt_model.dart';

abstract class TollRemoteDataSource {
  Future<void> processEntryScan(GateModel gate);
  Future<TollReceiptModel> processExitScan(GateModel gate);
}

class TollRemoteDataSourceImpl implements TollRemoteDataSource {
  final SupabaseClient supabaseClient;

  TollRemoteDataSourceImpl({required this.supabaseClient});

  @override
  Future<void> processEntryScan(GateModel gate) async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) throw Exception("User not logged in");

    try {
      // We ONLY send the User ID and the Gate ID (UUID).
      // The database automatically finds the name and KM marker!
      await supabaseClient.rpc('process_toll_entry', params: {
        'p_user_id': userId,
        'p_gate_id': gate.stationId, // stationId now holds the UUID from the QR code
      });
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }

  @override
  Future<TollReceiptModel> processExitScan(GateModel gate) async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) throw Exception("User not logged in");

    try {
      // We ONLY send the User ID and the Exit Gate ID (UUID).
      // The database calculates distance, checks vehicle rates, deducts money, and logs the transaction!
      final response = await supabaseClient.rpc('process_toll_exit', params: {
        'p_user_id': userId,
        'p_exit_gate_id': gate.stationId, 
      });

      // Parse the JSON receipt returned directly from Supabase SQL
      return TollReceiptModel.fromJson(response as Map<String, dynamic>);
    } catch (e) {
      throw Exception(e.toString().replaceAll('Exception: ', ''));
    }
  }
}