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
    context.read<TripBloc>().add(FetchTripHistory());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final onSurface = theme.colorScheme.onSurface;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Trip History', style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        // Adaptive foreground color
        foregroundColor: onSurface,
      ),
      body: BlocBuilder<TripBloc, TripState>(
        builder: (context, state) {
          if (state.isLoading && state.history.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.errorMessage != null && state.history.isEmpty) {
            return _buildErrorState(state.errorMessage!, onSurface);
          }

          if (!state.isLoading && state.history.isEmpty) {
            return _buildEmptyState(onSurface);
          }

          return RefreshIndicator(
            onRefresh: () async {
              context.read<TripBloc>().add(FetchTripHistory());
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.history.length,
              itemBuilder: (context, index) {
                return _buildTripCard(state.history[index], theme);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildTripCard(TripHistoryEntity trip, ThemeData theme) {
    final bool isDark = theme.brightness == Brightness.dark;
    final bool isActive = trip.status == 'active';
    final onSurface = theme.colorScheme.onSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        // Card background: White in light mode, subtle surface overlay in dark mode
        color: isDark ? Colors.white.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isDark ? Colors.white10 : Colors.transparent),
        boxShadow: isDark ? [] : [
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
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: onSurface.withOpacity(0.5),
                  ),
                ),
                _buildStatusTag(trip.status, isDark),
              ],
            ),
          ),

          Divider(height: 1, color: isDark ? Colors.white10 : Colors.grey.shade200),

          // 2. Journey Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _buildRouteGraphic(isActive, isDark),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLocationInfo(
                        label: 'Entry',
                        gate: trip.entryGateName,
                        time: DateFormat('hh:mm a').format(trip.entryTime),
                        onSurface: onSurface,
                      ),
                      const SizedBox(height: 20),
                      _buildLocationInfo(
                        label: 'Exit',
                        gate: trip.exitGateName ?? 'In Progress...',
                        time: trip.exitTime != null
                            ? DateFormat('hh:mm a').format(trip.exitTime!)
                            : '--:--',
                        isExit: true,
                        onSurface: onSurface,
                      ),
                    ],
                  ),
                ),

                // 3. Price Display (Theme Adaptive)
                if (!isActive && trip.tollFee != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.greenAccent.withOpacity(0.1) : Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'ETB ${trip.tollFee!.toStringAsFixed(2)}',
                      style: TextStyle(
                        color: isDark ? Colors.greenAccent : Colors.green[700],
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

  Widget _buildRouteGraphic(bool isActive, bool isDark) {
    return Column(
      children: [
        const Icon(Icons.radio_button_checked, color: Colors.blue, size: 20),
        Container(
          width: 2, 
          height: 30, 
          color: isDark ? Colors.white10 : Colors.grey[300],
        ),
        Icon(
          isActive ? Icons.navigation_outlined : Icons.location_on,
          color: isActive ? Colors.orange : (isDark ? Colors.redAccent : Colors.red),
          size: 20,
        ),
      ],
    );
  }

  Widget _buildLocationInfo({
    required String label,
    required String gate,
    required String time,
    required Color onSurface,
    bool isExit = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: onSurface.withOpacity(0.4),
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        Text(
          gate,
          style: TextStyle(
            fontSize: 15, 
            fontWeight: FontWeight.bold,
            color: onSurface,
          ),
        ),
        Text(
          time, 
          style: TextStyle(fontSize: 12, color: onSurface.withOpacity(0.5)),
        ),
      ],
    );
  }

  Widget _buildStatusTag(String status, bool isDark) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'active':
        bgColor = isDark ? Colors.blueAccent.withOpacity(0.15) : Colors.blue[50]!;
        textColor = isDark ? Colors.blueAccent : Colors.blue[700]!;
        break;
      case 'completed':
        bgColor = isDark ? Colors.greenAccent.withOpacity(0.15) : Colors.green[50]!;
        textColor = isDark ? Colors.greenAccent : Colors.green[700]!;
        break;
      default:
        bgColor = isDark ? Colors.white10 : Colors.grey[100]!;
        textColor = isDark ? Colors.white70 : Colors.grey[700]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textColor),
      ),
    );
  }

  Widget _buildEmptyState(Color onSurface) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off, size: 80, color: onSurface.withOpacity(0.1)),
          const SizedBox(height: 16),
          Text(
            'No trips recorded yet',
            style: TextStyle(color: onSurface.withOpacity(0.3), fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String message, Color onSurface) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.redAccent, size: 40),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: TextStyle(color: onSurface)),
            const SizedBox(height: 10),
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