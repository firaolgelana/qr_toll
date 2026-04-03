import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:qr_toll/features/settings/presentation/bloc/settings_bloc.dart';
import 'package:qr_toll/features/settings/presentation/pages/settings_page.dart';
import 'package:qr_toll/features/toll/presentation/bloc/toll_bloc.dart';
import 'package:qr_toll/features/trips/presentation/bloc/trip_bloc.dart';
import 'package:qr_toll/features/wallet/presentation/bloc/wallet_bloc.dart';
import 'package:qr_toll/injection_container.dart';
import 'package:qr_toll/features/profile/presentation/bloc/profile_bloc.dart';

import 'package:qr_toll/features/trips/presentation/pages/history_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/home_page.dart';
import 'package:qr_toll/features/toll/presentation/pages/qr_scanner_page.dart';
import 'package:qr_toll/features/wallet/presentation/pages/wallet_page.dart';
import 'package:qr_toll/features/dashboard/presentation/widgets/nav_bar_widget.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIdx = 0;
  final List<Widget> pages = const [
    HomePage(),
    WalletPage(),
    HistoryPage(),
    SettingsPage(),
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
        extendBody: true,
        body: GestureDetector(
          onHorizontalDragStart: (details) {
            // double _startX = details.globalPosition.dx;
          },
          onHorizontalDragEnd: (details) {
            if (details.velocity.pixelsPerSecond.dx < -200) {
              // Swipe LEFT → next page
              if (selectedIdx < pages.length - 1) {
                setState(() => selectedIdx++);
              }
            } else if (details.velocity.pixelsPerSecond.dx > 200) {
              // Swipe RIGHT → previous page
              if (selectedIdx > 0) {
                setState(() => selectedIdx--);
              }
            }
          },
          child: IndexedStack(index: selectedIdx, children: pages),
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
            child: const Icon(
              Icons.qr_code_scanner,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),

        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

        bottomNavigationBar: NavBarWidget(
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
