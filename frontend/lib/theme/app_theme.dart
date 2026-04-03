import 'package:flutter/material.dart';

/// NODAL — strict Material 3 dark theme.
abstract final class AppTheme {
  static const Color scaffoldBackground = Color(0xFF011627);

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: scaffoldBackground,
    );

    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF7C4DFF),
      brightness: Brightness.dark,
    ).copyWith(
      surface: scaffoldBackground,
      surfaceContainerLowest: scaffoldBackground,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBackground,
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: const Color(0xFF02223A),
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(color: scheme.onSurface);
        }),
      ),
    );
  }
}
