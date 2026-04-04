import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/coach_ai_response.dart';
import '../providers/user_provider.dart';
import '../services/coach_ai_service.dart';
import '../widgets/app_shell_scope.dart';

// --- Coach screen palette (mockup) -------------------------------------------------
const Color _kBackground = Color(0xFF0A0E17);
const Color _kUserBubble = Color(0xFF1C1F26);
const Color _kCardBody = Color(0xFF161B22);
const Color _kAlertHeader = Color(0xFFD66A6A);
const Color _kStrategyHeader = Color(0xFF3F4354);
const Color _kMint = Color(0xFF55EFB6);
const Color _kSubtitleGray = Color(0xFF9CA3AF);
const Color _kInputFill = Color(0xFF1C1F26);
const Color _kTrackGray = Color(0xFF2A3444);
const Color _kProgressRed = Color(0xFFE85D5D);
const Color _kHighlightRed = Color(0xFFFF8A8A);
const Color _kStrategyActionBg = Color(0xFF252A33);
const Color _kFooterMeta = Color(0xFF8B92A0);

/// Neon pie slices (green, purple, blue) — matches NODAL dark UI accent style.
const List<Color> _kChartNeon = [
  Color(0xFF39FF14),
  Color(0xFFC44DFF),
  Color(0xFF00D4FF),
];

/// NODAL AI Coach — financial guidance chat (mockup-aligned).
class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> with TickerProviderStateMixin {
  /// Messages present before user sends (used for entrance / append animation cutoffs).
  int _seedMessageCount = 0;

  final TextEditingController _messageController = TextEditingController();
  final FocusNode _inputFocus = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final CoachAiService _coachAiService = CoachAiService();

  late final AnimationController _entranceController;
  late final AnimationController _appendController;

  // ==========================================
  // TODO: BACKEND - Hydrate from API / local persistence; keep in sync with streaming responses.
  final List<CoachChatMessage> _messages = [];

  // ==========================================
  // TODO: BACKEND - Set true before awaiting LLM API; set false when streaming completes or on error.
  bool _isAiTyping = false; // ignore: prefer_final_fields

