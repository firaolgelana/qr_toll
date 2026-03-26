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
    // Trigger data fetch when page opens
    context.read<ProfileBloc>().add(FetchProfile());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: true,
        elevation: 0,
      ),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Profile updated successfully!'),
                backgroundColor: Colors.green,
              ),
            );
          }
          if (state is ProfileError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProfileLoaded || state is ProfileUpdateSuccess) {
            final profile = (state is ProfileLoaded)
                ? state.profile
                : (state as ProfileUpdateSuccess).profile;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // 1. Header with Capitalized Avatar
                  _buildHeader(profile.fullName ?? 'X'),
                  const SizedBox(height: 30),

                  // 2. Personal Information Card
                  _buildSectionTitle('Personal Information'),
                  _buildInfoCard([
                    _buildInfoRow(
                      Icons.person,
                      'Full Name',
                      profile.fullName ?? 'X',
                    ),
                    _buildInfoRow(
                      Icons.alternate_email,
                      'Username',
                      profile.username ?? 'Not set',
                    ),
                  ]),
                  const SizedBox(height: 20),

                  // 3. Vehicle Details Card (Critical for Toll System)
                  _buildSectionTitle('Vehicle Details'),
                  _buildInfoCard([
                    _buildInfoRow(
                      Icons.directions_car,
                      'Plate Number',
                      profile.vehiclePlateNumber ?? 'Not Registered',
                    ),
                    _buildInfoRow(
                      Icons.class_,
                      'Vehicle Class',
                      profile.vehicleClass ?? 'Not Assigned',
                    ),
                  ]),
                  const SizedBox(height: 40),

                  // 4. Action Buttons
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () => _showEditProfileSheet(context, profile),
                      icon: const Icon(Icons.edit),
                      label: const Text('Update Profile & Vehicle'),
                    ),
                  ),
                ],
              ),
            );
          } else if (state is ProfileError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    state.message,
                    style: const TextStyle(color: Colors.red),
                  ),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<ProfileBloc>().add(FetchProfile()),
                    child: const Text('Retry'),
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

  Widget _buildHeader(String name) {
    // Get the first letter and capitalize it
    String initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: Theme.of(context).primaryColor,
          child: Text(
            initial,
            style: const TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Text(
          name,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 8, bottom: 8),
        child: Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, color: Colors.blueGrey),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showEditProfileSheet(BuildContext context, UserProfile profile) {
    final nameController = TextEditingController(text: profile.fullName);
    final plateController = TextEditingController(
      text: profile.vehiclePlateNumber,
    );

    // 1. Define your list of classes clearly
    final List<String> vehicleClasses = ['Class 1', 'Class 2', 'Class 3'];

    // 2. SAFETY CHECK: Ensure the value from the database exists in our list.
    // If it doesn't (or is null), we set it to null so the dropdown shows the hint.
    String? selectedClass = vehicleClasses.contains(profile.vehicleClass)
        ? profile.vehicleClass
        : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => StatefulBuilder(
        // Use StatefulBuilder to allow dropdown to update
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Edit Profile',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: plateController,
                  decoration: const InputDecoration(
                    labelText: 'Plate Number',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),

                // THE CORRECTED DROPDOWN
                DropdownButtonFormField<String>(
                  value: selectedClass, // This is now safe
                  hint: const Text("Select Vehicle Class"),
                  decoration: const InputDecoration(
                    labelText: 'Vehicle Class',
                    border: OutlineInputBorder(),
                  ),
                  items: vehicleClasses.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    // Use setModalState to update the UI inside the bottom sheet
                    setModalState(() {
                      selectedClass = newValue;
                    });
                  },
                ),

                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<ProfileBloc>().add(
                        UpdateProfile(
                          fullName: nameController.text,
                          vehiclePlate: plateController.text,
                          vehicleClass: selectedClass,
                        ),
                      );
                      Navigator.pop(context);
                    },
                    child: const Text('Save Changes'),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
