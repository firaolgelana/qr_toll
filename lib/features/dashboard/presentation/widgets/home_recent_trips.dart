import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../../trips/presentation/bloc/trip_state.dart';

class HomeRecentTrips extends StatelessWidget {
  const HomeRecentTrips({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Activity', 
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
            ),
            TextButton(
              onPressed: () {
                // Future: Navigate to history tab
              },
              child: const Text('See All'),
            ),
          ],
        ),
        const SizedBox(height: 5),
        BlocBuilder<TripBloc, TripState>(
          builder: (context, state) {
            // 1. Loading State (only if list is currently empty)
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
                child: Text("Error: ${state.errorMessage}", style: const TextStyle(color: Colors.red)),
              );
            }

            // 3. Empty State
            if (state.history.isEmpty) {
              return Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15),
                ),
                child: const Text(
                  "No recent journeys found.", 
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            // 4. Success State: Build the list of top 3
            final recentTrips = state.history.take(3).toList();

            return ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recentTrips.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final trip = recentTrips[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.history, color: Colors.blue),
                  ),
                  title: Text(
                    '${trip.entryGateName} ➔ ${trip.exitGateName ?? '...'}',
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    trip.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 11, 
                      color: trip.status == 'active' ? Colors.blue : Colors.grey,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: Text(
                    trip.tollFee != null 
                        ? '- ETB ${trip.tollFee!.toStringAsFixed(2)}' 
                        : '--',
                    style: const TextStyle(
                      color: Colors.redAccent, 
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