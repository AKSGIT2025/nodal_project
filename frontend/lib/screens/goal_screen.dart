import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/goal_model.dart';
import '../theme/nodal_dashboard_colors.dart';
import '../widgets/app_shell_scope.dart';
import '../widgets/nodal_bottom_navigation_bar.dart';

const Color _kMatteBlack = Color(0xFF05070C);
const Color _kSheetBg = Color(0xFF0A0E17);
const Color _kFieldBg = Color(0xFF161B22);

Future<void> showAddGoalModal(
  BuildContext context, {
  required void Function(GoalModel) onGoalAdded,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) {
      return FractionallySizedBox(
        heightFactor: 0.92,
        child: Container(
          decoration: const BoxDecoration(
            color: _kSheetBg,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: _AddGoalSheet(onGoalAdded: onGoalAdded),
        ),
      );
    },
  );
}

/// NODAL Goals — scrollable goal cards with nav + FAB on this tab’s [Scaffold].
class GoalScreen extends StatefulWidget {
  const GoalScreen({
    super.key,
    required this.shellTabIndex,
    required this.onTabSelected,
  });

  final int shellTabIndex;
  final ValueChanged<int> onTabSelected;

  @override
  State<GoalScreen> createState() => GoalScreenState();
}

class GoalScreenState extends State<GoalScreen> with TickerProviderStateMixin {
  late final AnimationController _bgShiftController;
  late final AnimationController _pageEnterController;
  late final AnimationController _fabGlowController;

  // ==========================================
  // TODO: BACKEND - Replace seed list with data from API / local repository; sync on pull-to-refresh.
  late List<GoalModel> _activeGoals;

  // ==========================================
  // TODO: BACKEND - Set true before fetch; false in finally — drives shimmer / progress overlay.
  bool _loadingGoals = false; // ignore: prefer_final_fields

