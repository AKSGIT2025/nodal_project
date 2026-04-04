import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/nodal_dashboard_colors.dart';

/// Mint [FloatingActionButton] with a slow, subtle pulsing shadow (loops).
class NodalHomeFab extends StatefulWidget {
  const NodalHomeFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<NodalHomeFab> createState() => _NodalHomeFabState();
}

class _NodalHomeFabState extends State<NodalHomeFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shadowPulse;

  @override
  void initState() {
    super.initState();
    _shadowPulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _shadowPulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _shadowPulse,
      builder: (context, child) {
        final t = _shadowPulse.value;
        final blur = 10 + 10 * math.sin(t * math.pi * 2);
        final spread = 0.5 + 1.5 * t;
        final alpha = 0.22 + 0.18 * t;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: NodalDashboardColors.mint.withValues(alpha: alpha),
                blurRadius: blur,
                spreadRadius: spread,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        );
      },
      child: FloatingActionButton(
        onPressed: widget.onPressed,
        elevation: 4,
        focusElevation: 6,
        hoverElevation: 8,
        highlightElevation: 8,
        backgroundColor: NodalDashboardColors.mint,
        foregroundColor: Colors.black87,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add_rounded, size: 30, color: Colors.white),
      ),
    );
  }
}
