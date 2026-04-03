import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/nodal_dashboard_colors.dart';
import '../widgets/nodal_bottom_navigation_bar.dart';

const Color _kMatteBlack = Color(0xFF05070C);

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
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> with TickerProviderStateMixin {
  late final AnimationController _bgShiftController;
  late final AnimationController _pageEnterController;
  late final AnimationController _fabGlowController;

  // ==========================================
  // TODO: BACKEND - Replace seed list with data from API / local repository; sync on pull-to-refresh.
  late List<_GoalViewModel> _goals;

  // ==========================================
  // TODO: BACKEND - Set true before fetch; false in finally — drives shimmer / progress overlay.
  bool _loadingGoals = false; // ignore: prefer_final_fields

  @override
  void initState() {
    super.initState();
    _goals = List<_GoalViewModel>.from(_GoalScreenState._seedGoals);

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

  static const List<_GoalViewModel> _seedGoals = [
    _GoalViewModel(
      id: 'g_watch',
      kind: _GoalKind.newWatch,
    ),
    // ==========================================
    // TODO: BACKEND - Map server fields → amount, targetDateLabel, progress, readiness, confidence (see [_GoalViewModel]).
    _GoalViewModel(
      id: 'g_fund',
      kind: _GoalKind.emergencyFund,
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
    // ==========================================
    // TODO: BACKEND - Present create-goal sheet / route; POST new goal on submit and append to `_goals`.
    HapticFeedback.mediumImpact();
  }

  void _onGoalCardTap(_GoalViewModel goal) {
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
          onPressed: () {},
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
                        final goal = _goals[index];
                        final step = index + 1;
                        return _staggered(
                          step: step,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              16,
                              index == 0 ? 8 : 16,
                              16,
                              0,
                            ),
                            child: switch (goal.kind) {
                              _GoalKind.newWatch => _NewWatchGoalCard(
                                  goal: goal,
                                  onTap: () => _onGoalCardTap(goal),
                                ),
                              _GoalKind.emergencyFund => _EmergencyFundGoalCard(
                                  goal: goal,
                                  onTap: () => _onGoalCardTap(goal),
                                ),
                            },
                          ),
                        );
                      },
                      childCount: _goals.length,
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

// --- Models -----------------------------------------------------------------

enum _GoalKind { newWatch, emergencyFund }

class _GoalViewModel {
  const _GoalViewModel({
    required this.id,
    required this.kind,
  });

  final String id;
  final _GoalKind kind;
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
    required this.child,
  });

  final BorderRadius borderRadius;
  final VoidCallback onTap;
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
  });

  final _GoalViewModel goal;
  final VoidCallback onTap;

  static const _cardRadius = 20.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const borderR = BorderRadius.all(Radius.circular(_cardRadius));

    return _GoalPressableSurface(
      borderRadius: borderR,
      onTap: onTap,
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
                          'New Watch',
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
                    tween: Tween<double>(begin: 0, end: 65),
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
                tween: Tween<double>(begin: 0, end: 0.65),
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
                          tween: IntTween(begin: 0, end: 1500),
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
                          '2 May',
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

// --- Emergency Fund card -----------------------------------------------------

class _EmergencyFundGoalCard extends StatelessWidget {
  const _EmergencyFundGoalCard({
    required this.goal,
    required this.onTap,
  });

  final _GoalViewModel goal;
  final VoidCallback onTap;

  static const _cardRadius = 20.0;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    const borderR = BorderRadius.all(Radius.circular(_cardRadius));

    return _GoalPressableSurface(
      borderRadius: borderR,
      onTap: onTap,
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
                          'Emergency Fund',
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
                    tween: Tween<double>(begin: 0, end: 90),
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
                    tween: Tween<double>(begin: 0, end: 0.9),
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
                      tween: Tween<double>(begin: 0, end: 9.4),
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
                    Row(
                      children: List.generate(5, (i) {
                        final filled = i < 4;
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