  @override
  void initState() {
    super.initState();
    _activeGoals = List<GoalModel>.from(GoalScreenState._seedGoals);

    // ==========================================
    // TODO: BACKEND - Trigger initial GET /goals (or equivalent); assign `_goals` and clear `_loadingGoals` when done.
    _bgShiftController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 22),
    )..repeat(reverse: true);

    _pageEnterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 960),
    );

    _fabGlowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pageEnterController.forward();
    });
  }

  static final List<GoalModel> _seedGoals = [
    GoalModel(
      id: 'g_watch',
      name: 'New Watch',
      itemDescription: '',
      targetAmount: 2308,
      savedAmount: 1500,
      targetDate: DateTime(2026, 5, 2),
      layout: GoalCardLayout.newWatch,
    ),
    // ==========================================
    // TODO: BACKEND - Map server fields → amounts, dates, layout / card variant.
    GoalModel(
      id: 'g_fund',
      name: 'Emergency Fund',
      itemDescription: '',
      targetAmount: 100000,
      savedAmount: 90000,
      targetDate: DateTime(2026, 7, 1),
      layout: GoalCardLayout.emergencyFund,
    ),
  ];

  @override
  void dispose() {
    _bgShiftController.dispose();
    _pageEnterController.dispose();
    _fabGlowController.dispose();
    super.dispose();
  }

  void _onFabPressed() {
    HapticFeedback.mediumImpact();
    openAddGoalModal();
  }

  /// Called from shell drawer / shortcuts.
  void openAddGoalModal() {
    showAddGoalModal(
      context,
      onGoalAdded: (GoalModel model) {
        setState(() => _activeGoals.insert(0, model));
      },
    );
  }

  void removeGoal(String id) {
    setState(() => _activeGoals.removeWhere((g) => g.id == id));
  }

  double _snackBarBottomMargin(BuildContext context) {
    final pad = MediaQuery.paddingOf(context).bottom;
    return pad + kBottomNavigationBarHeight + 12;
  }

  Future<void> _showRemoveGoalDialog(GoalModel goal) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NodalDashboardColors.card,
        title: const Text(
          'Remove goal?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Remove "${goal.name}" from your goals?',
          style: const TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final i = _activeGoals.indexWhere((g) => g.id == goal.id);
    if (i < 0) return;
    final removed = _activeGoals[i];
    setState(() => _activeGoals.removeAt(i));
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed "${removed.name}"'),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, _snackBarBottomMargin(context)),
        action: SnackBarAction(
          label: 'Undo',
          textColor: NodalDashboardColors.mint,
          onPressed: () {
            if (!mounted) return;
            setState(() {
              final at = i.clamp(0, _activeGoals.length);
              _activeGoals.insert(at, removed);
            });
          },
        ),
      ),
    );
  }

  void clearAllGoals() {
    setState(() => _activeGoals.clear());
  }

  void _onGoalCardTap(GoalModel goal) {
    // ==========================================
    // TODO: BACKEND - Open detail or edit goal; sync mutations via PATCH/PUT; refresh from server on pop.
    HapticFeedback.lightImpact();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: NodalDashboardColors.bg,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: NodalDashboardColors.bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: _GoalHeaderIconButton(
          icon: Icons.menu_rounded,
          color: NodalDashboardColors.mint,
          onPressed: () => AppShellScope.of(context).openDrawer(),
        ),
        centerTitle: true,
        title: Text(
          'NODAL',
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
        actions: [
          _GoalHeaderIconButton(
            icon: Icons.notifications_none_rounded,
            color: Colors.white.withValues(alpha: 0.92),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
          const _GoalProfileAvatar(),
        ],
      ),
      body: AnimatedBuilder(
        animation: _bgShiftController,
        builder: (context, _) {
          final t = Curves.easeInOut.transform(_bgShiftController.value);
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(NodalDashboardColors.bg, _kMatteBlack, t)!,
                  Color.lerp(_kMatteBlack, NodalDashboardColors.bg, 0.65 + 0.35 * t)!,
                ],
              ),
            ),
            child: SafeArea(
              top: false,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  if (_loadingGoals)
                    SliverToBoxAdapter(
                      child: LinearProgressIndicator(
                        minHeight: 2,
                        color: NodalDashboardColors.mint,
                        backgroundColor: Colors.white.withValues(alpha: 0.08),
                      ),
                    ),
                  SliverToBoxAdapter(
                    child: _staggered(
                      step: 0,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'GOALS',
                            style: textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.8,
                                ) ??
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 28,
                                  letterSpacing: 0.8,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final goal = _activeGoals[index];
                        final step = index + 1;
                        void onRemoveLongPress() {
                          HapticFeedback.mediumImpact();
                          _showRemoveGoalDialog(goal);
                        }

                        return _staggered(
                          step: step,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              16,
                              index == 0 ? 8 : 16,
                              16,
                              0,
                            ),
                            child: switch (goal.layout) {
                              GoalCardLayout.newWatch => _NewWatchGoalCard(
                                  goal: goal,
                                  onTap: () => _onGoalCardTap(goal),
                                  onLongPress: onRemoveLongPress,
                                ),
                              GoalCardLayout.emergencyFund => _EmergencyFundGoalCard(
                                  goal: goal,
                                  onTap: () => _onGoalCardTap(goal),
                                  onLongPress: onRemoveLongPress,
                                ),
                              GoalCardLayout.standard => _StandardGoalCard(
                                  goal: goal,
                                  onTap: () => _onGoalCardTap(goal),
                                  onLongPress: onRemoveLongPress,
                                ),
                            },
                          ),
                        );
                      },
                      childCount: _activeGoals.length,
                    ),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 108)),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: _PulsingGoalFab(onPressed: _onFabPressed, animation: _fabGlowController),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NodalBottomNavigationBar(
        selectedIndex: widget.shellTabIndex,
        onDestinationSelected: widget.onTabSelected,
      ),
    );
  }

  Widget _staggered({required int step, required Widget child}) {
    return AnimatedBuilder(
      animation: _pageEnterController,
      builder: (context, _) {
        final start = step * 0.16;
        final end = (start + 0.52).clamp(0.0, 1.0);
        final v = _pageEnterController.value;
        final local = end > start ? ((v - start) / (end - start)).clamp(0.0, 1.0) : v;
        final curved = Curves.easeOutCubic.transform(local);
        return Opacity(
          opacity: curved,
          child: Transform.translate(
            offset: Offset(0, 14 * (1 - curved)),
            child: child,
          ),
        );
      },
    );
  }
}

