import 'package:flutter/material.dart';

/// Exposes shell drawer + tab switching + quick actions to tab bodies that use
/// their own [Scaffold] (Coach, Goals, etc.), where [Scaffold.of] would not
/// reach [MainShell]'s drawer.
class AppShellScope extends InheritedWidget {
  const AppShellScope({
    super.key,
    required this.openDrawer,
    required this.selectTab,
    required this.openAddTransaction,
    required this.openAddGoal,
    required this.clearRecentActivity,
    required this.clearAllGoals,
    required super.child,
  });

  final VoidCallback openDrawer;
  final void Function(int index) selectTab;
  final VoidCallback openAddTransaction;
  final VoidCallback openAddGoal;
  final VoidCallback clearRecentActivity;
  final VoidCallback clearAllGoals;

  static AppShellScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppShellScope>();
    assert(scope != null, 'AppShellScope not found');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppShellScope oldWidget) => true;
}
