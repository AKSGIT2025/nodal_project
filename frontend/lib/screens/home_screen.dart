import 'package:flutter/material.dart';

import '../theme/nodal_dashboard_colors.dart';
import '../widgets/home/activity_tile.dart';
import '../widgets/home/budget_arc.dart';
import '../widgets/home/split_bill_card.dart';

/// NODAL Home — scrollable dashboard body only (shell owns [Scaffold] + FAB + bottom bar).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  /// Back-compat for shell / routes that reference `HomeScreen.*`.
  static const Color bg = NodalDashboardColors.bg;
  static const Color mint = NodalDashboardColors.mint;
  static const Color teal = NodalDashboardColors.teal;
  static const Color card = NodalDashboardColors.card;
  static Color get labelGray => NodalDashboardColors.labelGray;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _amountPulse;

  late final AnimationController _staggerController;
  late final List<Animation<double>> _itemFades;

  static final List<ActivityTransaction> _transactions = [
    const ActivityTransaction(
      title: 'Urban Store',
      subtitle: 'Shopping • 2:40 PM',
      amount: '-₹120',
      leading: Icons.shopping_bag_outlined,
    ),
    const ActivityTransaction(
      title: 'Rent Payment',
      subtitle: 'Housing • Yesterday',
      amount: '-₹800',
      leading: Icons.receipt_long_rounded,
    ),
    const ActivityTransaction(
      title: 'Salary Credit',
      subtitle: 'Income • Aug 01',
      amount: '+₹4,500',
      leading: Icons.south_west_rounded,
      positive: true,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
    _amountPulse = Tween<double>(begin: 0.98, end: 1.02).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _itemFades = List.generate(_transactions.length, (i) {
      return Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(
          parent: _staggerController,
          curve: Interval(
            0.05 + i * 0.12,
            0.45 + i * 0.12,
            curve: Curves.easeOut,
          ),
        ),
      );
    });
    _staggerController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ColoredBox(
      color: NodalDashboardColors.bg,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              MediaQuery.paddingOf(context).top + 8,
              16,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: _HomeHeader(textTheme: textTheme),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _BudgetInsightRow(
                textTheme: textTheme,
                amountPulse: _amountPulse,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _SplitBillBlock(textTheme: textTheme),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
            sliver: SliverToBoxAdapter(
              child: _RecentActivityHeader(textTheme: textTheme),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
            sliver: SliverToBoxAdapter(
              child: AnimatedBuilder(
                animation: _staggerController,
                builder: (context, _) {
                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _transactions.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      return ActivityTile(
                        data: _transactions[index],
                        opacity: _itemFades[index].value,
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: kToolbarHeight,
      child: Row(
        children: [
          _HeaderIconButton(
            icon: Icons.menu_rounded,
            color: NodalDashboardColors.mint,
            onPressed: () {},
          ),
          Expanded(
            child: Text(
              'NODAL',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    fontSize: 19,
                  ) ??
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.4,
                    fontSize: 19,
                  ),
            ),
          ),
          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            color: Colors.white.withValues(alpha: 0.92),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
          const _ProfileAvatar(),
        ],
      ),
    );
  }
}

class _HeaderIconButton extends StatefulWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  State<_HeaderIconButton> createState() => _HeaderIconButtonState();
}

class _HeaderIconButtonState extends State<_HeaderIconButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: IconButton(
        onPressed: widget.onPressed,
        splashRadius: 22,
        onHover: (v) => setState(() => _hover = v),
        icon: AnimatedScale(
          scale: _hover ? 1.06 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          child: Icon(
            widget.icon,
            color: Color.lerp(
                  widget.color,
                  NodalDashboardColors.teal,
                  _hover ? 0.25 : 0,
                ) ??
                widget.color,
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatefulWidget {
  const _ProfileAvatar();

  @override
  State<_ProfileAvatar> createState() => _ProfileAvatarState();
}

class _ProfileAvatarState extends State<_ProfileAvatar> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: _hover ? NodalDashboardColors.teal.withValues(alpha: 0.85) : Colors.transparent,
            width: 2,
          ),
        ),
        child: CircleAvatar(
          radius: 18,
          backgroundColor: NodalDashboardColors.card,
          backgroundImage: const NetworkImage(
            'https://i.pinimg.com/736x/15/0f/a8/150fa8800b0a0d5633abc1d1c4db3d87.jpg',
          ),
        ),
      ),
    );
  }
}

class _BudgetInsightRow extends StatelessWidget {
  const _BudgetInsightRow({
    required this.textTheme,
    required this.amountPulse,
  });

  final TextTheme textTheme;
  final Animation<double> amountPulse;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 11,
          child: BudgetArcCard(
            textTheme: textTheme,
            amountPulse: amountPulse,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 10,
          child: _WeeklyInsightPanel(textTheme: textTheme),
        ),
      ],
    );
  }
}

class _WeeklyInsightPanel extends StatefulWidget {
  const _WeeklyInsightPanel({required this.textTheme});

  final TextTheme textTheme;

  @override
  State<_WeeklyInsightPanel> createState() => _WeeklyInsightPanelState();
}

class _WeeklyInsightPanelState extends State<_WeeklyInsightPanel> {
  int? _hoverRow;

  @override
  Widget build(BuildContext context) {
    const rows = [
      ('Food', '₹800'),
      ('Travel', '₹300'),
      ('Misc', '₹400'),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: NodalDashboardColors.card,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.28),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'WEEKLY INSIGHT',
            style: widget.textTheme.labelSmall?.copyWith(
                  color: NodalDashboardColors.mint,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  fontSize: 10,
                ) ??
                const TextStyle(
                  fontSize: 10,
                  color: NodalDashboardColors.mint,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < rows.length; i++) ...[
            _row(rows[i].$1, rows[i].$2, i),
            if (i < rows.length - 1)
              Divider(
                height: 1,
                thickness: 1,
                color: Colors.white.withValues(alpha: 0.08),
              ),
          ],
        ],
      ),
    );
  }

  Widget _row(String label, String value, int index) {
    final hovered = _hoverRow == index;
    return MouseRegion(
      onEnter: (_) => setState(() => _hoverRow = index),
      onExit: (_) => setState(() => _hoverRow = null),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        decoration: BoxDecoration(
          color: hovered ? Colors.white.withValues(alpha: 0.06) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: widget.textTheme.bodyMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ) ??
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            Text(
              value,
              style: widget.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ) ??
                  const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplitBillBlock extends StatelessWidget {
  const _SplitBillBlock({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Split Bill',
          style: textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ) ??
              const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ),
        ),
        const SizedBox(height: 12),
        const SplitBillCard(),
      ],
    );
  }
}

class _RecentActivityHeader extends StatefulWidget {
  const _RecentActivityHeader({required this.textTheme});

  final TextTheme textTheme;

  @override
  State<_RecentActivityHeader> createState() => _RecentActivityHeaderState();
}

class _RecentActivityHeaderState extends State<_RecentActivityHeader> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Recent Activity',
          style: widget.textTheme.titleLarge?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ) ??
              const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ),
        ),
        MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () {},
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeInOut,
              style: TextStyle(
                color: Color.lerp(
                  NodalDashboardColors.teal,
                  NodalDashboardColors.mint,
                  _hover ? 0.35 : 0,
                ),
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 0.8,
                decoration: _hover ? TextDecoration.underline : TextDecoration.none,
                decorationColor: NodalDashboardColors.teal,
              ),
              child: const Text('VIEW ALL'),
            ),
          ),
        ),
      ],
    );
  }
}