String _formatGoalMonthDay(DateTime d) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  return '${d.day} ${months[d.month - 1]}';
}

String _formatInrInt(double amount) {
  var n = amount.round();
  final neg = n < 0;
  n = n.abs();
  final digits = n.toString();
  if (digits.length <= 3) {
    return '${neg ? '-' : ''}₹$digits';
  }
  final last3 = digits.substring(digits.length - 3);
  var head = digits.substring(0, digits.length - 3);
  final segments = <String>[last3];
  while (head.length > 2) {
    segments.insert(0, head.substring(head.length - 2));
    head = head.substring(0, head.length - 2);
  }
  if (head.isNotEmpty) {
    segments.insert(0, head);
  }
  return '${neg ? '-' : ''}₹${segments.join(',')}';
}

// --- App bar pieces (match Home) --------------------------------------------

class _GoalHeaderIconButton extends StatefulWidget {
  const _GoalHeaderIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  @override
  State<_GoalHeaderIconButton> createState() => _GoalHeaderIconButtonState();
}

class _GoalHeaderIconButtonState extends State<_GoalHeaderIconButton> {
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

class _GoalProfileAvatar extends StatefulWidget {
  const _GoalProfileAvatar();

  @override
  State<_GoalProfileAvatar> createState() => _GoalProfileAvatarState();
}

class _GoalProfileAvatarState extends State<_GoalProfileAvatar> {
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

// --- Pressable goal tile -----------------------------------------------------

class _GoalPressableSurface extends StatefulWidget {
  const _GoalPressableSurface({
    required this.borderRadius,
    required this.onTap,
    this.onLongPress,
    required this.child,
  });

  final BorderRadius borderRadius;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget child;

  @override
  State<_GoalPressableSurface> createState() => _GoalPressableSurfaceState();
}

class _GoalPressableSurfaceState extends State<_GoalPressableSurface> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final s = _down ? 0.98 : 1.0;
    return Transform(
      transform: Matrix4.diagonal3Values(s, s, 1),
      alignment: Alignment.center,
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onLongPress: widget.onLongPress,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          splashColor: NodalDashboardColors.teal.withValues(alpha: 0.14),
          highlightColor: NodalDashboardColors.mint.withValues(alpha: 0.06),
          borderRadius: widget.borderRadius,
          child: widget.child,
        ),
      ),
    );
  }
}

// --- New Watch card ----------------------------------------------------------

class _NewWatchGoalCard extends StatelessWidget {
  const _NewWatchGoalCard({
    required this.goal,
    required this.onTap,
    this.onLongPress,
  });

  final GoalModel goal;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  static const _cardRadius = 20.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const borderR = BorderRadius.all(Radius.circular(_cardRadius));

