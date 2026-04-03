import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/trip_history_entity.dart';
import '../bloc/trip_bloc.dart';
import '../bloc/trip_event.dart';
import '../bloc/trip_state.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    // Fetch trip history when the page is opened
    context.read<TripBloc>().add(FetchTripHistory());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,

      appBar: AppBar(
        title: const Text(
          'Trip History',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      backgroundColor: theme.scaffoldBackgroundColor,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: BlocBuilder<TripBloc, TripState>(
        builder: (context, state) {
          // 1. Show loading only if we have no data yet
          if (state.isLoading && state.history.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. Show error only if we have no data to display
          if (state.errorMessage != null && state.history.isEmpty) {
            return _buildErrorState(state.errorMessage!);
          }

          // 3. Show empty state if loading finished and list is empty
          if (!state.isLoading && state.history.isEmpty) {
            return _buildEmptyState();
          }

          // 4. Show the list (even if it's currently refreshing in the background)
          return RefreshIndicator(
            onRefresh: () async {
              context.read<TripBloc>().add(FetchTripHistory());
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              // We now use state.history instead of state.trips
              itemCount: state.history.length,
              itemBuilder: (context, index) {
                return _buildTripCard(state.history[index]);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildTripCard(TripHistoryEntity trip) {
    final bool isActive = trip.status == 'active';
    final color = isActive ? Colors.blue : Colors.green;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // 1. Header: Date and Status Tag
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  DateFormat('EEE, MMM dd yyyy').format(trip.entryTime),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
                  ),
                ),
                _buildStatusTag(trip.status),
              ],
            ),
          ),

          const Divider(height: 1),

          // 2. Journey Details (Timeline Style)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildRouteGraphic(isActive),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLocationInfo(
                        label: 'Entry',
                        gate: trip.entryGateName,
                        time: DateFormat('hh:mm a').format(trip.entryTime),
                      ),
                      const SizedBox(height: 20),
                      _buildLocationInfo(
                        label: 'Exit',
                        gate: trip.exitGateName ?? 'In Progress...',
                        time: trip.exitTime != null
                            ? DateFormat('hh:mm a').format(trip.exitTime!)
                            : '--:--',
                        isExit: true,
                      ),
                    ],
                  ),
                ),

                // 3. Price Display
                if (!isActive && trip.tollFee != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'ETB ${trip.tollFee!.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: Colors.green[700],
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteGraphic(bool isActive) {
    return Column(
      children: [
        const Icon(Icons.radio_button_checked, color: Colors.blue, size: 20),
        Container(width: 2, height: 30, color: Colors.grey[300]),
        Icon(
          isActive ? Icons.navigation_outlined : Icons.location_on,
          color: isActive ? Colors.orange : Colors.red,
          size: 20,
        ),
      ],
    );
  }

  Widget _buildLocationInfo({
    required String label,
    required String gate,
    required String time,
    bool isExit = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[500],
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          gate,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        Text(time, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
      ],
    );
  }

  Widget _buildStatusTag(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'active':
        bgColor = Colors.blue[50]!;
        textColor = Colors.blue[700]!;
        break;
      case 'completed':
        bgColor = Colors.green[50]!;
        textColor = Colors.green[700]!;
        break;
      default:
        bgColor = Colors.grey[100]!;
        textColor = Colors.grey[700]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          const Text(
            'No trips recorded yet',
            style: TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 40),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            TextButton(
              onPressed: () => context.read<TripBloc>().add(FetchTripHistory()),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
