import 'package:flutter/material.dart';

import '../theme/nodal_dashboard_colors.dart';

/// Shared scaffold for sidebar-driven placeholder routes.
class SidebarPlaceholderScaffold extends StatelessWidget {
  const SidebarPlaceholderScaffold({super.key, required this.pageName});

  final String pageName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E17),
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          pageName,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Center(
        child: Text(
          '$pageName Content Coming Soon',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: NodalDashboardColors.labelGray,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class MyExpensesScreen extends StatelessWidget {
  const MyExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SidebarPlaceholderScaffold(pageName: 'My Expenses');
  }
}

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SidebarPlaceholderScaffold(pageName: 'History');
  }
}

class PersonalizationScreen extends StatelessWidget {
  const PersonalizationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SidebarPlaceholderScaffold(pageName: 'Personalization');
  }
}

class DrawerSettingsScreen extends StatelessWidget {
  const DrawerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SidebarPlaceholderScaffold(pageName: 'Settings');
  }
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SidebarPlaceholderScaffold(pageName: 'Support');
  }
}
