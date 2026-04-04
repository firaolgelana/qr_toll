import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_toll/features/profile/domain/entities/user_profile.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileBloc>().add(FetchProfile());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      // Background and AppBar colors are handled by your AppTheme class
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Profile updated successfully!'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          } 
          
          if (state is ProfileLoaded || state is ProfileUpdateSuccess) {
            final profile = (state is ProfileLoaded)
                ? state.profile
                : (state as ProfileUpdateSuccess).profile;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // 1. Header
                  _buildHeader(profile.fullName ?? 'User', colorScheme),
                  const SizedBox(height: 30),

                  // 2. Personal Information
                  _buildSectionTitle('Personal Information', colorScheme),
                  _buildInfoCard([
                    _buildInfoRow(Icons.person, 'Full Name', profile.fullName ?? 'Not set', theme),
                    _buildInfoRow(Icons.alternate_email, 'Username', profile.username ?? 'Not set', theme),
                  ], theme),
                  const SizedBox(height: 20),

                  // 3. Vehicle Details
                  _buildSectionTitle('Vehicle Details', colorScheme),
                  _buildInfoCard([
                    _buildInfoRow(Icons.directions_car, 'Plate Number', profile.vehiclePlateNumber ?? 'Not Registered', theme),
                    _buildInfoRow(Icons.class_, 'Vehicle Class', profile.vehicleClass ?? 'Not Assigned', theme),
                  ], theme),
                  const SizedBox(height: 40),

                  // 4. Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: () => _showEditProfileSheet(context, profile),
                      icon: const Icon(Icons.edit_note),
                      label: const Text('Update Profile & Vehicle', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            );
          }
          
          return const SizedBox();
        },
      ),
    );
  }

  Widget _buildHeader(String name, ColorScheme colorScheme) {
    String initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: colorScheme.primary.withOpacity(0.2), width: 4),
          ),
          child: CircleAvatar(
            radius: 50,
            backgroundColor: colorScheme.primary,
            child: Text(
              initial,
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          name,
          style: TextStyle(
            fontSize: 22, 
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, ColorScheme colorScheme) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 10),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface.withOpacity(0.5),
            letterSpacing: 1.1,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        // In dark mode, we use a slightly lighter version of the scaffold background
        color: theme.brightness == Brightness.dark 
            ? Colors.white.withOpacity(0.05) 
            : theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: theme.brightness == Brightness.dark 
              ? Colors.white10 
              : Colors.grey.shade200,
        ),
        boxShadow: theme.brightness == Brightness.light ? [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 5))
        ] : null,
      ),
      child: Column(children: children),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: theme.colorScheme.primary, size: 20),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12, 
                  color: theme.colorScheme.onSurface.withOpacity(0.5)
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context, UserProfile profile) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final nameController = TextEditingController(text: profile.fullName);
    final plateController = TextEditingController(text: profile.vehiclePlateNumber);
    final List<String> vehicleClasses = ['Class 1', 'Class 2', 'Class 3'];
    String? selectedClass = vehicleClasses.contains(profile.vehicleClass) ? profile.vehicleClass : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF2C3440) : Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 25, right: 25, top: 25,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 20),
                Text('Edit Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: theme.colorScheme.onSurface)),
                const SizedBox(height: 25),
                TextField(
                  controller: nameController,
                  style: TextStyle(color: theme.colorScheme.onSurface),
                  decoration: const InputDecoration(labelText: 'Full Name', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: plateController,
                  style: TextStyle(color: theme.colorScheme.onSurface),
                  decoration: const InputDecoration(labelText: 'Plate Number', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  value: selectedClass,
                  dropdownColor: isDark ? const Color(0xFF2C3440) : Colors.white,
                  style: TextStyle(color: theme.colorScheme.onSurface),
                  hint: const Text("Select Vehicle Class"),
                  decoration: const InputDecoration(labelText: 'Vehicle Class', border: OutlineInputBorder()),
                  items: vehicleClasses.map((String value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
                  onChanged: (newValue) => setModalState(() => selectedClass = newValue),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<ProfileBloc>().add(UpdateProfile(
                        fullName: nameController.text,
                        vehiclePlate: plateController.text,
                        vehicleClass: selectedClass,
                      ));
                      Navigator.pop(context);
                    },
                    child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }
}