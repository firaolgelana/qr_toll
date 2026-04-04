import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_toll/core/routes/app_routes.dart';
import 'package:qr_toll/features/settings/presentation/bloc/theme_bloc.dart';
import '../bloc/settings_bloc.dart';
import '../bloc/settings_event.dart';
import '../bloc/settings_state.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  @override
  void initState() {
    super.initState();
    context.read<SettingsBloc>().add(FetchSettings());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.appBarTheme.backgroundColor,
        foregroundColor: onSurface,
      ),
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), behavior: SnackBarBehavior.floating),
            );
          }
          if (state is SettingsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: Colors.red, behavior: SnackBarBehavior.floating),
            );
          }
          if (state is SettingsLogoutSuccess || state is SettingsDeleteSuccess) {
            Navigator.of(context).pushNamedAndRemoveUntil(AppRoutes.signIn, (route) => false);
          }
        },
        builder: (context, state) {
          if (state is SettingsLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SettingsLoaded) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(context, "Account Settings"),
                  _buildSettingsGroup(context, [
                    _buildTile(
                      context,
                      icon: Icons.alternate_email,
                      title: "Change Username",
                      subtitle: "@${state.settings.username}",
                      onTap: () => _showUpdateUsernameSheet(context, state.settings.username),
                    ),
                    _buildTile(
                      context,
                      icon: Icons.lock_outline,
                      title: "Update Password",
                      subtitle: state.settings.isPasswordSet
                          ? "Change your current password"
                          : "Set a password",
                      onTap: () => _showUpdatePasswordSheet(context),
                    ),
                  ]),

                  const SizedBox(height: 24),
                  _buildSectionTitle(context, "App Preferences"),
                  _buildSettingsGroup(context, [
                    _buildTile(
                      context,
                      icon: Icons.notifications_none,
                      title: "Push Notifications",
                      trailing: Switch(
                        value: state.settings.pushNotifications, 
                        onChanged: (_) {}
                      ),
                    ),

                    BlocBuilder<ThemeBloc, ThemeState>(
                      builder: (context, themeState) {
                        String themeText = "System Default";
                        if (themeState.themeMode == ThemeMode.light) themeText = "Light Mode";
                        if (themeState.themeMode == ThemeMode.dark) themeText = "Dark Mode";

                        return _buildTile(
                          context,
                          icon: Icons.dark_mode_outlined,
                          title: "Theme",
                          subtitle: themeText,
                          onTap: () => _showThemeSelector(context, themeState.themeMode),
                        );
                      },
                    ),
                  ]),

                  const SizedBox(height: 32),
                  _buildSectionTitle(context, "Danger Zone"),
                  _buildDangerZone(context),

                  const SizedBox(height: 40),
                  _buildLogoutButton(context, theme),

                  const SizedBox(height: 40),
                  _buildVersionInfo(context),
                ],
              ),
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface.withOpacity(0.5),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(BuildContext context, List<Widget> children) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        // Glass effect for dark mode, pure surface for light mode
        color: isDark ? Colors.white.withOpacity(0.05) : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : Colors.transparent),
        boxShadow: isDark ? [] : [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? iconColor,
  }) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? theme.colorScheme.primary).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: iconColor ?? theme.colorScheme.primary, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: onSurface),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: TextStyle(fontSize: 12, color: onSurface.withOpacity(0.5)))
          : null,
      trailing: trailing ?? Icon(Icons.arrow_forward_ios, size: 14, color: onSurface.withOpacity(0.3)),
      onTap: onTap,
    );
  }

  Widget _buildDangerZone(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.withOpacity(0.1)),
      ),
      child: _buildTile(
        context,
        icon: Icons.delete_forever,
        iconColor: Colors.redAccent,
        title: "Delete Account",
        subtitle: "Permanently remove your highway data",
        onTap: () => _showDeleteConfirmation(context),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, ThemeData theme) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton.icon(
        onPressed: () => context.read<SettingsBloc>().add(LogoutRequested()),
        icon: const Icon(Icons.logout, color: Colors.redAccent, size: 20),
        label: const Text("Logout Account", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.redAccent, width: 1.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        ),
      ),
    );
  }

  Widget _buildVersionInfo(BuildContext context) {
    final onSurface = Theme.of(context).colorScheme.onSurface;
    return Center(
      child: Column(
        children: [
          Text("SHQS - Smart Highway", style: TextStyle(color: onSurface.withOpacity(0.3), fontSize: 12)),
          Text("Version 1.0.2", style: TextStyle(color: onSurface.withOpacity(0.3), fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  // --- Dialogs & Sheets (Theme Corrected) ---

  void _showUpdateUsernameSheet(BuildContext context, String current) {
    final theme = Theme.of(context);
    final controller = TextEditingController(text: current);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.brightness == Brightness.dark ? const Color(0xFF2C3440) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 25, right: 25, top: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Change Username", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              style: TextStyle(color: theme.colorScheme.onSurface),
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "New Username"),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  context.read<SettingsBloc>().add(UpdateUsernameEvent(controller.text));
                  Navigator.pop(ctx);
                },
                child: const Text("Save Username", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showUpdatePasswordSheet(BuildContext context) {
    final theme = Theme.of(context);
    final controller = TextEditingController();
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.brightness == Brightness.dark ? const Color(0xFF2C3440) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom, left: 25, right: 25, top: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Update Security", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              obscureText: true,
              style: TextStyle(color: theme.colorScheme.onSurface),
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: "New Password"),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(
                onPressed: () {
                  context.read<SettingsBloc>().add(UpdatePasswordEvent(controller.text));
                  Navigator.pop(ctx);
                },
                child: const Text("Update Password", style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.brightness == Brightness.dark ? const Color(0xFF2C3440) : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Delete Account?"),
        content: const Text("This action is irreversible. All your wallet balance and trip history will be permanently deleted."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () {
              context.read<SettingsBloc>().add(DeleteAccountRequested());
              Navigator.pop(ctx);
            },
            child: const Text("Delete Everything", style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showThemeSelector(BuildContext context, ThemeMode currentMode) {
    final theme = Theme.of(context);
    showModalBottomSheet(
      context: context,
      backgroundColor: theme.brightness == Brightness.dark ? const Color(0xFF2C3440) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Appearance', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                const SizedBox(height: 20),
                _buildThemeOption(ctx, "System Default", Icons.brightness_auto, ThemeMode.system, currentMode),
                _buildThemeOption(ctx, "Light Mode", Icons.light_mode, ThemeMode.light, currentMode),
                _buildThemeOption(ctx, "Dark Mode", Icons.dark_mode, ThemeMode.dark, currentMode),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildThemeOption(BuildContext context, String title, IconData icon, ThemeMode mode, ThemeMode current) {
    final theme = Theme.of(context);
    final isSelected = mode == current;
    return ListTile(
      leading: Icon(icon, color: isSelected ? theme.colorScheme.primary : theme.colorScheme.onSurface.withOpacity(0.5)),
      title: Text(title, style: TextStyle(color: theme.colorScheme.onSurface, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      trailing: isSelected ? Icon(Icons.check_circle, color: theme.colorScheme.primary) : null,
      onTap: () {
        context.read<ThemeBloc>().add(ToggleThemeEvent(mode));
        Navigator.pop(context);
      },
    );
  }
}