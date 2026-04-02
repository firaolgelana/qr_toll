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

    // Call a secure Supabase Database Function to handle entry
    await supabaseClient.rpc('process_toll_entry', params: {
      'p_user_id': userId,
      'p_station_id': gate.stationId,
      'p_station_name': gate.stationName,
      'p_km_marker': gate.kmMarker,
    });
  }

  @override
  Future<TollReceiptModel> processExitScan(GateModel gate) async {
    final userId = supabaseClient.auth.currentUser?.id;
    if (userId == null) throw Exception("User not logged in");

    // Call a secure Supabase Database Function to handle exit, calculate fee, 
    // deduct wallet, trigger IoT, and return the receipt JSON!
    final response = await supabaseClient.rpc('process_toll_exit', params: {
      'p_user_id': userId,
      'p_exit_station_id': gate.stationId,
      'p_exit_station_name': gate.stationName,
      'p_exit_km_marker': gate.kmMarker,
    });

    // Parse the response from Supabase into our Model
    return TollReceiptModel.fromJson(response as Map<String, dynamic>);
  }
}