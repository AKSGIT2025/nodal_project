import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../domain/budget_accounting.dart';
import '../models/transaction_model.dart';
import '../providers/user_provider.dart';
import '../theme/nodal_dashboard_colors.dart';
import '../widgets/app_shell_scope.dart';
import '../widgets/home/activity_tile.dart';
import '../widgets/home/budget_arc.dart';
import '../widgets/home/split_bill_card.dart';

Future<void> showAddTransactionModal(
  BuildContext context, {
  required void Function(TransactionModel) onTransactionAdded,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalContext) {
      return FractionallySizedBox(
        heightFactor: 0.9,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFF0A0E17),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: _AddTransactionSheet(onTransactionAdded: onTransactionAdded),
        ),
      );
    },
  );
}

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

  double _snackBarBottomMargin(BuildContext context) {
    final pad = MediaQuery.paddingOf(context).bottom;
    return pad + kBottomNavigationBarHeight + 12;
  }

  Future<void> _showRemoveTransactionDialog(TransactionModel tx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: NodalDashboardColors.card,
        title: const Text(
          'Remove transaction?',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Remove "${tx.title}" from recent activity?',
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
    final user = context.read<UserProvider>();
    final list = user.transactions;
    final i = list.indexWhere((t) => t.id == tx.id);
    if (i < 0) return;
    final removed = list[i];
    user.removeTransaction(tx.id);
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: Text('Removed "${removed.title}"'),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.fromLTRB(16, 0, 16, _snackBarBottomMargin(context)),
        action: SnackBarAction(
          label: 'Undo',
          textColor: NodalDashboardColors.mint,
          onPressed: () {
            if (!mounted) return;
            context.read<UserProvider>().insertTransactionAt(i, removed);
          },
        ),
      ),
    );
  }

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
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final user = context.watch<UserProvider>();
    final txs = user.transactions;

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
              child: _HomeHeader(
                textTheme: textTheme,
                budgetDepleted: user.isBudgetDepleted,
              ),
            ),
          ),
          if (user.isBudgetDepleted && user.totalSpendBudget > 0)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              sliver: SliverToBoxAdapter(
                child: _BudgetDepletedBanner(textTheme: textTheme),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            sliver: SliverToBoxAdapter(
              child: _BudgetInsightRow(
                textTheme: textTheme,
                amountPulse: _amountPulse,
                user: user,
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
              child: txs.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'No activity yet. Add an expense with +.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(color: NodalDashboardColors.labelGray),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: txs.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final tx = txs[index];
                        return ActivityTile(
                          key: ValueKey<String>(tx.id),
                          data: ActivityTransaction.fromModel(tx),
                          opacity: 1,
                          onLongPress: () {
                            HapticFeedback.mediumImpact();
                            _showRemoveTransactionDialog(tx);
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

class _BudgetDepletedBanner extends StatelessWidget {
  const _BudgetDepletedBanner({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF3D1515),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE85D5D).withValues(alpha: 0.55)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: Color(0xFFFF8A8A), size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Spend budget exhausted. Check AI Coach for guidance.',
              style: textTheme.bodySmall?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    height: 1.35,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.textTheme,
    this.budgetDepleted = false,
  });

  final TextTheme textTheme;
  final bool budgetDepleted;

  @override
  Widget build(BuildContext context) {
    final accent = budgetDepleted ? const Color(0xFFFF8A8A) : NodalDashboardColors.mint;
    return SizedBox(
      height: kToolbarHeight,
      child: Row(
        children: [
          _HeaderIconButton(
            icon: Icons.menu_rounded,
            color: accent,
            onPressed: () => AppShellScope.of(context).openDrawer(),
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
    required this.user,
  });

  final TextTheme textTheme;
  final Animation<double> amountPulse;
  final UserProvider user;

  @override
  Widget build(BuildContext context) {
    final total = user.totalSpendBudget;
    final remaining = user.remainingSpend;
    final frac = user.remainingFraction;
    final depleted = user.isBudgetDepleted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 11,
          child: BudgetArcCard(
            textTheme: textTheme,
            amountPulse: amountPulse,
            totalBudgetMonthly: total,
            remainingAmount: remaining,
            remainingFraction: frac,
            budgetDepleted: depleted,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 10,
          child: _WeeklyInsightPanel(
            textTheme: textTheme,
            user: user,
          ),
        ),
      ],
    );
  }
}

class _WeeklyInsightPanel extends StatefulWidget {
  const _WeeklyInsightPanel({
    required this.textTheme,
    required this.user,
  });

  final TextTheme textTheme;
  final UserProvider user;

  @override
  State<_WeeklyInsightPanel> createState() => _WeeklyInsightPanelState();
}

class _WeeklyInsightPanelState extends State<_WeeklyInsightPanel> {
  int? _hoverRow;

  List<(String, String)> _rowsForUser() {
    final byCat = BudgetAccounting.expenseTotalsByCategory(widget.user.transactions);
    final labels = <String>[...widget.user.topCategories];
    for (final k in byCat.keys) {
      if (labels.length >= 3) break;
      if (!labels.contains(k)) labels.add(k);
    }
    while (labels.length < 3) {
      labels.add('Other');
    }
    return labels
        .take(3)
        .map((c) {
          final amt = byCat[c] ?? 0.0;
          return (c, '₹${amt.round()}');
        })
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rowsForUser();
    final accent = widget.user.isBudgetDepleted ? const Color(0xFFFF8A8A) : NodalDashboardColors.mint;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      decoration: BoxDecoration(
        color: NodalDashboardColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.user.isBudgetDepleted
              ? const Color(0xFFE85D5D).withValues(alpha: 0.35)
              : Colors.transparent,
        ),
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
                  color: accent,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  fontSize: 10,
                ) ??
                TextStyle(
                  fontSize: 10,
                  color: accent,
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

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet({required this.onTransactionAdded});

  final void Function(TransactionModel) onTransactionAdded;

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _categoryController;
  late final FocusNode _categoryFocus;

  String? _quickTitle;

  static const List<String> _categories = [
    'Food',
    'Housing',
    'Travel',
    'Shopping',
    'Stationary',
    'Misc',
  ];

  static const List<_SuggestionItem> _suggestions = [
    _SuggestionItem(
      icon: Icons.local_cafe_outlined,
      displayTitle: 'Lassi - ₹25',
      merchantTitle: 'Lassi',
      category: 'Food',
      amount: 25,
      subtitle: 'Based on your history',
    ),
    _SuggestionItem(
      icon: Icons.home_outlined,
      displayTitle: 'Rent - ₹800',
      merchantTitle: 'Rent',
      category: 'Housing',
      amount: 800,
      subtitle: 'Based on your history',
    ),
    _SuggestionItem(
      icon: Icons.edit_outlined,
      displayTitle: 'Stationary - ₹150',
      merchantTitle: 'Stationary',
      category: 'Stationary',
      amount: 150,
      subtitle: 'Based on your history',
    ),
    _SuggestionItem(
      icon: Icons.directions_bus_outlined,
      displayTitle: 'Bus - ₹40',
      merchantTitle: 'Bus',
      category: 'Travel',
      amount: 40,
      subtitle: 'Based on your history',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: '0.00');
    _categoryController = TextEditingController();
    _categoryFocus = FocusNode();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _categoryController.dispose();
    _categoryFocus.dispose();
    super.dispose();
  }

  void _applySuggestion({
    required String merchantTitle,
    required String category,
    required double amount,
  }) {
    setState(() {
      _amountController.text = _formatAmountInput(amount);
      _categoryController.text = category;
      _quickTitle = merchantTitle;
    });
  }

  static String _formatAmountInput(double amount) {
    if (amount == amount.roundToDouble()) {
      return amount.toInt().toString();
    }
    return amount.toStringAsFixed(2);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 12,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _ModalHeader(
                onClose: () => Navigator.of(context).pop(),
              ),
              const SizedBox(height: 16),
              _SmartSuggestionsPanel(
                items: _suggestions,
                onSuggestionTap: _applySuggestion,
              ),
              const SizedBox(height: 14),
              _AmountCard(controller: _amountController),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _CategoryAutocompleteCard(
                      categoryController: _categoryController,
                      categoryFocus: _categoryFocus,
                      categories: _categories,
                      onTypedCategory: () => setState(() => _quickTitle = null),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _DateCard(formattedDate: _formatDate(now))),
                ],
              ),
              const SizedBox(height: 20),
              _ConfirmButton(
                onPressed: () {
                  final raw = _amountController.text.trim();
                  final amount = double.tryParse(raw.replaceAll(',', '')) ?? 0.0;
                  if (amount <= 0) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Enter a valid amount greater than zero.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }
                  final category = _categoryController.text.trim();
                  if (category.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Choose or enter a category.'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    return;
                  }
                  final title = (_quickTitle != null && _quickTitle!.trim().isNotEmpty)
                      ? _quickTitle!.trim()
                      : category;
                  final model = TransactionModel(
                    id: DateTime.now().microsecondsSinceEpoch.toString(),
                    title: title,
                    category: category,
                    amount: amount,
                    date: DateTime.now(),
                    isIncome: false,
                  );
                  widget.onTransactionAdded(model);
                  Navigator.of(context).pop();
                  // ==========================================
                  // TODO: BACKEND - Send transaction payload to API / persist.
                  // ==========================================
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModalHeader extends StatelessWidget {
  const _ModalHeader({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: Row(
        children: [
          IconButton(
            onPressed: onClose,
            icon: const Icon(Icons.close_rounded, color: Colors.white70),
          ),
          const Expanded(
            child: Text(
              'NODAL',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.1,
                fontSize: 32,
              ),
            ),
          ),
          const CircleAvatar(
            radius: 18,
            backgroundColor: Color(0xFF161B22),
            child: Icon(Icons.person_rounded, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _SuggestionItem {
  const _SuggestionItem({
    required this.icon,
    required this.displayTitle,
    required this.merchantTitle,
    required this.category,
    required this.amount,
    required this.subtitle,
  });

  final IconData icon;
  final String displayTitle;
  final String merchantTitle;
  final String category;
  final double amount;
  final String subtitle;
}

class _SmartSuggestionsPanel extends StatelessWidget {
  const _SmartSuggestionsPanel({
    required this.items,
    required this.onSuggestionTap,
  });

  final List<_SuggestionItem> items;
  final void Function({required String merchantTitle, required String category, required double amount})
      onSuggestionTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Smart Suggestions',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: const Color(0xFF4FD1C5)),
                  color: Colors.black.withValues(alpha: 0.16),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                child: const Text(
                  'QUICK FILL',
                  style: TextStyle(
                    color: Color(0xFF4FD1C5),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                    fontSize: 10,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
            ],
          ),
          const SizedBox(height: 12),
          // ==========================================
          // TODO: BACKEND - Fetch smart suggestions dynamically from spending
          // history and map the API response into this grid.
          // ==========================================
          GridView.builder(
            itemCount: items.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.7,
            ),
            itemBuilder: (context, index) {
              final item = items[index];
              return Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(14),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: () => onSuggestionTap(
                    merchantTitle: item.merchantTitle,
                    category: item.category,
                    amount: item.amount,
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A2230),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Icon(item.icon, color: const Color(0xFF4FD1C5), size: 16),
                        Text(
                          item.displayTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                        Text(
                          item.subtitle,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.58),
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AmountCard extends StatelessWidget {
  const _AmountCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'ENTER AMOUNT',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.72),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Material(
                color: const Color(0xFF1A2230),
                borderRadius: BorderRadius.circular(10),
                child: IconButton(
                  onPressed: () {
                    // ==========================================
                    // TODO: BACKEND - Integrate OCR receipt parsing flow from
                    // camera capture and prefill amount/category/date fields.
                    // ==========================================
                  },
                  icon: const Icon(Icons.camera_alt_outlined, color: Color(0xFF4FD1C5)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '₹',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 46,
                  fontWeight: FontWeight.w800,
                  shadows: [
                    BoxShadow(
                      color: const Color(0xFF55EFB6).withValues(alpha: 0.28),
                      blurRadius: 18,
                    ),
                  ],
                ),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 58,
                    fontWeight: FontWeight.w800,
                    shadows: [
                      BoxShadow(
                        color: const Color(0xFF55EFB6).withValues(alpha: 0.28),
                        blurRadius: 18,
                      ),
                    ],
                  ),
                  cursorColor: const Color(0xFF55EFB6),
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryAutocompleteCard extends StatelessWidget {
  const _CategoryAutocompleteCard({
    required this.categoryController,
    required this.categoryFocus,
    required this.categories,
    required this.onTypedCategory,
  });

  final TextEditingController categoryController;
  final FocusNode categoryFocus;
  final List<String> categories;
  final VoidCallback onTypedCategory;

  static const Color _navy = Color(0xFF0A0E17);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'CATEGORY',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RawAutocomplete<String>(
              textEditingController: categoryController,
              focusNode: categoryFocus,
              displayStringForOption: (o) => o,
              optionsBuilder: (TextEditingValue value) {
                final q = value.text.trim().toLowerCase();
                if (q.isEmpty) {
                  return categories;
                }
                return categories.where(
                  (c) => c.toLowerCase().contains(q),
                );
              },
              onSelected: (_) => onTypedCategory(),
              fieldViewBuilder: (
                BuildContext context,
                TextEditingController controller,
                FocusNode focusNode,
                VoidCallback onFieldSubmitted,
              ) {
                return TextField(
                  controller: controller,
                  focusNode: focusNode,
                  onChanged: (_) => onTypedCategory(),
                  onSubmitted: (_) => onFieldSubmitted(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  cursorColor: const Color(0xFF55EFB6),
                  decoration: InputDecoration(
                    hintText: 'Enter category name',
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontWeight: FontWeight.w500,
                    ),
                    filled: true,
                    fillColor: const Color(0xFF1A2230),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: Color(0xFF4FD1C5)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    isDense: true,
                  ),
                );
              },
              optionsViewBuilder: (
                BuildContext context,
                AutocompleteOnSelected<String> onSelected,
                Iterable<String> options,
              ) {
                return Align(
                  alignment: Alignment.topLeft,
                  child: Material(
                    color: _navy,
                    elevation: 8,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 220),
                      child: ListView.builder(
                        padding: EdgeInsets.zero,
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (context, index) {
                          final option = options.elementAt(index);
                          return InkWell(
                            onTap: () => onSelected(option),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              child: Text(
                                option,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Icon(
              Icons.folder_open_rounded,
              color: Colors.white.withValues(alpha: 0.35),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({required this.formattedDate});

  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        color: const Color(0xFF161B22),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'DATE',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              fontSize: 12,
            ),
          ),
          const Spacer(),
          const Center(
            child: Icon(Icons.calendar_month_rounded, color: Color(0xFF4FD1C5), size: 34),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Text(
              'Today',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Center(
            child: Text(
              formattedDate,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF55EFB6).withValues(alpha: 0.45),
              blurRadius: 26,
              spreadRadius: 1.2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF55EFB6),
            foregroundColor: const Color(0xFF0A0E17),
            minimumSize: const Size.fromHeight(66),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            elevation: 0,
          ),
          child: const Text(
            'CONFIRM & ADD ✨',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              letterSpacing: 1.8,
              fontSize: 20,
            ),
          ),
        ),
      ),
    );
  }
}
