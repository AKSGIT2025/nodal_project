import 'package:flutter/material.dart';

import '../../theme/nodal_dashboard_colors.dart';

/// Split Bill — Material + InkWell ripple; outer [AnimatedContainer] scale on press.
class SplitBillCard extends StatefulWidget {
  const SplitBillCard({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  State<SplitBillCard> createState() => _SplitBillCardState();
}

class _SplitBillCardState extends State<SplitBillCard> {
  bool _hover = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final lift = _pressed ? 0.0 : (_hover ? -2.0 : 0.0);
    final bg = Color.lerp(
      NodalDashboardColors.card,
      const Color(0xFF1C2433),
      _hover ? 1.0 : 0.0,
    )!;

    final scale = _pressed ? 0.98 : 1.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      cursor: SystemMouseCursors.click,
      child: Listener(
        onPointerDown: (_) => setState(() => _pressed = true),
        onPointerUp: (_) => setState(() => _pressed = false),
        onPointerCancel: (_) => setState(() => _pressed = false),
        child: Transform.translate(
          offset: Offset(0, lift),
          child: Transform.scale(
            scale: scale,
            alignment: Alignment.center,
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: widget.onTap,
                splashColor: NodalDashboardColors.teal.withValues(alpha: 0.12),
                highlightColor: NodalDashboardColors.mint.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOut,
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: _hover ? 0.45 : 0.32),
                        blurRadius: _hover ? 20 : 14,
                        offset: Offset(0, _hover ? 10 : 6),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: NodalDashboardColors.teal.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.person_add_alt_1_rounded,
                            color: NodalDashboardColors.teal,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            'Split a new bill',
                            style: textTheme.bodyLarge?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ) ??
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: Colors.white.withValues(alpha: 0.85),
                          size: 26,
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
