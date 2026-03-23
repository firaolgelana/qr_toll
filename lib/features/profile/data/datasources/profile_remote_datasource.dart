import 'package:qr_toll/features/profile/data/models/user_profile_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';

abstract class ProfileRemoteDataSource {
  Future<ProfileModel> getProfile();
  
  Future<ProfileModel> updateProfile({
    String? fullName,
    String? username,
    String? vehiclePlate,
    String? vehicleClass, 
  });

  Future<void> setCredentials({
    required String username,
    required String password,
  });
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final SupabaseClient supabaseClient;

  ProfileRemoteDataSourceImpl(this.supabaseClient);

  // Helper to get the current user ID
  String get _currentUserId => supabaseClient.auth.currentUser!.id;

  @override
  Future<ProfileModel> getProfile() async {
    try {
      final response = await supabaseClient
          .from('profiles')
          .select()
          .eq('id', _currentUserId)
          .single();

      return ProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<ProfileModel> updateProfile({
    String? fullName,
    String? username,
    String? vehiclePlate,
    String? vehicleClass,
  }) async {
    try {
      final updates = <String, dynamic>{};
      if (fullName != null) updates['full_name'] = fullName;
      if (username != null) updates['username'] = username;
      if (vehiclePlate != null) updates['vehicle_plate_number'] = vehiclePlate;
      if (vehicleClass != null) updates['vehicle_class'] = vehicleClass;

      final response = await supabaseClient
          .from('profiles')
          .update(updates)
          .eq('id', _currentUserId)
          .select()
          .single();

      return ProfileModel.fromJson(response);
    } on PostgrestException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> setCredentials({
    required String username,
    required String password,
  }) async {
    try {
      // 1. Update Password in Supabase Auth
      await supabaseClient.auth.updateUser(
        UserAttributes(password: password),
      );

      // 2. Update Username in Profiles Table
      await supabaseClient
          .from('profiles')
          .update({'username': username})
          .eq('id', _currentUserId);
          
    } on AuthException catch (e) {
      throw ServerException(message: e.message);
    } on PostgrestException catch (e) {
      throw ServerException(message: e.message);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}