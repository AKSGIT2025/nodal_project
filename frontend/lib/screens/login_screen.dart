import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../routes/app_routes.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum _AuthMode { login, signUp }

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  // Design system (aligned with requested NODAL dark-mode aesthetic).
  static const Color _accentMint = Color(0xFF8DE0B1);
  static const Color _fieldFill = Color(0xFF1F1F22);
  static const Color _dividerTint = Color(0x22FFFFFF);

  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late final FocusNode _emailFocusNode;
  late final FocusNode _passwordFocusNode;

  bool _emailFocused = false;
  bool _passwordFocused = false;

  _AuthMode _mode = _AuthMode.login;
  bool _showPassword = false;

  late final AnimationController _pageController;
  late final Animation<double> _logoFade;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _formFade;
  late final Animation<Offset> _formSlide;
  late final Animation<double> _socialFade;
  late final Animation<Offset> _socialSlide;
  late final Animation<double> _actionFade;
  late final Animation<Offset> _actionSlide;

  @override
  void initState() {
    super.initState();

    _emailFocusNode = FocusNode()..addListener(_handleFocusChange);
    _passwordFocusNode = FocusNode()..addListener(_handleFocusChange);

    // Staggered, quick "alive" entry animation.
    _pageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _logoFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _pageController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );
    _logoSlide = Tween<Offset>(begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _pageController,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOut),
      ),
    );

    _formFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _pageController,
        curve: const Interval(0.20, 0.70, curve: Curves.easeOut),
      ),
    );
    _formSlide = Tween<Offset>(begin: const Offset(0, 0.07), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _pageController,
        curve: const Interval(0.20, 0.70, curve: Curves.easeOut),
      ),
    );

    _socialFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _pageController,
        curve: const Interval(0.45, 0.95, curve: Curves.easeOut),
      ),
    );
    _socialSlide = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _pageController,
        curve: const Interval(0.45, 0.95, curve: Curves.easeOut),
      ),
    );

    _actionFade = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _pageController,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
      ),
    );
    _actionSlide = Tween<Offset>(begin: const Offset(0, 0.05), end: Offset.zero)
        .animate(
      CurvedAnimation(
        parent: _pageController,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
      ),
    );

    _pageController.forward();
  }

  void _handleFocusChange() {
    if (!mounted) return;
    setState(() {
      _emailFocused = _emailFocusNode.hasFocus;
      _passwordFocused = _passwordFocusNode.hasFocus;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Email is required';
    final emailRe = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRe.hasMatch(v)) return 'Enter a valid email';
    return null;
  }

  String? _validatePassword(String? value) {
    final v = value ?? '';
    if (v.isEmpty) return 'Password is required';
    if (v.length < 8) return 'Password must be at least 8 characters';
    return null;
  }

  Future<void> _handleSubmit() async {
    final formOk = _formKey.currentState?.validate() ?? false;
    if (!formOk) return;

    // No backend in this repo yet; we treat both flows as a successful auth
    // for UI functionality.
    context.read<AuthProvider>().login();
    if (!mounted) return;
    if (_mode == _AuthMode.signUp) {
      context.read<UserProvider>().resetForSignupOnboarding();
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    } else {
      context.read<UserProvider>().applyLegacyLoginSession();
      Navigator.of(context).pushReplacementNamed(AppRoutes.main);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = Theme.of(context).scaffoldBackgroundColor;
    final unselectedBg = _fieldFill;
    final selectedBorder = _accentMint.withOpacity(0.9);
    final unfocusedBorder = Colors.white.withOpacity(0.10);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final horizontalPadding =
                constraints.maxWidth < 420 ? 16.0 : 24.0;

            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 22),
                      FadeTransition(
                        opacity: _logoFade,
                        child: SlideTransition(
                          position: _logoSlide,
                          child: const _NodalBreathingLogo(),
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Integrated mode toggle (Log In / Sign Up).
                      FadeTransition(
                        opacity: _formFade,
                        child: SlideTransition(
                          position: _formSlide,
                          child: SegmentedButton<_AuthMode>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment<_AuthMode>(
                                value: _AuthMode.login,
                                label: Text('Log In'),
                              ),
                              ButtonSegment<_AuthMode>(
                                value: _AuthMode.signUp,
                                label: Text('Sign Up'),
                              ),
                            ],
                            selected: {_mode},
                            onSelectionChanged: (values) {
                              final next = values.first;
                              setState(() {
                                _mode = next;
                                _formKey.currentState?.reset();
                              });
                            },
                            style: SegmentedButton.styleFrom(
                              backgroundColor: unselectedBg,
                              foregroundColor: Colors.white70,
                              selectedBackgroundColor:
                                  _accentMint.withOpacity(0.14),
                              selectedForegroundColor: Colors.white,
                              side: BorderSide(
                                color: Colors.white.withOpacity(0.12),
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      FadeTransition(
                        opacity: _formFade,
                        child: SlideTransition(
                          position: _formSlide,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _AnimatedField(
                                  isFocused: _emailFocused,
                                  fillColor: unselectedBg,
                                  borderColor: _emailFocused
                                      ? selectedBorder
                                      : unfocusedBorder,
                                  hintColor: Colors.white54,
                                  child: TextFormField(
                                    controller: _emailController,
                                    focusNode: _emailFocusNode,
                                    keyboardType: TextInputType.emailAddress,
                                    autocorrect: false,
                                    autofillHints: const [AutofillHints.email],
                                    style: const TextStyle(color: Colors.white),
                                    decoration: const InputDecoration(
                                      labelText: 'Email',
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: EdgeInsets.fromLTRB(
                                        16,
                                        14,
                                        12,
                                        14,
                                      ),
                                    ),
                                    validator: _validateEmail,
                                  ),
                                ),
                                const SizedBox(height: 12),

                                _AnimatedField(
                                  isFocused: _passwordFocused,
                                  fillColor: unselectedBg,
                                  borderColor: _passwordFocused
                                      ? selectedBorder
                                      : unfocusedBorder,
                                  hintColor: Colors.white54,
                                  child: TextFormField(
                                    controller: _passwordController,
                                    focusNode: _passwordFocusNode,
                                    obscureText: !_showPassword,
                                    autofillHints: const [
                                      AutofillHints.password
                                    ],
                                    style: const TextStyle(color: Colors.white),
                                    decoration: InputDecoration(
                                      labelText: 'Password',
                                      border: InputBorder.none,
                                      isDense: true,
                                      contentPadding: const EdgeInsets.fromLTRB(
                                        16,
                                        14,
                                        8,
                                        14,
                                      ),
                                      suffixIcon: IconButton(
                                        onPressed: () {
                                          setState(() {
                                            _showPassword = !_showPassword;
                                          });
                                        },
                                        icon: Icon(
                                          _showPassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          color: Colors.white70,
                                        ),
                                        tooltip:
                                            _showPassword ? 'Hide password' : 'Show password',
                                      ),
                                    ),
                                    validator: _validatePassword,
                                  ),
                                ),

                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Password reset isn’t connected yet.',
                                          ),
                                        ),
                                      );
                                    },
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      foregroundColor: Colors.white70,
                                      minimumSize: const Size(40, 20),
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                    ),
                                    child: const Text(
                                      'Forgot Password?',
                                      style: TextStyle(decoration: TextDecoration.none),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 18),

                                FadeTransition(
                                  opacity: _actionFade,
                                  child: SlideTransition(
                                    position: _actionSlide,
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: _NodalPressableButton(
                                        backgroundColor: _accentMint,
                                        foregroundColor: Colors.black,
                                        label: _mode == _AuthMode.login
                                            ? 'Log In'
                                            : 'Create Account',
                                        onPressed: _handleSubmit,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      FadeTransition(
                        opacity: _socialFade,
                        child: SlideTransition(
                          position: _socialSlide,
                          child: Row(
                            children: [
                              Expanded(
                                child: Divider(
                                  color: _dividerTint,
                                  thickness: 1,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                ),
                                child: Text(
                                  'or continue with',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.65),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Divider(
                                  color: _dividerTint,
                                  thickness: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 14),

                      FadeTransition(
                        opacity: _socialFade,
                        child: SlideTransition(
                          position: _socialSlide,
                          child: Column(
                            children: [
                              _SecondaryAuthButton(
                                label: 'Continue with Google',
                                leadingIcon: FontAwesomeIcons.google,
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Google sign-in isn’t connected yet.'),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 10),
                              _SecondaryAuthButton(
                                label: 'Continue with Apple',
                                leadingIcon: FontAwesomeIcons.apple,
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Apple sign-in isn’t connected yet.'),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Spacer(),

                      const SizedBox(height: 10),
                      Text(
                        _mode == _AuthMode.login
                            ? 'New here? Switch to Sign Up.'
                            : 'Already have an account? Switch to Log In.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.55),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// --- UI building blocks (kept in this file for a self-contained update). ---

class _NodalBreathingLogo extends StatefulWidget {
  const _NodalBreathingLogo();

  @override
  State<_NodalBreathingLogo> createState() => _NodalBreathingLogoState();
}

class _NodalBreathingLogoState extends State<_NodalBreathingLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulse;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    )..repeat(reverse: true);

    _pulse = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const mint = Color(0xFF8DE0B1);
    const textColor = Colors.white;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Breathing glow behind the logo text.
        Positioned.fill(
          child: AnimatedBuilder(
            animation: _pulse,
            builder: (context, child) {
              final t = _pulse.value;
              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: mint.withOpacity(0.18 + 0.12 * t),
                      blurRadius: 26 + 26 * t,
                      spreadRadius: -8,
                    ),
                    BoxShadow(
                      color: mint.withOpacity(0.08 + 0.07 * t),
                      blurRadius: 50 + 30 * t,
                      spreadRadius: -18,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Text(
          'NODAL',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: textColor,
                letterSpacing: 1.2,
              ) ??
              const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.w800,
                color: textColor,
                letterSpacing: 1.2,
              ),
        ),
      ],
    );
  }
}

class _AnimatedField extends StatelessWidget {
  const _AnimatedField({
    required this.isFocused,
    required this.fillColor,
    required this.borderColor,
    required this.hintColor,
    required this.child,
  });

  final bool isFocused;
  final Color fillColor;
  final Color borderColor;
  final Color hintColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      transform: isFocused ? Matrix4.translationValues(0, -2, 0) : Matrix4.identity(),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          if (isFocused)
            BoxShadow(
              color: borderColor.withOpacity(0.22),
              blurRadius: 18,
              spreadRadius: -8,
            ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 0),
        child: Theme(
          data: Theme.of(context).copyWith(
            inputDecorationTheme: InputDecorationTheme(
              labelStyle: TextStyle(color: hintColor),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _NodalPressableButton extends StatefulWidget {
  const _NodalPressableButton({
    required this.backgroundColor,
    required this.foregroundColor,
    required this.label,
    required this.onPressed,
  });

  final Color backgroundColor;
  final Color foregroundColor;
  final String label;
  final VoidCallback onPressed;

  @override
  State<_NodalPressableButton> createState() => _NodalPressableButtonState();
}

class _NodalPressableButtonState extends State<_NodalPressableButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hover = _hovered && !_pressed;
    final scale = _pressed ? 0.95 : 1.0;
    final bgColor = hover
        ? widget.backgroundColor.withOpacity(0.97)
        : widget.backgroundColor;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        scale: scale,
        child: Material(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: widget.onPressed,
            child: Container(
              alignment: Alignment.center,
              height: 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: bgColor,
              ),
              child: Text(
                widget.label,
                style: TextStyle(
                  color: widget.foregroundColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SecondaryAuthButton extends StatefulWidget {
  const _SecondaryAuthButton({
    required this.label,
    required this.leadingIcon,
    required this.onPressed,
  });

  final String label;
  final IconData leadingIcon;
  final VoidCallback onPressed;

  @override
  State<_SecondaryAuthButton> createState() =>
      _SecondaryAuthButtonState();
}

class _SecondaryAuthButtonState extends State<_SecondaryAuthButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = Colors.white.withOpacity(0.04);
    final border = Colors.white.withOpacity(0.14);
    final hoverBright = _hovered && !_pressed;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        scale: _pressed ? 0.97 : 1.0,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTapDown: (_) => setState(() => _pressed = true),
            onTapUp: (_) => setState(() => _pressed = false),
            onTapCancel: () => setState(() => _pressed = false),
            onTap: widget.onPressed,
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                color: hoverBright ? bg.withOpacity(1.0) : bg,
                border: Border.all(color: border),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    Icon(widget.leadingIcon, color: Colors.white70),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.label,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

