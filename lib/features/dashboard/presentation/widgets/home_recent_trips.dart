import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../../trips/presentation/bloc/trip_state.dart';

class HomeRecentTrips extends StatelessWidget {
  const HomeRecentTrips({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Get Theme Data
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Activity', 
              style: TextStyle(
                fontSize: 18, 
                fontWeight: FontWeight.bold,
                color: onSurface, // Adaptive Color
              )
            ),
            TextButton(
              onPressed: () {
                // TODO: Link to History Tab
              },
              child: Text(
                'See All',
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        BlocBuilder<TripBloc, TripState>(
          builder: (context, state) {
            // 1. Loading State
            if (state.isLoading && state.history.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              );
            }

            // 2. Error State
            if (state.errorMessage != null && state.history.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  "Error: ${state.errorMessage}", 
                  style: const TextStyle(color: Colors.redAccent),
                ),
              );
            }

            // 3. Empty State (Theme Aware)
            if (state.history.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  // Slightly lighter than scaffold in dark mode, light grey in light mode
                  color: isDark ? Colors.white.withOpacity(0.05) : Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Text(
                  "No recent journeys found.", 
                  textAlign: TextAlign.center,
                  style: TextStyle(color: onSurface.withOpacity(0.5)),
                ),
              );
            }

            // 4. Success State: Build the list
            final recentTrips = state.history.take(3).toList();

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentTrips.length,
              separatorBuilder: (context, index) => Divider(
                height: 1, 
                color: isDark ? Colors.white10 : Colors.grey.shade200,
              ),
              itemBuilder: (context, index) {
                final trip = recentTrips[index];
                final bool isActive = trip.status == 'active';

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      // Adaptive Blue background
                      color: theme.colorScheme.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.history, 
                      color: theme.colorScheme.primary,
                      size: 22,
                    ),
                  ),
                  title: Text(
                    '${trip.entryGateName} ➔ ${trip.exitGateName ?? '...'}',
                    style: TextStyle(
                      fontWeight: FontWeight.w600, 
                      fontSize: 14,
                      color: onSurface,
                    ),
                  ),
                  subtitle: Text(
                    trip.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11, 
                      // Orange for active, theme-grey for completed
                      color: isActive ? Colors.orange : onSurface.withOpacity(0.5),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: Text(
                    trip.tollFee != null 
                        ? '- ETB ${trip.tollFee!.toStringAsFixed(2)}' 
                        : '--',
                    style: TextStyle(
                      // Lighter red for dark mode to ensure readability
                      color: isDark ? Colors.red.shade300 : Colors.redAccent, 
                      fontWeight: FontWeight.bold, 
                      fontSize: 14
                    ),
                  ),
                );
              },
            );
          },
        )
      ],
    );
  }
}