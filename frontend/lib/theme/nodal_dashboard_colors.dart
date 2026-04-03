import 'package:flutter/material.dart';

/// NODAL dashboard palette (home + shell).
abstract final class NodalDashboardColors {
  static const Color bg = Color(0xFF0A0E17);
  static const Color mint = Color(0xFF55EFB6);
  static const Color teal = Color(0xFF4FD1C5);
  static const Color card = Color(0xFF161B22);
  static const Color track = Color(0xFF2A3444);

  /// Labels / secondary text — matches [Colors.grey] shade 400.
  static final Color labelGray = Colors.grey[400]!;

  /// Budget arc animates to this fraction (25%) over 1.5s on load.
  static const double budgetArcTargetFraction = 0.25;
}