  bool _didSeedMessages = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _appendController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didSeedMessages) return;
    _didSeedMessages = true;
    final signup = context.read<UserProvider>().signupSession;
    if (signup) {
      _messages.add(
        const CoachAiTextMessage(
          id: 'm_welcome',
          reply:
              'Welcome to NODAL Coach. I see your setup budget and transactions — ask me anything about spending.',
        ),
      );
    } else {
      _messages.addAll([
        const CoachUserMessage(id: 'm0', text: 'Can I afford this ₹2000 watch?'),
        const CoachAiRichMessage(id: 'm1'),
      ]);
    }
    _seedMessageCount = _messages.length;
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _appendController.dispose();
    _messageController.dispose();
    _inputFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _sendMessage() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    final user = context.read<UserProvider>();
    setState(() {
      _messages.add(CoachUserMessage(id: 'u_${DateTime.now().millisecondsSinceEpoch}', text: text));
      _messageController.clear();
      _isAiTyping = true;
    });

    _scrollToBottom();
    _appendController.forward(from: 0);

    // ==========================================
    // TODO: BACKEND - SSE/streaming: append tokens; parse structured cards from payload.
    // ==========================================
    final ai = await _coachAiService.getAIResponse(
      userMessage: text,
      remainingBudget: user.remainingSpend,
      lastThreeTransactions: user.lastThreeTransactions,
    );

    if (!mounted) return;
    setState(() {
      _isAiTyping = false;
      _messages.add(
        CoachAiTextMessage(
          id: 'ai_${DateTime.now().millisecondsSinceEpoch}',
          reply: ai.reply,
          report: ai.report,
          chartData: ai.chartData,
        ),
      );
    });
    _scrollToBottom();
    _appendController.forward(from: 0);
  }

  void _injectBudgetWarningIfAny() {
    if (!mounted) return;
    final w = context.read<UserProvider>().consumeCoachBudgetWarning();
    if (w == null) return;
    setState(() {
      _messages.add(
        CoachAiTextMessage(
          id: 'bw_${DateTime.now().millisecondsSinceEpoch}',
          reply: w,
        ),
      );
    });
    _scrollToBottom();
    _appendController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    context.watch<UserProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) => _injectBudgetWarningIfAny());

    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final listCount = _messages.length + (_isAiTyping ? 1 : 0);

    return Scaffold(
      backgroundColor: _kBackground,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        backgroundColor: _kBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, color: Colors.white),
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
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined, color: Colors.white),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'AI Coach',
                    style: textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Roboto',
                        ) ??
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 28,
                          fontFamily: 'Roboto',
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'FINANCIAL GUIDANCE ENGINE',
                    style: textTheme.labelSmall?.copyWith(
                          color: _kSubtitleGray,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w500,
                          fontSize: 11,
                          fontFamily: 'Roboto',
                        ) ??
                        const TextStyle(
                          fontSize: 11,
                          color: _kSubtitleGray,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w500,
                          fontFamily: 'Roboto',
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                itemCount: listCount,
                itemBuilder: (context, index) {
                  if (_isAiTyping && index == listCount - 1) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 8, bottom: 12),
                      child: _TypingIndicator(textTheme: textTheme),
                    );
                  }
                  final msg = _messages[index];
                  final child = _buildMessageTile(context, msg, textTheme);
                  final isLastMessage = index == _messages.length - 1;
                  final useAppendAnim =
                      isLastMessage && msg is CoachUserMessage && index >= _seedMessageCount;

                  if (useAppendAnim) {
                    return AnimatedBuilder(
                      animation: _appendController,
                      builder: (context, _) {
                        final t = Curves.easeOutCubic.transform(_appendController.value);
                        return Opacity(
                          opacity: t,
                          child: Transform.translate(
                            offset: Offset(0, 16 * (1 - t)),
                            child: child,
                          ),
                        );
                      },
                    );
                  }

                  return _AnimatedChatRow(
                    index: index,
                    totalForStagger: _messages.length,
                    animation: _entranceController,
                    child: child,
                  );
                },
              ),
            ),
            AnimatedPadding(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              padding: EdgeInsets.fromLTRB(16, 0, 16, 12 + bottomInset),
              child: _CoachInputBar(
                controller: _messageController,
                focusNode: _inputFocus,
                textTheme: textTheme,
                onSend: _sendMessage,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageTile(BuildContext context, CoachChatMessage msg, TextTheme textTheme) {
    return switch (msg) {
      CoachUserMessage(:final text) => Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Align(
            alignment: Alignment.centerRight,
            child: Container(
              constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.82),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: BoxDecoration(
                color: _kUserBubble,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                text,
                style: textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      height: 1.35,
                      fontFamily: 'Roboto',
                    ) ??
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      height: 1.35,
                      fontFamily: 'Roboto',
                    ),
              ),
            ),
          ),
        ),
      CoachAiRichMessage() => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: _kMint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.hub_outlined, color: Colors.black, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'NODAL AI',
                    style: textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          fontSize: 13,
                          fontFamily: 'Roboto',
                        ) ??
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          fontSize: 13,
                          fontFamily: 'Roboto',
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _OverBudgetCard(textTheme: textTheme),
              const SizedBox(height: 16),
              _AlternativeStrategyCard(
                textTheme: textTheme,
                onSetGoal: () {
                  // ==========================================
                  // TODO: BACKEND - POST create-goal or patch user goals; handle errors & optional navigation to Goal tab.
                },
              ),
            ],
          ),
        ),
      CoachAiTextMessage(:final reply, :final report, :final chartData) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: _kMint,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.hub_outlined, color: Colors.black, size: 20),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'NODAL AI',
                    style: textTheme.titleSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          fontSize: 13,
                          fontFamily: 'Roboto',
                        ) ??
                        const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          fontSize: 13,
                          fontFamily: 'Roboto',
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: _kCardBody,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  reply,
                  style: textTheme.bodyLarge?.copyWith(
                        color: Colors.white,
                        height: 1.35,
                        fontFamily: 'Roboto',
                      ) ??
                      const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.35,
                        fontFamily: 'Roboto',
                      ),
                ),
              ),
              if (report != null && report.isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
                  decoration: BoxDecoration(
                    color: _kStrategyActionBg,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: _kSubtitleGray.withValues(alpha: 0.95),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          report,
                          style: textTheme.bodyMedium?.copyWith(
                                color: _kSubtitleGray,
                                height: 1.4,
                                fontFamily: 'Roboto',
                              ) ??
                              const TextStyle(
                                color: _kSubtitleGray,
                                fontSize: 14,
                                height: 1.4,
                                fontFamily: 'Roboto',
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (chartData.isNotEmpty) ...[
                const SizedBox(height: 14),
                _CoachAiPieCard(textTheme: textTheme, data: chartData),
              ],
            ],
          ),
        ),
    };
  }
}

