import 'package:equatable/equatable.dart';

class SettingsEntity extends Equatable {
  final String userId;
  final String username;
  final bool isPasswordSet; // True if the user has moved beyond just Google login
  final bool pushNotifications;
  final String themeMode; // 'light', 'dark', or 'system'

  const SettingsEntity({
    required this.userId,
    required this.username,
    required this.isPasswordSet,
    this.pushNotifications = true,
    this.themeMode = 'system',
  });

  @override
  List<Object?> get props => [userId, username, isPasswordSet, pushNotifications, themeMode];
}