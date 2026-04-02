import 'package:flutter/material.dart';

NavigationBar navBarWidget({
  required int selectedIndex,
  required ValueChanged<int> onSelected,
}) {
  return NavigationBar(
    selectedIndex: selectedIndex,
    onDestinationSelected: onSelected,
    // Adds a slight transparency or elevation so it blends nicely with the FAB
    elevation: 3, 
    destinations: const[
      NavigationDestination(
        icon: Icon(Icons.home_outlined),
        selectedIcon: Icon(Icons.home),
        label: 'Home',
      ),
      NavigationDestination(
        icon: Icon(Icons.account_balance_wallet_outlined),
        selectedIcon: Icon(Icons.account_balance_wallet),
        label: 'Wallet',
      ),
      // Space between Wallet and History is where the FAB will hover visually
      NavigationDestination(
        icon: Icon(Icons.receipt_long_outlined),
        selectedIcon: Icon(Icons.receipt_long),
        label: 'History',
      ),
      NavigationDestination(
        icon: Icon(Icons.settings_applications),
        selectedIcon: Icon(Icons.settings),
        label: 'Settings',
      ),
      // NavigationDestination(
      //   icon: Icon(Icons.settings),
      //   selectedIcon: Icon(Icons.settings),
      //   label: 'Settings',
      // ),
    ],
  );
}