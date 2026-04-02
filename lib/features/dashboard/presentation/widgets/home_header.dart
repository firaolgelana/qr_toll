import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../../profile/presentation/pages/profile_page.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        String name = "User";
        String initial = "U";

        // Extract data if profile is loaded
        if (state is ProfileLoaded) {
          name = state.profile.fullName ?? "";
          initial = name.isNotEmpty ? name[0].toUpperCase() : "U";
        } else if (state is ProfileUpdateSuccess) {
          name = state.profile.fullName ?? "";
          initial = name.isNotEmpty ? name[0].toUpperCase() : "U";
        }

        return Row(
          children: [
            // 1. Clickable Avatar on the Left
            GestureDetector(
              onTap: () {
                // Navigate to Profile Page
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
              child: CircleAvatar(
                radius: 24,
                backgroundColor: Colors.blue.shade700,
                child: Text(
                  initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 15), // Spacing between avatar and text
            // 2. Welcome Text Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome Back,',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                    overflow: TextOverflow
                        .ellipsis, // Prevents overflow for long names
                  ),
                ],
              ),
            ),

            // 3. Optional: Notification icon on the far right
            // 3. Notification icon on the far right
            IconButton(
              onPressed: () {
                // Calling the simple popup function
                _showNotificationPopup(context);
              },
              icon: Icon(
                Icons.notifications_none_rounded,
                color: Colors.grey[700],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showNotificationPopup(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Row(
            children: [
              Icon(Icons.notifications_active, color: Colors.blue),
              SizedBox(width: 10),
              Text("Notifications"),
            ],
          ),
          content: const Text(
            "You have no new notifications.",
            style: TextStyle(color: Colors.black54),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                "Close",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }
}
