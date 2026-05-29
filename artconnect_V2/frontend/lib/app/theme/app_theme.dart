import 'package:flutter/material.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFFFF5A52),
      onPrimary: Colors.white,
      secondary: Color(0xFFFF8E72),
      onSecondary: Colors.white,
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      surface: Color(0xFFF8F8FA),
      onSurface: Color(0xFF1F1F24),
      onSurfaceVariant: Color(0xFF767680),
      outline: Color(0xFFD2D3DA),
      outlineVariant: Color(0xFFE7E7EC),
      shadow: Color(0x1F000000),
      scrim: Color(0x33000000),
      inverseSurface: Color(0xFF2F2F35),
      onInverseSurface: Color(0xFFF3F3F6),
      inversePrimary: Color(0xFFFFD2CD),
      surfaceContainerHighest: Color(0xFFFFFFFF),
      onTertiary: Colors.white,
      tertiary: Color(0xFF6E5BFF),
      onTertiaryContainer: Color(0xFF231761),
      tertiaryContainer: Color(0xFFE7DEFF),
      onSecondaryContainer: Color(0xFF472513),
      secondaryContainer: Color(0xFFFFDBD1),
      onPrimaryContainer: Color(0xFF3F0200),
      primaryContainer: Color(0xFFFFDAD6),
      onErrorContainer: Color(0xFF410002),
      errorContainer: Color(0xFFFFDAD6),
      surfaceDim: Color(0xFFD9D9DE),
      surfaceBright: Color(0xFFFDFDFF),
      surfaceContainerLowest: Color(0xFFFFFFFF),
      surfaceContainerLow: Color(0xFFF2F2F7),
      surfaceContainer: Color(0xFFEEEEF3),
      surfaceContainerHigh: Color(0xFFE8E8ED),
    );

    return ThemeData(
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      useMaterial3: true,
      textTheme: const TextTheme(
        headlineSmall: TextStyle(fontSize: 28, height: 1.15),
        titleMedium: TextStyle(fontSize: 20, height: 1.2),
        titleSmall: TextStyle(fontSize: 15, height: 1.2),
        bodyMedium: TextStyle(fontSize: 14, height: 1.3),
        labelMedium: TextStyle(fontSize: 12, height: 1.2),
      ),
    );
  }
}