// --- Message models (replace with API DTOs later) ----------------------------------

sealed class CoachChatMessage {
  const CoachChatMessage({required this.id});
  final String id;
}

final class CoachUserMessage extends CoachChatMessage {
  const CoachUserMessage({required super.id, required this.text});
  final String text;
}

final class CoachAiRichMessage extends CoachChatMessage {
  const CoachAiRichMessage({required super.id});
}

final class CoachAiTextMessage extends CoachChatMessage {
  const CoachAiTextMessage({
    required super.id,
    required this.reply,
    this.report,
    this.chartData = const [],
  });

  final String reply;
  final String? report;
  final List<CoachChartDataPoint> chartData;
}

// --- List row entrance animation --------------------------------------------------

class _AnimatedChatRow extends StatelessWidget {
  const _AnimatedChatRow({
    required this.index,
    required this.totalForStagger,
    required this.animation,
    required this.child,
  });

  final int index;
  final int totalForStagger;
  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final n = totalForStagger < 1 ? 1 : totalForStagger;
    final start = (index / n).clamp(0.0, 1.0) * 0.55;
    final end = (start + 0.45).clamp(0.0, 1.0);

    return AnimatedBuilder(
      animation: animation,
      builder: (context, _) {
        final t = animation.value;
        var local = ((t - start) / (end - start)).clamp(0.0, 1.0);
        if (end <= start) local = t;
        final curved = Curves.easeOutCubic.transform(local);
        final opacity = curved;
        final dy = (1 - curved) * 18;
        return Opacity(
          opacity: opacity,
          child: Transform.translate(
            offset: Offset(0, dy),
            child: child,
          ),
        );
      },
    );
  }
}

// --- Typing indicator --------------------------------------------------------------

class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator({required this.textTheme});

  final TextTheme textTheme;

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator> with SingleTickerProviderStateMixin {
  late final AnimationController _dotController;

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _dotController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 28,
          height: 20,
          child: AnimatedBuilder(
            animation: _dotController,
            builder: (context, _) {
              final v = _dotController.value;
              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(3, (i) {
                  final phase = (v + i * 0.2) % 1.0;
                  final o = 0.35 + 0.65 * (1 - (phase - 0.5).abs() * 2).clamp(0.0, 1.0);
                  return Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: _kSubtitleGray.withValues(alpha: o),
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'NODAL is thinking…',
          style: widget.textTheme.labelMedium?.copyWith(
                color: _kSubtitleGray,
                fontWeight: FontWeight.w600,
                fontFamily: 'Roboto',
              ),
        ),
      ],
    );
  }
}

// --- Structured AI cards ---------------------------------------------------------

