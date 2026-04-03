import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../theme/nodal_dashboard_colors.dart';

/// Full 360° budget ring (donut) with animated mint stroke (TweenAnimationBuilder).
class BudgetArcCard extends StatelessWidget {
  const BudgetArcCard({
    super.key,
    required this.textTheme,
    required this.amountPulse,
  });

  final TextTheme textTheme;
  final Animation<double> amountPulse;

  static const double _ringSize = 180;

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

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: NodalDashboardColors.card,
        borderRadius: BorderRadius.circular(16),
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
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: NodalDashboardColors.budgetArcTargetFraction),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            builder: (context, progress, _) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: FullCircleProgressPainter(
                        progress: progress.clamp(0.0, 1.0),
                        trackColor: NodalDashboardColors.track,
                        progressColor: NodalDashboardColors.mint,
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
                          '₹1,500',
                          style: textTheme.headlineSmall?.copyWith(
                                color: NodalDashboardColors.teal,
                                fontWeight: FontWeight.w800,
                                fontSize: 28,
                              ) ??
                              const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: NodalDashboardColors.teal,
                              ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'BUDGET: ₹6K',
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
              );
            },
          ),
        ),
      ),
    );
  }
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
