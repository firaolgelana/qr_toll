import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // 1. Add this import
import 'package:qr_toll/features/trips/presentation/bloc/trip_bloc.dart';
import 'package:qr_toll/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:qr_toll/injection_container.dart'; // 2. Add your DI import (sl)
import 'package:qr_toll/features/profile/presentation/bloc/profile_bloc.dart'; // 3. Add ProfileBloc import

import 'package:qr_toll/features/trips/presentation/pages/history_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/home_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/qr_scanner_page.dart';
import 'package:qr_toll/features/wallet/presentation/pages/wallet_page.dart';
import 'package:qr_toll/features/dashboard/presentation/widgets/nav_bar_widget.dart';
import 'package:qr_toll/features/profile/presentation/pages/profile_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIdx = 0;
  
  final List<Widget> pages = [
    const HomePage(),
    const WalletPage(),
    const HistoryPage(),
    const ProfilePage(), 
    // const SettingsPage()

  ];

  @override
  Widget build(BuildContext context) {
    // 4. Wrap the entire Scaffold in a BlocProvider
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProfileBloc>(
          create: (context) => sl<ProfileBloc>(),
        ),
        BlocProvider<WalletBloc>(
          create: (context) => sl<WalletBloc>(),
        ),
        BlocProvider<TripBloc>(
          create: (context) => sl<TripBloc>(),
        ),
        
      ],
      child: Scaffold(
        // This 'context' now contains the ProfileBloc
        body: IndexedStack( // Pro-Tip: Use IndexedStack to keep page state alive
          index: selectedIdx,
          children: pages,
        ),
        
        floatingActionButton: Builder( // Use Builder so 'context' has access to the Bloc
          builder: (fabContext) {
            return FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    // We wrap the Scanner in the BlocProvider too if it needs Profile info
                    builder: (context) => BlocProvider.value(
                      value: fabContext.read<ProfileBloc>(),
                      child: const QrScannerPage(),
                    ),
                  ),
                );
              },
              backgroundColor: Colors.blue,
              shape: const CircleBorder(),
              elevation: 4,
              child: const Icon(
                Icons.qr_code_scanner, 
                color: Colors.white, 
                size: 32,
              ),
            );
          }
        ),
        
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        
        bottomNavigationBar: navBarWidget(
          selectedIndex: selectedIdx,
          onSelected: (index) {
            setState(() {
              selectedIdx = index;
            });
          },
        ),
      ),
    );
  }
}