import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../domain/budget_accounting.dart';
import '../models/onboarding_data.dart';
import '../providers/user_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/main_shell.dart';

/// NODAL sign-up onboarding — 6 steps, [PageView] with swipe disabled.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Color _bg = Color(0xFF0A0E17);
  static const Color _card = Color(0xFF161B22);
  static const Color _mint = Color(0xFF55EFB6);
  static const Color _lightTeal = Color(0xFF4FD1C5);

  late final PageController _pageController;
  int _pageIndex = 0;
  late OnboardingData _data;

  static const _lifeStages = <String>[
    'School Student',
    'College Student',
    'Working Professional',
    'Freelancer',
    'Other',
  ];

  static const _incomeStyles = <String>[
    'No Income',
    'Pocket Money',
    'Fixed Salary',
    'Variable Income',
  ];

  static const _categories = <String>[
    'Food',
    'Travel',
    'Shopping',
    'Subscriptions',
    'Rent',
    'Entertainment',
  ];

  static const _mainGoals = <String>[
    'Save Money',
    'Track Expenses',
    'Reduce Spending',
    'Build Habit',
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _data = OnboardingData.initialDraft();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool _validateStep(int step) {
    switch (step) {
      case 0:
        return _data.lifeStage.isNotEmpty;
      case 1:
        return _data.incomeStyle.isNotEmpty;
      case 2:
        return true;
      case 3:
        return _data.topCategories.length >= 3;
      case 4:
        return _data.mainGoal.isNotEmpty;
      case 5:
        return true;
      default:
        return true;
    }
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      ),
    );
  }

  void _goNext() {
    if (!_validateStep(_pageIndex)) {
      if (_pageIndex == 3) {
        _toast('Select at least 3 categories to continue.');
      } else {
        _toast('Please make a selection to continue.');
      }
      HapticFeedback.lightImpact();
      return;
    }
    if (_pageIndex < 5) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 340),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  void _finish() {
    // ==========================================
    // TODO: BACKEND — POST onboarding payload (lifeStage, incomeStyle, monthlyIncome,
    // monthlySavingsGoal, topCategories, mainGoal, aiSettings) to your API before
    // entering the main app. Example: await onboardingRepository.submit(_data);
    // ==========================================
    if (!mounted) return;
    context.read<UserProvider>().applyFromOnboarding(_data);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const MainShell(),
      ),
    );
  }

  void _skip() {
    if (!mounted) return;
    context.read<UserProvider>().applyLegacyLoginSession();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => const MainShell(),
      ),
    );
  }

  void _help() {
    HapticFeedback.selectionClick();
    _toast('Help: contact support@nodal.app (placeholder).');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: _pageIndex == 0
            ? IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pushReplacementNamed(AppRoutes.login);
                },
              )
            : IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white70, size: 20),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  _pageController.previousPage(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                  );
                },
              ),
        title: Text(
          'STEP ${_pageIndex + 1} OF 6',
          style: textTheme.labelLarge?.copyWith(
                color: Colors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ) ??
              TextStyle(
                color: Colors.white.withValues(alpha: 0.85),
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              onPageChanged: (i) => setState(() => _pageIndex = i),
              children: [
                _StepLifeStage(
                  data: _data,
                  card: _card,
                  mint: _mint,
                  lightTeal: _lightTeal,
                  options: _lifeStages,
                  onSelect: (v) => setState(() => _data = _copyWith(lifeStage: v)),
                ),
                _StepIncome(
                  data: _data,
                  card: _card,
                  mint: _mint,
                  lightTeal: _lightTeal,
                  options: _incomeStyles,
                  onSelect: (v) => setState(() => _data = _copyWith(incomeStyle: v)),
                ),
                _StepBudget(
                  data: _data,
                  card: _card,
                  mint: _mint,
                  lightTeal: _lightTeal,
                  onIncome: (v) => setState(() {
                    final inc = v;
                    var sav = _data.monthlySavingsGoal;
                    if (sav > inc) sav = inc;
                    _data = _copyWith(monthlyIncome: inc, monthlySavingsGoal: sav);
                  }),
                  onSavingsGoal: (v) => setState(() {
                    final cap = _data.monthlyIncome;
                    _data = _copyWith(monthlySavingsGoal: v.clamp(0, cap));
                  }),
                ),
                _StepCategories(
                  data: _data,
                  card: _card,
                  mint: _mint,
                  lightTeal: _lightTeal,
                  categories: _categories,
                  onToggle: (cat) {
                    setState(() {
                      final next = List<String>.from(_data.topCategories);
                      if (next.contains(cat)) {
                        next.remove(cat);
                      } else {
                        next.add(cat);
                      }
                      _data = _copyWith(topCategories: next);
                    });
                  },
                ),
                _StepMainGoal(
                  data: _data,
                  card: _card,
                  mint: _mint,
                  lightTeal: _lightTeal,
                  options: _mainGoals,
                  onSelect: (v) => setState(() => _data = _copyWith(mainGoal: v)),
                ),
                _StepAi(
                  data: _data,
                  card: _card,
                  mint: _mint,
                  lightTeal: _lightTeal,
                  onToggle: (key, value) {
                    setState(() {
                      final m = Map<String, bool>.from(_data.aiSettings);
                      m[key] = value;
                      _data = _copyWith(aiSettings: m);
                    });
                  },
                ),
              ],
            ),
          ),
          _BottomBar(
            mint: _mint,
            lightTeal: _lightTeal,
            isLast: _pageIndex == 5,
            onHelp: _help,
            onPrimary: _goNext,
            onSkip: _skip,
          ),
        ],
      ),
    );
  }

  OnboardingData _copyWith({
    String? lifeStage,
    String? incomeStyle,
    double? monthlyIncome,
    double? monthlySavingsGoal,
    List<String>? topCategories,
    String? mainGoal,
    Map<String, bool>? aiSettings,
  }) {
    return OnboardingData(
      lifeStage: lifeStage ?? _data.lifeStage,
      incomeStyle: incomeStyle ?? _data.incomeStyle,
      monthlyIncome: monthlyIncome ?? _data.monthlyIncome,
      monthlySavingsGoal: monthlySavingsGoal ?? _data.monthlySavingsGoal,
      topCategories: topCategories ?? _data.topCategories,
      mainGoal: mainGoal ?? _data.mainGoal,
      aiSettings: aiSettings ?? _data.aiSettings,
    );
  }
}

