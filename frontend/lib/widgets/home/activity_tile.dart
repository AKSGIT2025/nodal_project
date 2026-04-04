import 'package:flutter/material.dart';

import '../../models/transaction_model.dart';
import '../../theme/nodal_dashboard_colors.dart';

/// One row in Recent Activity.
class ActivityTransaction {
  const ActivityTransaction({
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.leading,
    this.positive = false,
  });

  final String title;
  final String subtitle;
  final String amount;
  final IconData leading;
  final bool positive;

  factory ActivityTransaction.fromModel(TransactionModel m, {IconData? leadingOverride}) {
    final amountStr = m.isIncome
        ? '+₹${_formatInr(m.amount)}'
        : '-₹${_formatInr(m.amount)}';
    return ActivityTransaction(
      title: m.title,
      subtitle: _buildSubtitle(m),
      amount: amountStr,
      leading: leadingOverride ?? _iconForCategory(m.category),
      positive: m.isIncome,
    );
  }

  static String _formatInr(double v) {
    if (v == v.roundToDouble()) return v.toInt().toString();
    return v.toStringAsFixed(2);
  }

  static String _buildSubtitle(TransactionModel m) {
    final cat = m.category;
    final tail = _relativeWhenLabel(m.date);
    return '$cat • $tail';
  }

  static String _relativeWhenLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(d.year, d.month, d.day);
    if (day == today) {
      final h = d.hour;
      final min = d.minute.toString().padLeft(2, '0');
      final am = h < 12;
      final h12 = h % 12 == 0 ? 12 : h % 12;
      return '$h12:$min ${am ? 'AM' : 'PM'}';
    }
    if (day == today.subtract(const Duration(days: 1))) {
      return 'Yesterday';
    }
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${months[d.month - 1]} ${d.day}, ${d.year}';
  }

  static IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'housing':
        return Icons.receipt_long_outlined;
      case 'travel':
        return Icons.directions_bus_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'stationary':
      case 'stationery':
        return Icons.edit_outlined;
      case 'misc':
        return Icons.category_outlined;
      default:
        return Icons.receipt_long_outlined;
    }
  }
}

/// Activity row — Material + InkWell; outer [AnimatedContainer] scale on press.
class ActivityTile extends StatefulWidget {
  const ActivityTile({
    super.key,
    required this.data,
    this.opacity = 1,
    this.onLongPress,
  });

  final ActivityTransaction data;
  final double opacity;
  final VoidCallback? onLongPress;

  @override
  State<ActivityTile> createState() => _ActivityTileState();
}

class _ActivityTileState extends State<ActivityTile> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final amountColor = widget.data.positive ? NodalDashboardColors.teal : Colors.white;
    final scale = _pressed ? 0.98 : 1.0;

    return Opacity(
      opacity: widget.opacity.clamp(0.0, 1.0),
      child: MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Listener(
          onPointerDown: (_) => setState(() => _pressed = true),
          onPointerUp: (_) => setState(() => _pressed = false),
          onPointerCancel: (_) => setState(() => _pressed = false),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {},
                onLongPress: widget.onLongPress,
                splashColor: NodalDashboardColors.teal.withValues(alpha: 0.12),
                highlightColor: NodalDashboardColors.mint.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: _hover ? const Color(0xFF1C2638) : NodalDashboardColors.card,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: _hover ? 0.12 : 0.06),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.22),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: const Color(0xFF1A2434),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(widget.data.leading, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.data.title,
                                style: textTheme.bodyLarge?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ) ??
                                    const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                widget.data.subtitle,
                                style: textTheme.bodySmall?.copyWith(
                                      color: NodalDashboardColors.labelGray,
                                    ) ??
                                    TextStyle(color: NodalDashboardColors.labelGray),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          widget.data.amount,
                          style: textTheme.bodyLarge?.copyWith(
                                color: amountColor,
                                fontWeight: FontWeight.w700,
                              ) ??
                              TextStyle(
                                color: amountColor,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
