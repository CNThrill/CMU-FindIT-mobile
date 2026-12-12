import 'package:flutter/material.dart';
import '../../widgets/admin_bottom_nav.dart';
import 'admin_claims_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_inventory_screen.dart';
import 'admin_log_item_screen.dart';
import 'admin_profile_screen.dart';

class AdminShellScreen extends StatefulWidget {
  final int initialIndex;

  const AdminShellScreen({super.key, this.initialIndex = 0});

  @override
  State<AdminShellScreen> createState() => _AdminShellScreenState();
}

class _AdminShellScreenState extends State<AdminShellScreen> {
  late int _currentIndex;
  int _refreshSeed = 0;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    setState(() {
      _currentIndex = index;
      _refreshSeed++;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          AdminDashboardScreen(refreshSeed: _refreshSeed, onNavigateTab: _switchTab),
          AdminClaimsScreen(refreshSeed: _refreshSeed, onNavigateTab: _switchTab),
          AdminLogItemScreen(onNavigateTab: _switchTab),
          AdminInventoryScreen(refreshSeed: _refreshSeed, onNavigateTab: _switchTab),
          AdminProfileScreen(onNavigateTab: _switchTab),
        ],
      ),
      bottomNavigationBar: AdminBottomNavBar(
        currentIndex: _currentIndex,
        onTap: _switchTab,
      ),
    );
  }
}
