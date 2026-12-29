import 'package:flutter/material.dart';
import '../services/staff_auth_service.dart';
import '../theme/app_colors.dart';
import '../components/app_feedback.dart';
import '../components/ui_components.dart';
import 'customers_screen.dart';
import 'more_screen.dart';
import 'orders_screen.dart';
import 'overview_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _index = 0;
  final _screens = const [OverviewScreen(), OrdersScreen(), CustomersScreen(), MoreScreen()];
  final _titles = const ['Tableau de bord', 'Commandes', 'Clients', 'Plus'];

  void _confirmLogout() async {
    final ok = await showAppConfirmDialog(
      context,
      title: 'Déconnexion',
      message: 'Êtes-vous sûr de vouloir vous déconnecter ?',
      icon: Icons.logout_rounded,
      confirmLabel: 'Se déconnecter',
    );
    if (!ok) return;
    await StaffAuthService().logout();
    if (!mounted) return;
    showAppConfirmation(context, message: 'Vous êtes déconnecté. À bientôt !', icon: Icons.logout_rounded, color: AppColors.gold);
    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_titles[_index], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            Text('Baymore Backoffice', style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w500)),
          ],
        ),
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 2,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: AppColors.ivory,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.logout, size: 20),
              onPressed: _confirmLogout,
              tooltip: 'Déconnexion',
            ),
          ),
        ],
      ),
      body: _screens[_index],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        height: 72,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard_rounded),
            label: 'Aperçu',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long_rounded),
            label: 'Commandes',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people_rounded),
            label: 'Clients',
          ),
          NavigationDestination(
            icon: Icon(Icons.more_horiz),
            selectedIcon: Icon(Icons.more_horiz),
            label: 'Plus',
          ),
        ],
      ),
    );
  }
}
