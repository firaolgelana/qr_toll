import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart'; // 1. Add this import
import 'package:qr_toll/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:qr_toll/features/settings/presentation/pages/settings_page.dart';
import 'package:qr_toll/features/toll/presentation/bloc/toll_bloc.dart';
import 'package:qr_toll/features/trips/presentation/bloc/trip_bloc.dart';
import 'package:qr_toll/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:qr_toll/injection_container.dart'; // 2. Add your DI import (sl)
import 'package:qr_toll/features/profile/presentation/bloc/profile_bloc.dart'; // 3. Add ProfileBloc import

import 'package:qr_toll/features/trips/presentation/pages/history_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/home_page.dart';
import 'package:qr_toll/features/toll/presentation/pages/qr_scanner_page.dart';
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
  
  // 1. Define a PageController to handle swiping
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: selectedIdx);
  }

  @override
  void dispose() {
    _pageController.dispose(); // Always dispose controllers
    super.dispose();
  }

  final List<Widget> pages = [
    const HomePage(),
    const WalletPage(),
    const HistoryPage(),
    const SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProfileBloc>(create: (context) => sl<ProfileBloc>()),
        BlocProvider<WalletBloc>(create: (context) => sl<WalletBloc>()),
        BlocProvider<TripBloc>(create: (context) => sl<TripBloc>()),
        BlocProvider<TollBloc>(create: (context) => sl<TollBloc>()),
        BlocProvider<SettingsBloc>(create: (context) => sl<SettingsBloc>()),
      ],
      child: Scaffold(
        // 2. Use PageView instead of IndexedStack
        body: PageView(
          controller: _pageController,
          onPageChanged: (index) {
            // This updates the BottomNav highlight when you swipe the screen
            setState(() {
              selectedIdx = index;
            });
          },
          // Optional: BouncingScrollPhysics makes it feel more "Telegram-like" on iOS/Android
          physics: const BouncingScrollPhysics(), 
          children: pages,
        ),

        floatingActionButton: Builder(
          builder: (fabContext) => FloatingActionButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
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
            child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 32),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        
        bottomNavigationBar: navBarWidget(
          selectedIndex: selectedIdx,
          onSelected: (index) {
            // 3. This animates the screen when you click the BottomNav icons
            setState(() {
              selectedIdx = index;
            });
            _pageController.animateToPage(
              index,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
            );
          },
        ),
      ),
    );
  }
}