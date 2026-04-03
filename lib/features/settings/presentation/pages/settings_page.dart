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

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor, // ✅ FIXED
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: theme.colorScheme.surface,
        foregroundColor: theme.colorScheme.onSurface,
      ),
      body: BlocConsumer<SettingsBloc, SettingsState>(
        listener: (context, state) {
          if (state is SettingsActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
          if (state is SettingsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message)),
            );
          }
          if (state is SettingsLogoutSuccess ||
              state is SettingsDeleteSuccess) {
            Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.signIn,
              (route) => false,
            );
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
                      onTap: () => _showUpdateUsernameSheet(
                        context,
                        state.settings.username,
                      ),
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
                      trailing: Switch(value: true, onChanged: (_) {}),
                    ),

                    BlocBuilder<ThemeBloc, ThemeState>(
                      builder: (context, state) {
                        String themeText = "System Default";
                        if (state.themeMode == ThemeMode.light)
                          themeText = "Light Mode";
                        if (state.themeMode == ThemeMode.dark)
                          themeText = "Dark Mode";

                        return _buildTile(
                          context,
                          icon: Icons.dark_mode_outlined,
                          title: "Theme",
                          subtitle: themeText,
                          onTap: () =>
                              _showThemeSelector(context, state.themeMode),
                        );
                      },
                    ),
                  ]),

                  const SizedBox(height: 32),
                  _buildSectionTitle(context, "Danger Zone"),
                  _buildDangerZone(context),

                  const SizedBox(height: 40),
                  _buildLogoutButton(context),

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

  // ---------------- UI ----------------

  Widget _buildSectionTitle(BuildContext context, String title) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: theme.colorScheme.onSurface.withOpacity(0.6),
        ),
      ),
    );
  }

  Widget _buildSettingsGroup(BuildContext context, List<Widget> children) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.onSurface.withOpacity(0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(children: children),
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

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: (iconColor ?? theme.colorScheme.primary).withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          color: iconColor ?? theme.colorScheme.primary,
          size: 20,
        ),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurface.withOpacity(0.6),
              ),
            )
          : null,
      trailing: trailing ??
          Icon(Icons.arrow_forward_ios,
              size: 14,
              color: theme.colorScheme.onSurface.withOpacity(0.5)),
      onTap: onTap,
    );
  }

  Widget _buildDangerZone(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: _buildTile(
        context,
        icon: Icons.delete_forever,
        iconColor: Colors.red,
        title: "Delete Account",
        subtitle: "Permanently remove your data",
        onTap: () => _showDeleteConfirmation(context),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () =>
            context.read<SettingsBloc>().add(LogoutRequested()),
        icon: const Icon(Icons.logout, color: Colors.red),
        label: const Text("Logout", style: TextStyle(color: Colors.red)),
      ),
    );
  }

  Widget _buildVersionInfo(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        children: [
          Text(
            "SHQS - Smart Highway QR-Toll",
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
              fontSize: 12,
            ),
          ),
          Text(
            "Version 1.0.2",
            style: TextStyle(
              color: theme.colorScheme.onSurface.withOpacity(0.5),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // --- Dialogs & BottomSheets ---

  void _showUpdateUsernameSheet(BuildContext context, String current) {
    final controller = TextEditingController(text: current);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Change Username",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "New Username",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                context.read<SettingsBloc>().add(
                  UpdateUsernameEvent(controller.text),
                );
                Navigator.pop(ctx);
              },
              child: const Text("Save Username"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showUpdatePasswordSheet(BuildContext context) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Update Password",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: controller,
              obscureText: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: "New Password",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                context.read<SettingsBloc>().add(
                  UpdatePasswordEvent(controller.text),
                );
                Navigator.pop(ctx);
              },
              child: const Text("Update Security"),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Delete Account?"),
        content: const Text(
          "This action is irreversible. All your wallet balance and trip history will be permanently deleted.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              context.read<SettingsBloc>().add(DeleteAccountRequested());
              Navigator.pop(ctx);
            },
            child: const Text(
              "Delete Everything",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showThemeSelector(BuildContext context, ThemeMode currentMode) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Select Theme',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // System Default Option
                ListTile(
                  leading: const Icon(Icons.brightness_auto),
                  title: const Text('System Default'),
                  trailing: currentMode == ThemeMode.system
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () {
                    // 🔥 FIRE THE BLOC EVENT 🔥
                    context.read<ThemeBloc>().add(
                      ToggleThemeEvent(ThemeMode.system),
                    );
                    Navigator.pop(bottomSheetContext); // Close sheet
                  },
                ),

                // Light Mode Option
                ListTile(
                  leading: const Icon(Icons.light_mode),
                  title: const Text('Light Mode'),
                  trailing: currentMode == ThemeMode.light
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () {
                    context.read<ThemeBloc>().add(
                      ToggleThemeEvent(ThemeMode.light),
                    );
                    Navigator.pop(bottomSheetContext);
                  },
                ),

                // Dark Mode Option
                ListTile(
                  leading: const Icon(Icons.dark_mode),
                  title: const Text('Dark Mode'),
                  trailing: currentMode == ThemeMode.dark
                      ? const Icon(Icons.check, color: Colors.blue)
                      : null,
                  onTap: () {
                    context.read<ThemeBloc>().add(
                      ToggleThemeEvent(ThemeMode.dark),
                    );
                    Navigator.pop(bottomSheetContext);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
