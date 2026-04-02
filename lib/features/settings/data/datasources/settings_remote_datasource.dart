import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../../core/errors/exceptions.dart';
import '../models/settings_model.dart';

abstract class SettingsRemoteDataSource {
  Future<SettingsModel> getSettings();
  Future<void> updatePassword(String newPassword);
  Future<void> updateUsername(String newUsername);
  Future<void> logout();
  Future<void> deleteAccount();
}

class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  final SupabaseClient supabaseClient;
  SettingsRemoteDataSourceImpl(this.supabaseClient);

  @override
  Future<SettingsModel> getSettings() async {
    try {
      final user = supabaseClient.auth.currentUser;
      if (user == null) throw ServerException(message: "User not authenticated");

      final profileResponse = await supabaseClient
          .from('profiles')
          .select()
          .eq('id', user.id)
          .single();

      // Get auth identities to see if password is set
      final identities = user.identities ?? [];

      return SettingsModel.fromSupabase(profileResponse, identities);
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updatePassword(String newPassword) async {
    try {
      await supabaseClient.auth.updateUser(
        UserAttributes(password: newPassword),
      );
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> updateUsername(String newUsername) async {
    try {
      await supabaseClient
          .from('profiles')
          .update({'username': newUsername.toLowerCase()})
          .eq('id', supabaseClient.auth.currentUser!.id);
    } on PostgrestException catch (e) {
      // Handle "Unique Constraint" error if username is taken
      if (e.code == '23505') {
        throw ServerException(message: "This username is already taken.");
      }
      throw ServerException(message: e.message);
    }
  }

  @override
  Future<void> logout() async {
    try {
      await supabaseClient.auth.signOut();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      // Call the SQL RPC function we created in the migration
      await supabaseClient.rpc('delete_user_account');
      // Sign out after deletion
      await logout();
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }
}