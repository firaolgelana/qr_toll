import '../../domain/entities/settings_entity.dart';

class SettingsModel extends SettingsEntity {
  const SettingsModel({
    required super.userId,
    required super.username,
    required super.isPasswordSet,
    super.pushNotifications,
    super.themeMode,
  });

  factory SettingsModel.fromSupabase(Map<String, dynamic> profileJson, List<dynamic> identities) {
    // Check if the user has an 'email' identity (meaning they can use a password)
    // vs just a 'google' identity.
    final bool hasPassword = identities.any((element) => element.provider == 'email');

    return SettingsModel(
      userId: profileJson['id'],
      username: profileJson['username'] ?? '',
      isPasswordSet: hasPassword,
      pushNotifications: profileJson['push_notifications'] ?? true,
      themeMode: profileJson['theme_mode'] ?? 'system',
    );
  }
}