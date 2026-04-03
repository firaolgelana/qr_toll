import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../../wallet/presentation/bloc/wallet_bloc.dart';
import '../../../wallet/presentation/bloc/wallet_event.dart';
import '../../../trips/presentation/bloc/trip_bloc.dart';
import '../../../trips/presentation/bloc/trip_event.dart';

// Import sub-widgets (we will create these next)
import '../widgets/home_header.dart';
import '../widgets/home_wallet_card.dart';
import '../widgets/home_trip_status_card.dart';
import '../widgets/home_recent_trips.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _refreshAllData();
  }

  void _refreshAllData() {
    context.read<ProfileBloc>().add(FetchProfile());
    context.read<WalletBloc>().add(FetchWalletData());
    context.read<TripBloc>().add(FetchActiveTrip());
    context.read<TripBloc>().add(FetchTripHistory());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async => _refreshAllData(),
        child: const SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 50), // Safe area spacing
              HomeHeader(),
              SizedBox(height: 25),
              HomeWalletCard(),
              SizedBox(height: 25),
              HomeTripStatusCard(),
              SizedBox(height: 30),
              HomeRecentTrips(),
              SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }
}