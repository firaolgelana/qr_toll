import 'package:flutter/material.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/history_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/home_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/qr_scanner_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/wallet_page.dart';
import 'package:qr_toll/features/dashboard/presentation/pages/profile_page.dart'; 
import 'package:qr_toll/features/dashboard/presentation/widgets/nav_bar_widget.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int selectedIdx = 0;
  
  final List<Widget> pages =[
    const HomePage(),
    const WalletPage(),
    const HistoryPage(),
    const ProfilePage(), 
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: pages[selectedIdx],
      
      // The prominent Scanner FAB
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Push the scanner page on top of the dashboard
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const QrScannerPage()),
          );
        },
        backgroundColor: Colors.blue, // Or use Theme.of(context).primaryColor
        shape: const CircleBorder(), // Makes it perfectly round
        elevation: 4,
        child: const Icon(
          Icons.qr_code_scanner, 
          color: Colors.white, 
          size: 32,
        ),
      ),
      
      // Docks the FAB nicely over the center of the navigation bar
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      
      bottomNavigationBar: navBarWidget(
        selectedIndex: selectedIdx,
        onSelected: (index) {
          setState(() {
            selectedIdx = index;
          });
        },
      ),
    );
  }
}