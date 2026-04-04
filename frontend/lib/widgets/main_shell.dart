import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/user_provider.dart';
import '../screens/coach_screen.dart';
import '../screens/goal_screen.dart';
import '../screens/home_screen.dart' show HomeScreen, showAddTransactionModal;
import '../screens/profile_screen.dart';
import '../theme/nodal_dashboard_colors.dart';
import 'app_shell_scope.dart';
import 'home/nodal_home_fab.dart';
import 'nodal_bottom_navigation_bar.dart';
import 'nodal_sidebar.dart';

/// Persistent bottom navigation: Home, Coach, Goal, Profile — matches NODAL dashboard.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  final GlobalKey<ScaffoldState> _shellScaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<GoalScreenState> _goalScreenKey = GlobalKey<GoalScreenState>();

  void _openDrawer() {
    _shellScaffoldKey.currentState?.openDrawer();
  }

  void _selectTab(int i) => setState(() => _index = i);

  void _quickAddTransaction() {
    setState(() => _index = 0);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showAddTransactionModal(
        context,
        onTransactionAdded: (tx) => context.read<UserProvider>().addTransaction(tx),
      );
    });
  }

  void _quickAddGoal() {
    setState(() => _index = 2);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _goalScreenKey.currentState?.openAddGoalModal();
    });
  }

  void _clearRecentFromDrawer() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NodalDashboardColors.card,
        title: const Text('Clear recent activity?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Remove all transactions from the Home recent activity list.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<UserProvider>().clearTransactions();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _clearGoalsFromDrawer() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NodalDashboardColors.card,
        title: const Text('Remove all goals?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'This clears every goal from your Goals list.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _goalScreenKey.currentState?.clearAllGoals();
            },
            child: const Text('Remove all'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShellScope(
      openDrawer: _openDrawer,
      selectTab: _selectTab,
      openAddTransaction: _quickAddTransaction,
      openAddGoal: _quickAddGoal,
      clearRecentActivity: _clearRecentFromDrawer,
      clearAllGoals: _clearGoalsFromDrawer,
      child: Scaffold(
        key: _shellScaffoldKey,
        backgroundColor: NodalDashboardColors.bg,
        drawer: NodalSidebar(selectedShellTabIndex: _index),
        body: IndexedStack(
          index: _index,
          children: [
            const HomeScreen(),
            const CoachScreen(),
            GoalScreen(
              key: _goalScreenKey,
              shellTabIndex: _index,
              onTabSelected: (i) => setState(() => _index = i),
            ),
            const ProfileScreen(),
          ],
        ),
        floatingActionButton: _index == 0
            ? NodalHomeFab(
                onPressed: () => showAddTransactionModal(
                  context,
                  onTransactionAdded: (tx) => context.read<UserProvider>().addTransaction(tx),
                ),
              )
            : null,
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        bottomNavigationBar: _index == 2
            ? null
            : NodalBottomNavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
              ),
      ),
    );
  }
}