class _OverBudgetCard extends StatelessWidget {
  const _OverBudgetCard({required this.textTheme});

  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            color: _kAlertHeader,
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, color: Color(0xFF1A1A1A), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'OVER BUDGET ALERT',
                    style: textTheme.labelLarge?.copyWith(
                          color: const Color(0xFF1A1A1A),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          fontSize: 12,
                          fontFamily: 'Roboto',
                        ) ??
                        const TextStyle(
                          color: Color(0xFF1A1A1A),
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          fontSize: 12,
                          fontFamily: 'Roboto',
                        ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: _kCardBody,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          height: 1.45,
                          fontFamily: 'Roboto',
                        ) ??
                        const TextStyle(color: Colors.white, height: 1.45, fontFamily: 'Roboto'),
                    children: const [
                      TextSpan(text: 'This puts you '),
                      TextSpan(
                        text: '₹500',
                        style: TextStyle(
                          color: _kHighlightRed,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      TextSpan(text: ' over your monthly entertainment limit.'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final trackWidth = constraints.maxWidth;
                    return SizedBox(
                      height: 8,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: _kTrackGray,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          TweenAnimationBuilder<double>(
                            tween: Tween<double>(begin: 0, end: 1.25),
                            duration: const Duration(milliseconds: 1400),
                            curve: Curves.easeOutCubic,
                            builder: (context, value, _) {
                              final w = trackWidth * value;
                              return Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  width: w,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    color: _kProgressRed,
                                    borderRadius: BorderRadius.circular(4),
                                    boxShadow: [
                                      BoxShadow(
                                        color: _kProgressRed.withValues(alpha: 0.35),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CURRENT: ₹2,500',
                      style: textTheme.labelSmall?.copyWith(
                            color: _kFooterMeta,
                            letterSpacing: 0.5,
                            fontSize: 11,
                            fontFamily: 'Roboto',
                          ),
                    ),
                    Text(
                      'LIMIT: ₹2,000',
                      style: textTheme.labelSmall?.copyWith(
                            color: _kFooterMeta,
                            letterSpacing: 0.5,
                            fontSize: 11,
                            fontFamily: 'Roboto',
                          ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlternativeStrategyCard extends StatelessWidget {
  const _AlternativeStrategyCard({
    required this.textTheme,
    required this.onSetGoal,
  });

  final TextTheme textTheme;
  final VoidCallback onSetGoal;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            color: _kStrategyHeader,
            child: Row(
              children: [
                Icon(Icons.lightbulb_outline_rounded, color: Colors.white.withValues(alpha: 0.95), size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'ALTERNATIVE STRATEGY',
                    style: textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          fontSize: 12,
                          fontFamily: 'Roboto',
                        ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            color: _kCardBody,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text.rich(
                  TextSpan(
                    style: textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          height: 1.45,
                          fontFamily: 'Roboto',
                        ) ??
                        const TextStyle(color: Colors.white, height: 1.45, fontFamily: 'Roboto'),
                    children: const [
                      TextSpan(text: 'Save '),
                      TextSpan(
                        text: '₹500/week',
                        style: TextStyle(
                          color: _kMint,
                          fontWeight: FontWeight.w800,
                          fontFamily: 'Roboto',
                        ),
                      ),
                      TextSpan(text: ' to buy this next month without breaking your budget.'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Material(
                  color: _kStrategyActionBg,
                  borderRadius: BorderRadius.circular(10),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: onSetGoal,
                    splashColor: _kMint.withValues(alpha: 0.12),
                    highlightColor: Colors.white.withValues(alpha: 0.06),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Set 'Watch' Goal",
                              style: textTheme.titleSmall?.copyWith(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                    fontFamily: 'Roboto',
                                  ),
                            ),
                          ),
                          Icon(Icons.arrow_forward_rounded, color: Colors.white.withValues(alpha: 0.95), size: 22),
                        ],
                      ),
                    ),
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

class _CoachAiPieCard extends StatelessWidget {
  const _CoachAiPieCard({required this.textTheme, required this.data});

  final TextTheme textTheme;
  final List<CoachChartDataPoint> data;

  @override
  Widget build(BuildContext context) {
    final sum = data.fold<double>(0, (a, b) => a + b.value);
    final useValues = sum > 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 14),
      decoration: BoxDecoration(
        color: _kCardBody,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: List.generate(data.length, (i) {
                  final p = data[i];
                  final sliceValue = useValues ? p.value : 1.0;
                  final pct = useValues ? (p.value / sum * 100) : (100.0 / data.length);
                  final color = _kChartNeon[i % _kChartNeon.length];
                  return PieChartSectionData(
                    color: color,
                    value: sliceValue,
                    title: '${pct.round()}%',
                    radius: 56,
                    titleStyle: textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          fontFamily: 'Roboto',
                          shadows: [
                            Shadow(color: color.withValues(alpha: 0.9), blurRadius: 8),
                          ],
                        ) ??
                        TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          fontFamily: 'Roboto',
                          shadows: [
                            Shadow(color: color.withValues(alpha: 0.9), blurRadius: 8),
                          ],
                        ),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 8,
            children: List.generate(data.length, (i) {
              final p = data[i];
              final color = _kChartNeon[i % _kChartNeon.length];
              final labelVal = p.value == p.value.roundToDouble()
                  ? p.value.toInt().toString()
                  : p.value.toStringAsFixed(1);
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 6),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${p.category} · $labelVal',
                    style: textTheme.labelMedium?.copyWith(
                          color: _kSubtitleGray,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Roboto',
                        ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

// --- Composer --------------------------------------------------------------------

class _CoachInputBar extends StatefulWidget {
  const _CoachInputBar({
    required this.controller,
    required this.focusNode,
    required this.textTheme,
    required this.onSend,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final TextTheme textTheme;
  final VoidCallback onSend;

  @override
  State<_CoachInputBar> createState() => _CoachInputBarState();
}

class _CoachInputBarState extends State<_CoachInputBar> {
  bool _sendPressed = false;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.focusNode,
      builder: (context, _) {
        final focused = widget.focusNode.hasFocus;
        return Container(
          decoration: BoxDecoration(
            color: _kInputFill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: focused ? _kMint.withValues(alpha: 0.45) : Colors.white.withValues(alpha: 0.08),
              width: focused ? 1.5 : 1,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: widget.focusNode,
                  keyboardType: TextInputType.text,
                  textInputAction: TextInputAction.send,
                  textCapitalization: TextCapitalization.sentences,
                  style: widget.textTheme.bodyLarge?.copyWith(color: Colors.white, fontFamily: 'Roboto') ??
                      const TextStyle(color: Colors.white, fontSize: 16, fontFamily: 'Roboto'),
                  decoration: InputDecoration(
                    hintText: 'Ask NODAL...',
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.38),
                      fontSize: 15,
                      fontFamily: 'Roboto',
                    ),
                    border: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                    isDense: true,
                  ),
                  onSubmitted: (_) => widget.onSend(),
                ),
              ),
              const SizedBox(width: 6),
              AnimatedScale(
                scale: _sendPressed ? 0.92 : 1,
                duration: const Duration(milliseconds: 90),
                curve: Curves.easeOut,
                child: Material(
                  color: _kMint,
                  borderRadius: BorderRadius.circular(10),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      widget.onSend();
                    },
                    onTapDown: (_) => setState(() => _sendPressed = true),
                    onTapCancel: () => setState(() => _sendPressed = false),
                    onTapUp: (_) => setState(() => _sendPressed = false),
                    splashColor: Colors.black.withValues(alpha: 0.12),
                    highlightColor: Colors.black.withValues(alpha: 0.08),
                    child: const SizedBox(
                      width: 48,
                      height: 48,
                      child: Icon(Icons.send_rounded, color: Colors.black, size: 22),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
