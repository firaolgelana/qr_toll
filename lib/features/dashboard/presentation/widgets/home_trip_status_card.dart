import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../../trips/presentation/bloc/trip_state.dart';

class HomeTripStatusCard extends StatelessWidget {
  const HomeTripStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Get current theme info
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return BlocBuilder<TripBloc, TripState>(
      builder: (context, state) {
        final bool isTraveling = state.activeTrip != null;
        final String message = isTraveling 
            ? "Current Journey Active" 
            : "Ready for your next journey";
        final String subMessage = isTraveling
            ? "Entered at ${state.activeTrip!.entryGateName}"
            : "Ensure balance is above 50 ETB";

        // 2. Define dynamic colors based on Mode and Status
        // For Traveling (Orange)
        final Color activeBg = isDark 
            ? Colors.orangeAccent.withOpacity(0.15) 
            : Colors.orange.shade50;
        final Color activeBorder = isDark 
            ? Colors.orangeAccent.withOpacity(0.3) 
            : Colors.orange.shade200;
        final Color activeIconText = isDark 
            ? Colors.orangeAccent 
            : Colors.orange.shade800;

        // For Ready (Green)
        final Color readyBg = isDark 
            ? Colors.greenAccent.withOpacity(0.1) 
            : Colors.green.shade50;
        final Color readyBorder = isDark 
            ? Colors.greenAccent.withOpacity(0.2) 
            : Colors.green.shade200;
        final Color readyIconText = isDark 
            ? Colors.greenAccent 
            : Colors.green.shade800;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isTraveling ? activeBg : readyBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isTraveling ? activeBorder : readyBorder, 
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isTraveling 
                      ? activeIconText.withOpacity(0.2) 
                      : readyIconText.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isTraveling ? Icons.directions_car_filled : Icons.check_circle,
                  color: isTraveling ? activeIconText : readyIconText,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message, 
                      style: TextStyle(
                        fontWeight: FontWeight.bold, 
                        fontSize: 16,
                        color: theme.colorScheme.onSurface, // Uses theme text color
                      )
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subMessage, 
                      style: TextStyle(
                        fontSize: 13, 
                        color: theme.colorScheme.onSurface.withOpacity(0.7), // Adaptive grey
                      )
                    ),
                  ],
                ),
              ),
              if (isTraveling)
                Icon(
                  Icons.arrow_forward_ios, 
                  size: 14, 
                  color: activeIconText
                ),
            ],
          ),
        );
      },
    );
  }
}