    return _GoalPressableSurface(
      borderRadius: borderR,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        key: ValueKey(goal.id),
        decoration: BoxDecoration(
          color: NodalDashboardColors.card,
          borderRadius: borderR,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: textTheme.titleMedium?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ON TRACK',
                          style: textTheme.labelSmall?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                fontSize: 11,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: NodalDashboardColors.mint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.apartment_rounded,
                      color: NodalDashboardColors.mint,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // ==========================================
              // TODO: BACKEND - Bind progress & label values from `goal` (replace 0→0.65 & 0→65 animations).
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress',
                    style: textTheme.labelMedium?.copyWith(
                          color: NodalDashboardColors.labelGray,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: goal.progressPercent.toDouble()),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) {
                      return Text(
                        '${v.round()}%',
                        style: textTheme.titleSmall?.copyWith(
                              color: NodalDashboardColors.mint,
                              fontWeight: FontWeight.w800,
                            ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: goal.progressFraction),
                duration: const Duration(milliseconds: 1100),
                curve: Curves.easeOutCubic,
                builder: (context, frac, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 10,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: frac.clamp(0.0, 1.0),
                              alignment: Alignment.centerLeft,
                              child: const ColoredBox(color: NodalDashboardColors.mint),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SAVED',
                          style: textTheme.labelSmall?.copyWith(
                                color: NodalDashboardColors.labelGray,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 6),
                        // ==========================================
                        // TODO: BACKEND - Bind saved principal from `goal` / ledger (replace IntTween end 1500).
                        TweenAnimationBuilder<int>(
                          tween: IntTween(begin: 0, end: goal.savedAmount.round()),
                          duration: const Duration(milliseconds: 1200),
                          curve: Curves.easeOutCubic,
                          builder: (context, v, _) {
                            return Text(
                              '$v',
                              style: textTheme.titleLarge?.copyWith(
                                    color: NodalDashboardColors.mint,
                                    fontWeight: FontWeight.w800,
                                  ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'TARGET DATE',
                          style: textTheme.labelSmall?.copyWith(
                                color: NodalDashboardColors.labelGray,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 6),
                        // ==========================================
                        // TODO: BACKEND - Bind target date from `goal` / API (e.g. formatted locale string).
                        Text(
                          _formatGoalMonthDay(goal.targetDate),
                          style: textTheme.titleLarge?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      NodalDashboardColors.teal.withValues(alpha: 0.12),
                      NodalDashboardColors.teal.withValues(alpha: 0.06),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: NodalDashboardColors.teal.withValues(alpha: 0.22),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 2),
                      child: Icon(
                        Icons.lightbulb_outline_rounded,
                        color: NodalDashboardColors.mint,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          style: textTheme.bodySmall?.copyWith(
                                color: NodalDashboardColors.teal,
                                height: 1.45,
                                fontWeight: FontWeight.w500,
                              ),
                          children: const [
                            TextSpan(text: 'Saving an extra '),
                            TextSpan(
                              text: '₹100',
                              style: TextStyle(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(text: '/month cuts '),
                            TextSpan(
                              text: '1 month',
                              style: TextStyle(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            TextSpan(text: ' off this goal.'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- User-created (standard) goal card ---------------------------------------

class _StandardGoalCard extends StatelessWidget {
  const _StandardGoalCard({
    required this.goal,
    required this.onTap,
    this.onLongPress,
  });

  final GoalModel goal;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  static const _cardRadius = 20.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const borderR = BorderRadius.all(Radius.circular(_cardRadius));

    return _GoalPressableSurface(
      borderRadius: borderR,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        key: ValueKey(goal.id),
        decoration: BoxDecoration(
          color: NodalDashboardColors.card,
          borderRadius: borderR,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: textTheme.titleMedium?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                        ),
                        if (goal.itemDescription.trim().isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            goal.itemDescription,
                            style: textTheme.bodySmall?.copyWith(
                                  color: NodalDashboardColors.labelGray,
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: NodalDashboardColors.mint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.flag_rounded,
                      color: NodalDashboardColors.mint,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Progress',
                    style: textTheme.labelMedium?.copyWith(
                          color: NodalDashboardColors.labelGray,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  Text(
                    '${goal.progressPercent}%',
                    style: textTheme.titleSmall?.copyWith(
                          color: NodalDashboardColors.mint,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox(
                  height: 10,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: goal.progressFraction.clamp(0.0, 1.0),
                          alignment: Alignment.centerLeft,
                          child: const ColoredBox(color: NodalDashboardColors.mint),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SAVED',
                          style: textTheme.labelSmall?.copyWith(
                                color: NodalDashboardColors.labelGray,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatInrInt(goal.savedAmount),
                          style: textTheme.titleLarge?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'TARGET',
                          style: textTheme.labelSmall?.copyWith(
                                color: NodalDashboardColors.labelGray,
                                letterSpacing: 0.8,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _formatInrInt(goal.targetAmount),
                          style: textTheme.titleLarge?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatGoalMonthDay(goal.targetDate),
                          style: textTheme.bodySmall?.copyWith(
                                color: NodalDashboardColors.labelGray,
                              ),
                        ),
                      ],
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

// --- Emergency Fund card -----------------------------------------------------

class _EmergencyFundGoalCard extends StatelessWidget {
  const _EmergencyFundGoalCard({
    required this.goal,
    required this.onTap,
    this.onLongPress,
  });

  final GoalModel goal;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  static const _cardRadius = 20.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const borderR = BorderRadius.all(Radius.circular(_cardRadius));

    return _GoalPressableSurface(
      borderRadius: borderR,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        key: ValueKey(goal.id),
        decoration: BoxDecoration(
          color: NodalDashboardColors.card,
          borderRadius: borderR,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.35),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: textTheme.titleMedium?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                                fontSize: 18,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'NEAR COMPLETION',
                          style: textTheme.labelSmall?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.0,
                                fontSize: 11,
                              ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: NodalDashboardColors.mint.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Icon(
                      Icons.shield_rounded,
                      color: NodalDashboardColors.mint,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // ==========================================
              // TODO: BACKEND - Bind readiness bar & percentages from `goal` (replace 0.9 / 90 tweens).
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'CURRENT READINESS',
                    style: textTheme.labelSmall?.copyWith(
                          color: NodalDashboardColors.labelGray,
                          letterSpacing: 0.6,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                  ),
                  TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: goal.progressPercent.toDouble()),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, v, _) {
                      return Text(
                        '${v.round()}%',
                        style: textTheme.titleSmall?.copyWith(
                              color: NodalDashboardColors.mint,
                              fontWeight: FontWeight.w800,
                            ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
              LayoutBuilder(
                builder: (context, constraints) {
                  return TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: goal.progressFraction),
                    duration: const Duration(milliseconds: 1100),
                    curve: Curves.easeOutCubic,
                    builder: (context, frac, _) {
                      final w = constraints.maxWidth * frac.clamp(0.0, 1.0);
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          height: 26,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              ColoredBox(color: Colors.black.withValues(alpha: 0.35)),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  width: w,
                                  color: NodalDashboardColors.mint,
                                  alignment: Alignment.center,
                                  child: w > 56
                                      ? Text(
                                          'STABLE',
                                          style: textTheme.labelSmall?.copyWith(
                                                color: const Color(0xFF063D30),
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: 0.8,
                                              ),
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'CONFIDENCE SCORE',
                      style: textTheme.labelSmall?.copyWith(
                            color: NodalDashboardColors.labelGray,
                            letterSpacing: 1.0,
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                          ),
                    ),
                    const SizedBox(height: 8),
                    // ==========================================
                    // TODO: BACKEND - Map analyst model confidence to this score (replace 9.4 tween).
                    TweenAnimationBuilder<double>(
                      tween: Tween<double>(
                        begin: 0,
                        end: (5.0 + 5.0 * goal.progressFraction).clamp(0.0, 9.9),
                      ),
                      duration: const Duration(milliseconds: 1300),
                      curve: Curves.easeOutCubic,
                      builder: (context, v, _) {
                        return Text(
                          v.toStringAsFixed(1),
                          style: textTheme.displaySmall?.copyWith(
                                color: NodalDashboardColors.mint,
                                fontWeight: FontWeight.w800,
                                fontSize: 36,
                                height: 1.0,
                              ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Builder(
                      builder: (context) {
                        final filledCount =
                            (goal.progressPercent * 5 / 100).floor().clamp(0, 5);
                        return Row(
                          children: List.generate(5, (i) {
                            final filled = i < filledCount;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(right: i < 4 ? 6 : 0),
                                child: Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: filled
                                        ? NodalDashboardColors.mint
                                        : NodalDashboardColors.labelGray.withValues(alpha: 0.35),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            );
                          }),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Minimal intervention required to reach full liquidity by next month.',
                      style: textTheme.bodySmall?.copyWith(
                            color: NodalDashboardColors.labelGray.withValues(alpha: 0.95),
                            height: 1.4,
                            fontStyle: FontStyle.italic,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Add Goal modal ----------------------------------------------------------

class _AddGoalSheet extends StatefulWidget {
  const _AddGoalSheet({required this.onGoalAdded});

  final void Function(GoalModel) onGoalAdded;

  @override
  State<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<_AddGoalSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _itemController;
  late final TextEditingController _priceController;
  late DateTime _targetDate;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _itemController = TextEditingController();
    _priceController = TextEditingController(text: '0.00');
    final n = DateTime.now();
    _targetDate = DateTime(n.year, n.month + 6, n.day);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _itemController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _applySuggestion(String name, double targetRupee) {
    setState(() {
      _nameController.text = name;
      _priceController.text = _formatPriceInput(targetRupee);
    });
  }

  static String _formatPriceInput(double v) {
    if (v == v.roundToDouble()) {
      return v.round().toString();
    }
    return v.toStringAsFixed(2);
  }

  void _createGoal() {
    final name = _nameController.text.trim();
    final priceRaw = _priceController.text.trim();
    if (name.isEmpty || priceRaw.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a goal name and target price.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final price = double.tryParse(priceRaw.replaceAll(',', '')) ?? 0.0;
    if (price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a valid target price greater than zero.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final now = DateTime.now();
    final model = GoalModel(
      id: now.microsecondsSinceEpoch.toString(),
      name: name,
      itemDescription: _itemController.text.trim(),
      targetAmount: price,
      savedAmount: 0,
      targetDate: _targetDate,
      layout: GoalCardLayout.standard,
    );
    // ==========================================
    // TODO: BACKEND - Save new goal to database
    // ==========================================
    widget.onGoalAdded(model);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final premiumPillColor = const Color(0xFF4FD1C5).withValues(alpha: 0.2);

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 10,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back_rounded, color: NodalDashboardColors.mint),
                  ),
                  const Expanded(
                    child: Text(
                      'New Goal',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: NodalDashboardColors.mint,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 20),
              _ModalLabeledField(
                label: 'GOAL NAME',
                hint: 'e.g. Dream Escape',
                controller: _nameController,
              ),
              const SizedBox(height: 14),
              _ModalLabeledField(
                label: 'GOAL ITEM (OPTIONAL)',
                hint: 'Specific model or place',
                controller: _itemController,
              ),
              const SizedBox(height: 14),
              Text(
                'TARGET PRICE',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _kFieldBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  children: [
                    const Text(
                      '₹',
                      style: TextStyle(
                        color: NodalDashboardColors.mint,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _priceController,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                        ),
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: TextStyle(
                            color: Colors.white.withValues(alpha: 0.35),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        cursorColor: NodalDashboardColors.mint,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'TARGET DATE',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.55),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.9,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: _kFieldBg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_rounded, color: NodalDashboardColors.mint.withValues(alpha: 0.9), size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _formatGoalMonthDay(_targetDate),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _targetDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 12)),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.dark(
                                  primary: NodalDashboardColors.mint,
                                  onPrimary: Color(0xFF0A0E17),
                                  surface: Color(0xFF161B22),
                                  onSurface: Colors.white,
                                ),
                                dialogTheme: const DialogThemeData(
                                  backgroundColor: Color(0xFF0A0E17),
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setState(() => _targetDate = picked);
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: NodalDashboardColors.mint,
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Set target date',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      const Color(0xFF4FD1C5).withValues(alpha: 0.08),
                      _kFieldBg,
                    ],
                  ),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.auto_awesome, color: NodalDashboardColors.mint, size: 22),
                          const SizedBox(width: 8),
                          const Expanded(
                            child: Text(
                              'AI Suggestions',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                fontSize: 17,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: premiumPillColor,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text(
                              'PREMIUM INSIGHT',
                              style: TextStyle(
                                color: Color(0xFF4FD1C5),
                                fontWeight: FontWeight.w800,
                                fontSize: 9,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Based on your spending patterns and long-term trajectory, NODAL suggests these optimal targets.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.58),
                          height: 1.4,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // ==========================================
                      // TODO: AI - Fetch dynamic goal suggestions from LLM
                      // ==========================================
                      _AISuggestionTile(
                        icon: Icons.diamond_outlined,
                        title: 'Emergency Fund',
                        subtitle: 'About ${_formatInrInt(1000)} from your budget',
                        onTap: () => _applySuggestion('Emergency Fund', 1000),
                      ),
                      const SizedBox(height: 10),
                      _AISuggestionTile(
                        icon: Icons.laptop_mac_rounded,
                        title: 'New Laptop',
                        subtitle: 'Recommended: ${_formatInrInt(80000)}',
                        onTap: () => _applySuggestion('New Laptop', 80000),
                      ),
                      const SizedBox(height: 10),
                      _AISuggestionTile(
                        icon: Icons.flight_takeoff_rounded,
                        title: 'Vacation',
                        subtitle: 'Recommended: ${_formatInrInt(40000)}',
                        onTap: () => _applySuggestion('Vacation', 40000),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: NodalDashboardColors.mint.withValues(alpha: 0.42),
                      blurRadius: 22,
                      spreadRadius: 0.8,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _createGoal,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: NodalDashboardColors.mint,
                      foregroundColor: const Color(0xFF0A0E17),
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Create Goal',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.rocket_launch_rounded, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalLabeledField extends StatelessWidget {
  const _ModalLabeledField({
    required this.label,
    required this.hint,
    required this.controller,
  });

  final String label;
  final String hint;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.55),
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: Colors.white.withValues(alpha: 0.35),
            ),
            filled: true,
            fillColor: _kFieldBg,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF4FD1C5)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            isDense: true,
          ),
          cursorColor: NodalDashboardColors.mint,
        ),
      ],
    );
  }
}

class _AISuggestionTile extends StatelessWidget {
  const _AISuggestionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: NodalDashboardColors.teal.withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: NodalDashboardColors.mint, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.52),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                ),
                child: Icon(Icons.add_rounded, color: Colors.white.withValues(alpha: 0.85), size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Goal FAB ----------------------------------------------------------------

class _PulsingGoalFab extends StatelessWidget {
  const _PulsingGoalFab({
    required this.onPressed,
    required this.animation,
  });

  final VoidCallback onPressed;
  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        final blur = 12 + 14 * math.sin(t * math.pi * 2);
        final alpha = 0.18 + 0.2 * t;
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: NodalDashboardColors.mint.withValues(alpha: alpha),
               blurRadius: blur < 0 ? 0 : blur,
                spreadRadius: 0.8 + 1.4 * t,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        );
      },
      child: _GoalFabCore(onPressed: onPressed),
    );
  }
}

class _GoalFabCore extends StatefulWidget {
  const _GoalFabCore({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_GoalFabCore> createState() => _GoalFabCoreState();
}

class _GoalFabCoreState extends State<_GoalFabCore> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final s = _down ? 0.98 : 1.0;
    return Transform(
      transform: Matrix4.diagonal3Values(s, s, 1),
      alignment: Alignment.center,
      child: Material(
        color: NodalDashboardColors.mint,
        elevation: 5,
        shadowColor: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onPressed,
          onTapDown: (_) => setState(() => _down = true),
          onTapUp: (_) => setState(() => _down = false),
          onTapCancel: () => setState(() => _down = false),
          splashColor: Colors.black.withValues(alpha: 0.12),
          highlightColor: Colors.black.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(16),
          child: const SizedBox(
            width: 56,
            height: 56,
            child: Icon(Icons.add_rounded, color: Colors.black, size: 30),
          ),
        ),
      ),
    );
  }
}
