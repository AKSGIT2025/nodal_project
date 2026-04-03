import 'package:flutter/material.dart';

import '../theme/nodal_dashboard_colors.dart';

/// Persistent bottom navigation: Home, Coach, Goals, Profile — NODAL dashboard.
class NodalBottomNavigationBar extends StatelessWidget {
  const NodalBottomNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: NodalDashboardColors.bg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            const itemCount = 4;
            final itemW = w / itemCount;

            return Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.bottomCenter,
                children: [
                  Row(
                    children: [
                      for (var i = 0; i < itemCount; i++)
                        Expanded(
                          child: _NavDestination(
                            index: i,
                            selected: selectedIndex == i,
                            onTap: () => onDestinationSelected(i),
                          ),
                        ),
                    ],
                  ),
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeInOut,
                    left: itemW * selectedIndex + itemW / 2 - 14,
                    bottom: 2,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 220),
                      opacity: 1,
                      child: Container(
                        width: 28,
                        height: 3,
                        decoration: BoxDecoration(
                          color: NodalDashboardColors.mint,
                          borderRadius: BorderRadius.circular(2),
                          boxShadow: [
                            BoxShadow(
                              color: NodalDashboardColors.mint.withValues(alpha: 0.45),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NavDestination extends StatefulWidget {
  const _NavDestination({
    required this.index,
    required this.selected,
    required this.onTap,
  });

  final int index;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_NavDestination> createState() => _NavDestinationState();
}

class _NavDestinationState extends State<_NavDestination> {
  bool _hover = false;

  IconData _icon() {
    switch (widget.index) {
      case 0:
        return widget.selected ? Icons.home_rounded : Icons.home_outlined;
      case 1:
        return widget.selected ? Icons.psychology_rounded : Icons.psychology_outlined;
      case 2:
        return widget.selected ? Icons.track_changes_rounded : Icons.track_changes_outlined;
      case 3:
        return widget.selected ? Icons.person_rounded : Icons.person_outline_outlined;
      default:
        return Icons.circle_outlined;
    }
  }

  String _label() {
    switch (widget.index) {
      case 0:
        return 'HOME';
      case 1:
        return 'COACH';
      case 2:
        return 'GOALS';
      case 3:
        return 'PERSON';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.selected;
    final color = active
        ? NodalDashboardColors.mint
        : (Color.lerp(
              Colors.white.withValues(alpha: 0.55),
              NodalDashboardColors.teal,
              _hover ? 0.85 : 0,
            ) ??
            Colors.white54);

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          splashColor: NodalDashboardColors.teal.withValues(alpha: 0.12),
          highlightColor: NodalDashboardColors.mint.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOut,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFF252D38)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(_icon(), color: color, size: 26),
                ),
                const SizedBox(height: 4),
                Text(
                  _label(),
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6,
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
