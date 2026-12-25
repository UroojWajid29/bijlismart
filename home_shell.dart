import 'package:flutter/material.dart';
import 'appliances/appliances_screen.dart';
import 'billing/bills_screen.dart';
import 'dashboard/dashboard_screen.dart';
import 'settings/settings_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int index = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: const [DashboardScreen(), AppliancesScreen(), BillsScreen(), SettingsScreen()][index],
        bottomNavigationBar: NavigationBar(
          selectedIndex: index,
          onDestinationSelected: (i) => setState(() => index = i),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.power_outlined), label: 'Appliances'),
            NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Bills'),
            NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
          ],
        ),
      );
}
