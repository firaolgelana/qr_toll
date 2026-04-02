import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../../trips/presentation/bloc/trip_state.dart';

class HomeTripStatusCard extends StatelessWidget {
  const HomeTripStatusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripBloc, TripState>(
      builder: (context, state) {
        // Logic check: Is there an active trip in the state?
        final bool isTraveling = state.activeTrip != null;
        final String message = isTraveling 
            ? "Current Journey Active" 
            : "Ready for your next journey";
        final String subMessage = isTraveling
            ? "Entered at ${state.activeTrip!.entryGateName}"
            : "Ensure balance is above 50 ETB";

        return AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isTraveling ? Colors.orange[50] : Colors.green[50],
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isTraveling ? Colors.orange.shade200 : Colors.green.shade200, 
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isTraveling ? Colors.orange[100] : Colors.green[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isTraveling ? Icons.directions_car_filled : Icons.check_circle,
                  color: isTraveling ? Colors.orange[800] : Colors.green[800],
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
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subMessage, 
                      style: TextStyle(fontSize: 13, color: Colors.grey[700])
                    ),
                  ],
                ),
              ),
              if (isTraveling)
                const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.orange),
            ],
          ),
        );
      },
    );
  }
}