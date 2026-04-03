import 'package:flutter/material.dart';

import '../screens/coach_screen.dart';
import '../screens/goal_screen.dart';
import '../screens/home_screen.dart';
import '../screens/profile_screen.dart';
import '../theme/nodal_dashboard_colors.dart';
import 'home/nodal_home_fab.dart';
import 'nodal_bottom_navigation_bar.dart';

/// Persistent bottom navigation: Home, Coach, Goal, Profile — matches NODAL dashboard.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NodalDashboardColors.bg,
      body: IndexedStack(
        index: _index,
        children: [
          const HomeScreen(),
          const CoachScreen(),
          GoalScreen(
            shellTabIndex: _index,
            onTabSelected: (i) => setState(() => _index = i),
          ),
          const ProfileScreen(),
        ],
      ),
      floatingActionButton: _index == 0 ? const NodalHomeFab() : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _index == 2
          ? null
          : NodalBottomNavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
            ),
    );
  }
}
