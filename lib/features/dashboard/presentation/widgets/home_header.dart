import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../../profile/presentation/pages/profile_page.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onSurface = theme.colorScheme.onSurface;
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        String name = "User";
        String initial = "U";

        if (state is ProfileLoaded) {
          name = state.profile.fullName ?? '';
          initial = name.isNotEmpty ? name[0].toUpperCase() : "U";
        } else if (state is ProfileUpdateSuccess) {
          name = state.profile.fullName ?? '';
          initial = name.isNotEmpty ? name[0].toUpperCase() : "U";
        }

        return Row(
          children: [
            // 1. Clickable Avatar (Telegram style)
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const ProfilePage()),
                );
              },
              child: CircleAvatar(
                radius: 24,
                // Uses your theme's primary blue
                backgroundColor: theme.colorScheme.primary, 
                child: Text(
                  initial,
                  style: TextStyle(
                    // Uses high-contrast color for text on blue (White)
                    color: theme.colorScheme.onPrimary, 
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),

            const SizedBox(width: 15),

            // 2. Welcome Text Column
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Welcome Back,',
                    style: TextStyle(
                      // Adaptive Grey: dark grey in light mode, light grey in dark mode
                      color: onSurface.withOpacity(0.6), 
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: onSurface, // Flips between Black and White
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // 3. Notification Icon
            Container(
              decoration: BoxDecoration(
                // Subtle circle background behind the icon in dark mode
                color: isDark ? Colors.white.withOpacity(0.05) : Colors.transparent,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () => _showNotificationPopup(context),
                icon: Icon(
                  Icons.notifications_none_rounded,
                  // Adaptive color
                  color: onSurface.withOpacity(0.8), 
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // Modern Floating Notification Popup (Theme-Aware)
  void _showNotificationPopup(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Notifications",
      barrierColor: Colors.black.withOpacity(0.05),
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) {
        return Align(
          alignment: Alignment.topRight,
          child: Container(
            width: 280,
            margin: const EdgeInsets.only(top: 60, right: 20),
            child: Material(
              color: isDark ? const Color(0xFF2C3440) : Colors.white,
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isDark ? Colors.white10 : Colors.grey.shade200,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Notifications",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(Icons.close, size: 18, color: theme.colorScheme.onSurface.withOpacity(0.5)),
                        )
                      ],
                    ),
                    const SizedBox(height: 15),
                    Text(
                      "You have no new notifications.",
                      style: TextStyle(color: theme.colorScheme.onSurface.withOpacity(0.7)),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: () => Navigator.pop(context),
                        child: Text("Close", style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.bold)),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.9, end: 1.0).animate(anim1),
            alignment: Alignment.topRight,
            child: child,
          ),
        );
      },
    );
  }
}