// --- Bottom bar --------------------------------------------------------------

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.mint,
    required this.lightTeal,
    required this.isLast,
    required this.onHelp,
    required this.onPrimary,
    required this.onSkip,
  });

  final Color mint;
  final Color lightTeal;
  final bool isLast;
  final VoidCallback onHelp;
  final VoidCallback onPrimary;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
        child: Row(
          children: [
            IconButton(
              icon: Icon(Icons.help_outline_rounded, color: lightTeal.withValues(alpha: 0.95)),
              onPressed: onHelp,
              tooltip: 'Help',
            ),
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          HapticFeedback.mediumImpact();
                          onPrimary();
                        },
                        customBorder: const CircleBorder(),
                        child: Ink(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: mint,
                            boxShadow: [
                              BoxShadow(
                                color: mint.withValues(alpha: 0.35),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                            color: const Color(0xFF0A0E17),
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                    if (isLast) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Go to Vault',
                        style: TextStyle(
                          color: lightTeal.withValues(alpha: 0.95),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onSkip,
              icon: Icon(Icons.skip_next_rounded, color: lightTeal.withValues(alpha: 0.9), size: 22),
              label: Text(
                'Skip',
                style: TextStyle(
                  color: lightTeal.withValues(alpha: 0.95),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Staggered item ----------------------------------------------------------

class _StaggeredItem extends StatefulWidget {
  const _StaggeredItem({required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<_StaggeredItem> createState() => _StaggeredItemState();
}

class _StaggeredItemState extends State<_StaggeredItem> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 380 + widget.index * 52),
    );
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
    _slide = Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic),
    );
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: widget.child,
      ),
    );
  }
}

// --- Step 1 ------------------------------------------------------------------

class _StepLifeStage extends StatelessWidget {
  const _StepLifeStage({
    required this.data,
    required this.card,
    required this.mint,
    required this.lightTeal,
    required this.options,
    required this.onSelect,
  });

  final OnboardingData data;
  final Color card;
  final Color mint;
  final Color lightTeal;
  final List<String> options;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredItem(
            index: 0,
            child: _AiPill(text: 'TAILORED EXPERIENCE', lightTeal: lightTeal),
          ),
          const SizedBox(height: 18),
          _StaggeredItem(
            index: 1,
            child: Text(
              'Tell us a bit about yourself',
              style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ) ??
                  const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          const SizedBox(height: 10),
          _StaggeredItem(
            index: 2,
            child: Text(
              'Your selection helps our AI curate the most relevant modules for your current life stage.',
              style: textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.65),
                    height: 1.45,
                  ),
            ),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < options.length; i++) ...[
            _StaggeredItem(
              index: 3 + i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SelectableRowCard(
                  title: options[i],
                  subtitle: _subtitleForLifeStage(options[i]),
                  selected: data.lifeStage == options[i],
                  card: card,
                  mint: mint,
                  onTap: () => onSelect(options[i]),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _subtitleForLifeStage(String s) {
    switch (s) {
      case 'School Student':
        return 'Early budgeting habits and allowances.';
      case 'College Student':
        return 'Campus life, part-time income, and student perks.';
      case 'Working Professional':
        return 'Salary, taxes, and long-term wealth building.';
      case 'Freelancer':
        return 'Variable income and invoice-style tracking.';
      default:
        return 'We will adapt insights to your journey.';
    }
  }
}

// --- Step 2 ------------------------------------------------------------------

class _StepIncome extends StatelessWidget {
  const _StepIncome({
    required this.data,
    required this.card,
    required this.mint,
    required this.lightTeal,
    required this.options,
    required this.onSelect,
  });

  final OnboardingData data;
  final Color card;
  final Color mint;
  final Color lightTeal;
  final List<String> options;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredItem(
            index: 0,
            child: Text(
              'How do you receive funds?',
              style: textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ) ??
                  const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          _StaggeredItem(
            index: 1,
            child: Text(
              'Select your primary income style to personalize your vault experience.',
              style: textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.65), height: 1.45),
            ),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < options.length; i++) ...[
            _StaggeredItem(
              index: 2 + i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SelectableRowCard(
                      title: options[i],
                      subtitle: _sub(options[i]),
                      selected: data.incomeStyle == options[i],
                      card: card,
                      mint: mint,
                      onTap: () => onSelect(options[i]),
                    ),
                    if (options[i] == 'Variable Income') ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: lightTeal.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: lightTeal.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.auto_awesome, size: 16, color: lightTeal.withValues(alpha: 0.95)),
                            const SizedBox(width: 8),
                            Text(
                              'AI Optimizer available for uneven cash flow',
                              style: textTheme.labelSmall?.copyWith(
                                    color: lightTeal.withValues(alpha: 0.95),
                                    fontWeight: FontWeight.w600,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _sub(String s) {
    switch (s) {
      case 'No Income':
        return 'Focus on allowances, gifts, or savings-only mode.';
      case 'Pocket Money':
        return 'Small, recurring inflows from family or side gigs.';
      case 'Fixed Salary':
        return 'Predictable monthly deposits from an employer.';
      case 'Variable Income':
        return 'Freelance, commissions, or gig-based earnings.';
      default:
        return '';
    }
  }
}

// --- Step 3 ------------------------------------------------------------------

class _StepBudget extends StatelessWidget {
  const _StepBudget({
    required this.data,
    required this.card,
    required this.mint,
    required this.lightTeal,
    required this.onIncome,
    required this.onSavingsGoal,
  });

  final OnboardingData data;
  final Color card;
  final Color mint;
  final Color lightTeal;
  final ValueChanged<double> onIncome;
  final ValueChanged<double> onSavingsGoal;

  static const double _minIncome = 5000;
  static const double _maxIncome = 200000;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final income = data.monthlyIncome.clamp(_minIncome, _maxIncome).toDouble();
    final savings = data.monthlySavingsGoal.clamp(0.0, income).toDouble();
    final spendBudget = BudgetAccounting.totalSpendBudget(income, savings);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredItem(
            index: 0,
            child: Text(
              'Income & savings',
              style: textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          _StaggeredItem(
            index: 1,
            child: Text(
              'Monthly income minus your savings goal defines your spend budget on the dashboard.',
              style: textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.65), height: 1.45),
            ),
          ),
          const SizedBox(height: 24),
          _StaggeredItem(
            index: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MONTHLY INCOME',
                  style: textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.55),
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  '₹ ${_formatInr(income)}',
                  style: textTheme.titleLarge?.copyWith(color: mint, fontWeight: FontWeight.w800),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: mint,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
                    thumbColor: mint,
                    overlayColor: mint.withValues(alpha: 0.18),
                    trackHeight: 5,
                  ),
                  child: Slider(
                    value: income,
                    min: _minIncome,
                    max: _maxIncome,
                    divisions: 39,
                    onChanged: onIncome,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('₹5K', style: textTheme.labelSmall?.copyWith(color: Colors.white54)),
                    Text('₹2L', style: textTheme.labelSmall?.copyWith(color: Colors.white54)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _StaggeredItem(
            index: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MONTHLY SAVINGS GOAL',
                  style: textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.55),
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                Text(
                  '₹ ${_formatInr(savings)}',
                  style: textTheme.titleLarge?.copyWith(color: lightTeal, fontWeight: FontWeight.w800),
                ),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: lightTeal,
                    inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
                    thumbColor: lightTeal,
                    overlayColor: lightTeal.withValues(alpha: 0.18),
                    trackHeight: 5,
                  ),
                  child: Slider(
                    value: savings,
                    min: 0,
                    max: income <= 0 ? 1 : income,
                    divisions: income <= 0
                        ? 1
                        : (income / 2500).round().clamp(1, 80),
                    onChanged: onSavingsGoal,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _StaggeredItem(
            index: 4,
            child: Column(
              children: [
                Text(
                  'TOTAL SPEND BUDGET',
                  style: textTheme.labelSmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.55),
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹ ${_formatInr(spendBudget)}',
                  style: textTheme.displaySmall?.copyWith(
                        color: mint,
                        fontWeight: FontWeight.w800,
                        fontSize: 36,
                      ) ??
                      TextStyle(color: mint, fontSize: 36, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                _AiPill(text: 'Dashboard ring starts at 100% of this amount', lightTeal: lightTeal),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _StaggeredItem(
            index: 5,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _InfoMiniCard(
                    title: 'Growth Forecast',
                    body: 'Projected runway improves as you stay under this limit.',
                    card: card,
                    mint: mint,
                    lightTeal: lightTeal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _InfoMiniCard(
                    title: 'Safe-Guard',
                    body: 'Keeps a reserve buffer before alerts trigger.',
                    card: card,
                    mint: mint,
                    lightTeal: lightTeal,
                    icon: Icons.shield_outlined,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoMiniCard extends StatelessWidget {
  const _InfoMiniCard({
    required this.title,
    required this.body,
    required this.card,
    required this.mint,
    required this.lightTeal,
    this.icon = Icons.insights_rounded,
  });

  final String title;
  final String body;
  final Color card;
  final Color mint;
  final Color lightTeal;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: lightTeal.withValues(alpha: 0.95)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  style: textTheme.labelLarge?.copyWith(
                        color: mint,
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.65), height: 1.35),
          ),
        ],
      ),
    );
  }
}

// --- Step 4 ------------------------------------------------------------------

class _StepCategories extends StatelessWidget {
  const _StepCategories({
    required this.data,
    required this.card,
    required this.mint,
    required this.lightTeal,
    required this.categories,
    required this.onToggle,
  });

  final OnboardingData data;
  final Color card;
  final Color mint;
  final Color lightTeal;
  final List<String> categories;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredItem(
            index: 0,
            child: Text(
              'What do you spend on most?',
              style: textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          _StaggeredItem(
            index: 1,
            child: Text(
              'Select at least 3 categories to personalize your Nodal vault insights.',
              style: textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.65), height: 1.45),
            ),
          ),
          const SizedBox(height: 18),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.05,
            ),
            itemCount: categories.length,
            itemBuilder: (context, i) {
              final cat = categories[i];
              final sel = data.topCategories.contains(cat);
              return _StaggeredItem(
                index: 2 + i,
                child: _CategoryGridTile(
                  label: cat,
                  selected: sel,
                  card: card,
                  mint: mint,
                  onTap: () => onToggle(cat),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          _StaggeredItem(
            index: 10,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: lightTeal.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: lightTeal.withValues(alpha: 0.35)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline_rounded, color: lightTeal.withValues(alpha: 0.95), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AI Recommendation',
                          style: textTheme.labelLarge?.copyWith(
                                color: lightTeal,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Based on similar profiles, we often see high activity on Subscriptions — consider tracking it.',
                          style: textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.72), height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryGridTile extends StatelessWidget {
  const _CategoryGridTile({
    required this.label,
    required this.selected,
    required this.card,
    required this.mint,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final Color card;
  final Color mint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          decoration: BoxDecoration(
            color: selected ? mint.withValues(alpha: 0.08) : card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? mint : Colors.white.withValues(alpha: 0.08),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: 8,
                right: 8,
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 200),
                  opacity: selected ? 1 : 0,
                  child: Icon(Icons.check_circle_rounded, color: mint, size: 22),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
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

// --- Step 5 ------------------------------------------------------------------

class _StepMainGoal extends StatelessWidget {
  const _StepMainGoal({
    required this.data,
    required this.card,
    required this.mint,
    required this.lightTeal,
    required this.options,
    required this.onSelect,
  });

  final OnboardingData data;
  final Color card;
  final Color mint;
  final Color lightTeal;
  final List<String> options;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredItem(
            index: 0,
            child: Text(
              'What\'s your main goal?',
              style: textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          _StaggeredItem(
            index: 1,
            child: Text(
              'Select the focus of your financial journey. AI will tailor the intelligence to your path.',
              style: textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.65), height: 1.45),
            ),
          ),
          const SizedBox(height: 22),
          for (var i = 0; i < options.length; i++) ...[
            _StaggeredItem(
              index: 2 + i,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SelectableRowCard(
                  title: options[i],
                  subtitle: _g(options[i]),
                  selected: data.mainGoal == options[i],
                  card: card,
                  mint: mint,
                  onTap: () => onSelect(options[i]),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          _StaggeredItem(
            index: 7,
            child: _AiPill(text: 'AI Insight: habits compound faster with one primary goal', lightTeal: lightTeal),
          ),
        ],
      ),
    );
  }

  String _g(String s) {
    switch (s) {
      case 'Save Money':
        return 'Automations nudge you toward your savings targets.';
      case 'Track Expenses':
        return 'Categorization and alerts stay front-and-center.';
      case 'Reduce Spending':
        return 'Friction points and duplicate subs get flagged early.';
      case 'Build Habit':
        return 'Streaks and gentle reminders reinforce consistency.';
      default:
        return '';
    }
  }
}

// --- Step 6 ------------------------------------------------------------------

class _StepAi extends StatelessWidget {
  const _StepAi({
    required this.data,
    required this.card,
    required this.mint,
    required this.lightTeal,
    required this.onToggle,
  });

  final OnboardingData data;
  final Color card;
  final Color mint;
  final Color lightTeal;
  final void Function(String key, bool value) onToggle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final smart = data.aiSettings['smartSuggestions'] ?? true;
    final auto = data.aiSettings['autoSavingsTracking'] ?? true;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StaggeredItem(
            index: 0,
            child: Text(
              'Personalize your AI',
              style: textTheme.headlineSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 10),
          _StaggeredItem(
            index: 1,
            child: Text(
              'Configure how the Nodal Intelligence engine interacts with your financial data to optimize your wealth.',
              style: textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.65), height: 1.45),
            ),
          ),
          const SizedBox(height: 22),
          _StaggeredItem(
            index: 2,
            child: _AiToggleCard(
              title: 'Smart Suggestions',
              body: 'Surface timely tips based on your cash flow and goals.',
              value: smart,
              card: card,
              mint: mint,
              lightTeal: lightTeal,
              onChanged: (v) => onToggle('smartSuggestions', v),
            ),
          ),
          const SizedBox(height: 14),
          _StaggeredItem(
            index: 3,
            child: _AiToggleCard(
              title: 'Auto Savings Tracking',
              body: 'Detect transfers to savings and celebrate milestones automatically.',
              value: auto,
              card: card,
              mint: mint,
              lightTeal: lightTeal,
              onChanged: (v) => onToggle('autoSavingsTracking', v),
              extra: LinearProgressIndicator(
                value: 0.72,
                backgroundColor: Colors.white.withValues(alpha: 0.08),
                color: mint.withValues(alpha: 0.85),
                minHeight: 4,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiToggleCard extends StatelessWidget {
  const _AiToggleCard({
    required this.title,
    required this.body,
    required this.value,
    required this.card,
    required this.mint,
    required this.lightTeal,
    required this.onChanged,
    this.extra,
  });

  final String title;
  final String body;
  final bool value;
  final Color card;
  final Color mint;
  final Color lightTeal;
  final ValueChanged<bool> onChanged;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: value ? mint.withValues(alpha: 0.06) : card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: value ? mint.withValues(alpha: 0.55) : Colors.white.withValues(alpha: 0.08),
          width: value ? 1.6 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      body,
                      style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.68),
                            height: 1.4,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _MintSwitch(value: value, mint: mint, onChanged: onChanged),
            ],
          ),
          if (extra != null) ...[
            const SizedBox(height: 14),
            Text(
              'Optimization Level',
              style: textTheme.labelSmall?.copyWith(color: lightTeal.withValues(alpha: 0.9), fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            extra!,
          ],
        ],
      ),
    );
  }
}

class _MintSwitch extends StatelessWidget {
  const _MintSwitch({required this.value, required this.mint, required this.onChanged});

  final bool value;
  final Color mint;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        onChanged(!value);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        width: 52,
        height: 30,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: value ? mint.withValues(alpha: 0.28) : Colors.white.withValues(alpha: 0.12),
          border: Border.all(
            color: value ? mint : Colors.white.withValues(alpha: 0.2),
            width: 1.4,
          ),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: value ? mint : Colors.white.withValues(alpha: 0.35),
              boxShadow: value
                  ? [
                      BoxShadow(
                        color: mint.withValues(alpha: 0.45),
                        blurRadius: 8,
                        spreadRadius: -2,
                      ),
                    ]
                  : null,
            ),
          ),
        ),
      ),
    );
  }
}

// --- Shared widgets ----------------------------------------------------------

class _AiPill extends StatelessWidget {
  const _AiPill({required this.text, required this.lightTeal});

  final String text;
  final Color lightTeal;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: lightTeal.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: lightTeal.withValues(alpha: 0.35)),
        ),
        child: Text(
          text,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: lightTeal.withValues(alpha: 0.98),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
        ),
      ),
    );
  }
}

class _SelectableRowCard extends StatelessWidget {
  const _SelectableRowCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.card,
    required this.mint,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final Color card;
  final Color mint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? mint.withValues(alpha: 0.08) : card,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? mint : Colors.white.withValues(alpha: 0.08),
              width: selected ? 1.8 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textTheme.titleSmall?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                            color: Colors.white.withValues(alpha: 0.62),
                            height: 1.35,
                          ),
                    ),
                  ],
                ),
              ),
              if (selected)
                Icon(Icons.check_circle_rounded, color: mint, size: 24),
            ],
          ),
        ),
      ),
    );
  }
}

String _formatInr(double v) {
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
