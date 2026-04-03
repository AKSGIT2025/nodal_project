import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../theme/nodal_dashboard_colors.dart';

/// NODAL Profile — [CustomScrollView] body only. Bottom navigation is fixed on
/// [MainShell]'s [Scaffold] (single bottom bar for the whole app).
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final AnimationController _pageAnim;

  static const _bg = Color(0xFF0A0E17);
  static const _mint = Color(0xFF55EFB6);
  static const _card = Color(0xFF161B22);

  static const _quote =
      'Knowledge is the only asset that compounds forever. Keep learning, Akshat.';
  static const _userName = 'AKSHAT VAISHNAV';

  static const _momentumDays = 5;
  static const _momentumTargetDays = 7;
  static const _rankLevel = 12;
  static const _rankXpToNext = 550;

  static final List<_AchievementData> _achievements = [
    const _AchievementData(
      title: 'Master Chef',
      subtitle: '10 HOME MEALS',
      icon: Icons.restaurant_rounded,
      iconColor: Color(0xFF55EFB6),
      borderColor: Color(0xFF55EFB6),
      locked: false,
    ),
    const _AchievementData(
      title: 'City Nomad',
      subtitle: 'ZERO TRANSIT FEES',
      icon: Icons.directions_walk_rounded,
      iconColor: Color(0xFF5B9FED),
      borderColor: Color(0xFF5B9FED),
      locked: false,
    ),
    const _AchievementData(
      title: 'Vault Keeper',
      subtitle: 'FIRST \$1K SAVED',
      icon: Icons.savings_rounded,
      iconColor: Color(0xFFFF9F43),
      borderColor: Color(0xFFFF9F43),
      locked: false,
    ),
    const _AchievementData(
      title: 'Zen Master',
      subtitle: 'LOCKED',
      icon: Icons.stars_rounded,
      iconColor: Color(0xFF6B7280),
      borderColor: Color(0xFF4B5563),
      locked: true,
    ),
  ];

  @override
  void initState() {
    super.initState();

    // ==========================================
    // TODO: BACKEND - Fetch user profile data (display name, level, XP toward
    // next level, momentum streak / target days) from the database or API and
    // assign to state fields used by this screen.
    // ==========================================

    _pageAnim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pageAnim.forward();
    });
  }

  @override
  void dispose() {
    _pageAnim.dispose();
    super.dispose();
  }

  Widget _sectionReveal({
    required double start,
    required double end,
    required Widget child,
  }) {
    final curve = Interval(start, end, curve: Curves.easeOutCubic);
    final fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _pageAnim, curve: curve),
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _pageAnim, curve: curve));

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: child,
      ),
    );
  }

  Widget _achievementCell(int index, _AchievementData data) {
    final staggerStart = 0.55 + index * 0.06;
    final staggerEnd = (staggerStart + 0.22).clamp(0.0, 1.0);
    final curve = Interval(staggerStart, staggerEnd, curve: Curves.easeOutCubic);
    final fade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _pageAnim, curve: curve),
    );
    final slide = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _pageAnim, curve: curve));

    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: slide,
        child: _AchievementTile(data: data),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: _bg,
      drawer: Drawer(
        backgroundColor: _card,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DrawerHeader(
                decoration: BoxDecoration(color: _bg),
                child: Text(
                  'NODAL',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.settings_outlined, color: _mint),
                title: const Text('Settings', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).pushNamed(AppRoutes.settings);
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout_rounded, color: Colors.white54),
                title: const Text('Sign out', style: TextStyle(color: Colors.white70)),
                onTap: () {
                  Navigator.pop(context);
                  context.read<AuthProvider>().logout();
                  Navigator.of(context).pushNamedAndRemoveUntil(
                    AppRoutes.login,
                    (_) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            pinned: true,
            elevation: 0,
            scrolledUnderElevation: 0,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            leading: IconButton(
              icon: const Icon(Icons.menu_rounded, color: _mint),
              onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            ),
            centerTitle: true,
            title: const Text(
              'NODAL',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
                letterSpacing: 1.4,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, color: Colors.white),
                onPressed: () {},
              ),
              Padding(
                padding: const EdgeInsets.only(right: 12, left: 4),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: NodalDashboardColors.track,
                  child: Icon(Icons.person_rounded, color: Colors.white.withValues(alpha: 0.9), size: 22),
                ),
              ),
            ],
            flexibleSpace: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    _bg,
                    _bg.withValues(alpha: 0.92),
                    _bg.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.65, 1],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(20, 4, 20, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                _sectionReveal(
                  start: 0.0,
                  end: 0.22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '"$_quote"',
                        style: TextStyle(
                          color: _mint,
                          fontSize: 14,
                          height: 1.45,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _userName,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _sectionReveal(
                  start: 0.1,
                  end: 0.34,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _MomentumStatCard(
                          label: 'MOMENTUM',
                          valueText: '$_momentumDays Days',
                          labelColor: NodalDashboardColors.teal,
                          progress: _momentumDays / _momentumTargetDays,
                          footer: 'TARGET: $_momentumTargetDays DAYS',
                          progressColor: _mint,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _RankStatCard(
                          valueText: 'Lvl $_rankLevel',
                          progress: 0.8,
                          footer: '+ $_rankXpToNext XP TO L${_rankLevel + 1}',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _sectionReveal(
                  start: 0.22,
                  end: 0.46,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'STUDENT WELFARE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const _StudentWelfareCard(),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                _sectionReveal(
                  start: 0.34,
                  end: 0.56,
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'ACHIEVEMENTS',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {},
                        style: TextButton.styleFrom(
                          foregroundColor: _mint,
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text(
                          'VIEW ALL',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ]),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  // ==========================================
                  // TODO: BACKEND - Map unlocked/locked achievement status from the
                  // API to this grid (titles, subtitles, icons, locked flag).
                  // ==========================================
                  return _achievementCell(index, _achievements[index]);
                },
                childCount: _achievements.length,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StudentWelfareCard extends StatelessWidget {
  const _StudentWelfareCard();

  @override
  Widget build(BuildContext context) {
    // ==========================================
    // TODO: BACKEND - Load the list of active university-specific student
    // benefits (titles, icons, discounts) from the database and replace the
    // mock [_welfareItems] below.
    // ==========================================
    const items = <_WelfareItem>[
      _WelfareItem(
        icon: Icons.sell_outlined,
        text: 'Student Discounts (Up to 40% off)',
      ),
      _WelfareItem(
        icon: Icons.auto_stories_rounded,
        text: 'RTU Kota Semester 1 Resources',
      ),
      _WelfareItem(
        icon: Icons.notifications_active_outlined,
        text: 'Priority Scholarship Alerts',
      ),
    ];

    return _PressableCard(
      borderRadius: BorderRadius.circular(16),
      onTap: () {},
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
        decoration: BoxDecoration(
          color: NodalDashboardColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A3D2E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.school_rounded, color: Colors.white, size: 22),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Student Benefits',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...items.map(
              (e) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(e.icon, size: 22, color: NodalDashboardColors.teal.withValues(alpha: 0.85)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        e.text,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 14,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WelfareItem {
  const _WelfareItem({required this.icon, required this.text});
  final IconData icon;
  final String text;
}

class _PressableCard extends StatefulWidget {
  const _PressableCard({
    required this.child,
    required this.borderRadius,
    this.onTap,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final VoidCallback? onTap;

  @override
  State<_PressableCard> createState() => _PressableCardState();
}

class _PressableCardState extends State<_PressableCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final s = _pressed ? 0.97 : 1.0;
    return Transform(
      transform: Matrix4.diagonal3Values(s, s, 1),
      alignment: Alignment.center,
      child: Material(
        color: Colors.transparent,
        borderRadius: widget.borderRadius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => setState(() => _pressed = true),
          onTapUp: (_) => setState(() => _pressed = false),
          onTapCancel: () => setState(() => _pressed = false),
          splashColor: NodalDashboardColors.mint.withValues(alpha: 0.12),
          highlightColor: NodalDashboardColors.mint.withValues(alpha: 0.06),
          borderRadius: widget.borderRadius,
          child: widget.child,
        ),
      ),
    );
  }
}

class _MomentumStatCard extends StatelessWidget {
  const _MomentumStatCard({
    required this.label,
    required this.valueText,
    required this.labelColor,
    required this.progress,
    required this.footer,
    required this.progressColor,
  });

  final String label;
  final String valueText;
  final Color labelColor;
  final double progress;
  final String footer;
  final Color progressColor;

  @override
  Widget build(BuildContext context) {
    return _PressableCard(
      borderRadius: BorderRadius.circular(16),
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: NodalDashboardColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: labelColor,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    valueText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(Icons.local_fire_department_rounded,
                    color: NodalDashboardColors.mint, size: 28),
              ],
            ),
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: NodalDashboardColors.track,
                  valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              footer,
              style: TextStyle(
                color: NodalDashboardColors.labelGray,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RankStatCard extends StatelessWidget {
  const _RankStatCard({
    required this.valueText,
    required this.progress,
    required this.footer,
  });

  final String valueText;
  final double progress;
  final String footer;

  static const _barColor = Color(0xFF7A6E8C);

  @override
  Widget build(BuildContext context) {
    return _PressableCard(
      borderRadius: BorderRadius.circular(16),
      onTap: () {},
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
        decoration: BoxDecoration(
          color: NodalDashboardColors.card,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RANK',
              style: TextStyle(
                color: NodalDashboardColors.labelGray,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    valueText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Icon(Icons.explore_rounded,
                    color: NodalDashboardColors.labelGray, size: 26),
              ],
            ),
            const SizedBox(height: 12),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progress.clamp(0.0, 1.0)),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 6,
                  backgroundColor: NodalDashboardColors.track,
                  valueColor: const AlwaysStoppedAnimation<Color>(_barColor),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              footer,
              style: TextStyle(
                color: NodalDashboardColors.labelGray,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementData {
  const _AchievementData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.borderColor,
    required this.locked,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final Color borderColor;
  final bool locked;
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.data});

  final _AchievementData data;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
      decoration: BoxDecoration(
        color: NodalDashboardColors.card,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: NodalDashboardColors.bg.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: data.borderColor.withValues(alpha: 0.45), width: 1.2),
            ),
            child: Icon(data.icon, color: data.iconColor, size: 28),
          ),
          const SizedBox(height: 12),
          Text(
            data.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            data.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: data.locked
                  ? NodalDashboardColors.labelGray
                  : NodalDashboardColors.teal.withValues(alpha: 0.75),
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.7,
            ),
          ),
        ],
      ),
    );

    return _PressableCard(
      borderRadius: BorderRadius.circular(16),
      onTap: () {},
      child: Opacity(
        opacity: data.locked ? 0.52 : 1,
        child: content,
      ),
    );
  }
}
