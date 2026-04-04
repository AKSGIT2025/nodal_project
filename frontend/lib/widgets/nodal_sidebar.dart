import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../screens/sidebar_placeholder_screens.dart';
import '../theme/nodal_dashboard_colors.dart';
import 'app_shell_scope.dart';

/// Slide-out left navigation — assigned to [MainShell] [Scaffold.drawer] for all tabs.
class NodalSidebar extends StatelessWidget {
  const NodalSidebar({super.key, required this.selectedShellTabIndex});

  final int selectedShellTabIndex;

  static const Color _bg = Color(0xFF0A0E17);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 300,
      backgroundColor: _bg,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DrawerHeader(onSettingsTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const DrawerSettingsScreen(),
                ),
              );
            }),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  _DrawerNavTile(
                    icon: Icons.grid_view_rounded,
                    label: 'Dashboard',
                    isActive: selectedShellTabIndex == 0,
                    onTap: () {
                      final shell = AppShellScope.of(context);
                      Navigator.of(context).pop();
                      shell.selectTab(0);
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.payments_outlined,
                    label: 'My Expenses',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const MyExpensesScreen(),
                        ),
                      );
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.history_rounded,
                    label: 'History',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HistoryScreen(),
                        ),
                      );
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.tune_rounded,
                    label: 'Personalization',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const PersonalizationScreen(),
                        ),
                      );
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.settings_rounded,
                    label: 'Settings',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DrawerSettingsScreen(),
                        ),
                      );
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.help_outline_rounded,
                    label: 'Support',
                    onTap: () {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SupportScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Text(
                      'QUICK ACTIONS',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.45),
                        fontWeight: FontWeight.w800,
                        fontSize: 10,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  _DrawerNavTile(
                    icon: Icons.add_card_rounded,
                    label: 'Add transaction',
                    onTap: () {
                      final shell = AppShellScope.of(context);
                      Navigator.of(context).pop();
                      shell.openAddTransaction();
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.flag_rounded,
                    label: 'Add goal',
                    onTap: () {
                      final shell = AppShellScope.of(context);
                      Navigator.of(context).pop();
                      shell.openAddGoal();
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.delete_sweep_outlined,
                    label: 'Clear recent activity',
                    onTap: () {
                      final shell = AppShellScope.of(context);
                      Navigator.of(context).pop();
                      shell.clearRecentActivity();
                    },
                  ),
                  _DrawerNavTile(
                    icon: Icons.folder_delete_outlined,
                    label: 'Remove all goals',
                    onTap: () {
                      final shell = AppShellScope.of(context);
                      Navigator.of(context).pop();
                      shell.clearAllGoals();
                    },
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Colors.white12),
            InkWell(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Logging out...'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                Navigator.of(context).pop();
                context.read<AuthProvider>().logout();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (_) => false,
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Icon(Icons.logout_rounded, color: Colors.white.withValues(alpha: 0.55)),
                    const SizedBox(width: 12),
                    Text(
                      'Logout',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 16, top: 4),
              child: Text(
                'V1.0.4',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.35),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.onSettingsTap});

  final VoidCallback onSettingsTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 20),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _GlowingAvatar(),
              const SizedBox(height: 16),
              const Text(
                'Akshat Vaishnav',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Free Member',
                style: TextStyle(
                  color: NodalDashboardColors.mint,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              onPressed: onSettingsTap,
              icon: Icon(
                Icons.settings_rounded,
                color: Colors.white.withValues(alpha: 0.65),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GlowingAvatar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: NodalDashboardColors.mint.withValues(alpha: 0.35),
            blurRadius: 14,
            spreadRadius: 1,
          ),
        ],
        border: Border.all(
          color: NodalDashboardColors.mint,
          width: 2,
        ),
      ),
      child: CircleAvatar(
        backgroundColor: const Color(0xFF161B22),
        child: Icon(
          Icons.person_rounded,
          size: 34,
          color: Colors.white.withValues(alpha: 0.92),
        ),
      ),
    );
  }
}

class _DrawerNavTile extends StatelessWidget {
  const _DrawerNavTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const activeColor = Color(0xFF4FD1C5);
    final inactiveIcon = Colors.white.withValues(alpha: 0.5);
    final inactiveText = Colors.white.withValues(alpha: 0.58);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          splashColor: activeColor.withValues(alpha: 0.12),
          highlightColor: activeColor.withValues(alpha: 0.06),
          child: Ink(
            decoration: BoxDecoration(
              color: isActive ? activeColor.withValues(alpha: 0.12) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border(
                left: BorderSide(
                  color: isActive ? activeColor : Colors.transparent,
                  width: 3,
                ),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 24,
                  color: isActive ? activeColor : inactiveIcon,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      color: isActive ? activeColor : inactiveText,
                      fontSize: 16,
                      fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
