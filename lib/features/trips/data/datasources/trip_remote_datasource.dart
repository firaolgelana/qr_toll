import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/trip_history_model.dart';

abstract class TripRemoteDataSource {
  Future<List<TripHistoryModel>> getTripHistory();
  Future<TripHistoryModel?> getActiveTrip();
}

class TripRemoteDataSourceImpl implements TripRemoteDataSource {
  final SupabaseClient supabaseClient;
  TripRemoteDataSourceImpl(this.supabaseClient);

  // The Join Query String
  // This fetches the trip + the name of the entry gate + the name of the exit gate
  static const _tripQuery = '''
    *,
    entry_gate:toll_gates!entry_gate_id(gate_name),
    exit_gate:toll_gates!exit_gate_id(gate_name)
  ''';

  @override
  Future<List<TripHistoryModel>> getTripHistory() async {
    try {
      final userId = supabaseClient.auth.currentUser!.id;
      
      final response = await supabaseClient
          .from('trips')
          .select(_tripQuery)
          .eq('user_id', userId)
          .order('entry_time', ascending: false);

      return (response as List)
          .map((json) => TripHistoryModel.fromJson(json))
          .toList();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<TripHistoryModel?> getActiveTrip() async {
    try {
      final userId = supabaseClient.auth.currentUser!.id;

      final response = await supabaseClient
          .from('trips')
          .select(_tripQuery)
          .eq('user_id', userId)
          .eq('status', 'active')
          .maybeSingle();

      if (response == null) return null;
      return TripHistoryModel.fromJson(response);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}