import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/nodal_dashboard_colors.dart';

/// Full 360° budget ring — [remainingFraction] is share of total budget left (1.0 = 100%).
class BudgetArcCard extends StatelessWidget {
  const BudgetArcCard({
    super.key,
    required this.textTheme,
    required this.amountPulse,
    required this.totalBudgetMonthly,
    required this.remainingAmount,
    required this.remainingFraction,
    this.budgetDepleted = false,
  });

  final TextTheme textTheme;
  final Animation<double> amountPulse;

  /// Income − savings goal (total spend pool).
  final double totalBudgetMonthly;

  /// What is left after expenses (≥ 0).
  final double remainingAmount;

  /// 0…1, typically [remainingAmount] / [totalBudgetMonthly].
  final double remainingFraction;

  /// When true, ring and amounts use alert red (budget exhausted).
  final bool budgetDepleted;

  static const double _ringSize = 180;
  static const Color _alertRed = Color(0xFFE85D5D);
  static const Color _alertRedLight = Color(0xFFFF8A8A);

  @override
  Widget build(BuildContext context) {
    final labelStyle = textTheme.labelSmall?.copyWith(
          color: NodalDashboardColors.labelGray,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
          fontSize: 10,
        ) ??
        TextStyle(
          fontSize: 10,
          color: NodalDashboardColors.labelGray,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.0,
        );

    final ringColor = budgetDepleted ? _alertRed : NodalDashboardColors.mint;
    final centerColor = budgetDepleted ? _alertRedLight : NodalDashboardColors.teal;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: NodalDashboardColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: budgetDepleted ? _alertRed.withValues(alpha: 0.45) : Colors.transparent,
          width: budgetDepleted ? 1.5 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: SizedBox(
          width: _ringSize,
          height: _ringSize,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: FullCircleProgressPainter(
                    progress: remainingFraction.clamp(0.0, 1.0),
                    trackColor: NodalDashboardColors.track,
                    progressColor: ringColor,
                    strokeWidth: 12,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('REMAINING', style: labelStyle),
                  const SizedBox(height: 6),
                  ScaleTransition(
                    scale: amountPulse,
                    child: Text(
                      '₹${_formatBudgetInr(remainingAmount)}',
                      style: textTheme.headlineSmall?.copyWith(
                            color: centerColor,
                            fontWeight: FontWeight.w800,
                            fontSize: 28,
                          ) ??
                          TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: centerColor,
                          ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'BUDGET: ${_formatBudgetLabel(totalBudgetMonthly)}',
                    style: textTheme.labelSmall?.copyWith(
                          color: NodalDashboardColors.labelGray,
                          letterSpacing: 0.4,
                          fontSize: 11,
                        ) ??
                        TextStyle(
                          fontSize: 11,
                          color: NodalDashboardColors.labelGray,
                          letterSpacing: 0.4,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatBudgetInr(double v) {
  final n = v.round();
  final s = n.toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final fromEnd = s.length - i;
    if (i > 0 && fromEnd % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

String _formatBudgetLabel(double v) {
  final n = v.round();
  if (n >= 100000) return '₹${(n / 100000).toStringAsFixed(n % 100000 == 0 ? 0 : 1)}L';
  if (n >= 1000) {
    final k = n / 1000;
    final kStr = k == k.roundToDouble() ? k.toInt().toString() : k.toStringAsFixed(1);
    return '₹${kStr}K';
  }
  return '₹$n';
}

/// Full circle track and clockwise progress from 12 o'clock (-pi/2).
class FullCircleProgressPainter extends CustomPainter {
  FullCircleProgressPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color trackColor;
  final Color progressColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - strokeWidth / 2;

    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const start = -math.pi / 2;
    const fullSweep = 2 * math.pi;

    canvas.drawArc(rect, start, fullSweep, false, trackPaint);

    final sweep = fullSweep * progress.clamp(0.0, 1.0);
    if (sweep > 0) {
      canvas.drawArc(rect, start, sweep, false, progressPaint);
    }
  }

  @override
  bool shouldRepaint(covariant FullCircleProgressPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
