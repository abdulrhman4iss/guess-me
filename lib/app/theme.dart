import 'package:flutter/material.dart';

/// الثيم الاحترافي للعبة «مين أنا؟»
/// أسود / أبيض زجاجي مع لمسات ذهبية وبرتقالية خفيفة.
class AppTheme {
  AppTheme._();

  // الألوان الأساسية
  static const Color gold = Color(0xFFD9A441);
  static const Color goldLight = Color(0xFFF2C14E);
  static const Color orange = Color(0xFFF97316);
  static const Color orangeSoft = Color(0xFFFF8A3D);

  // الداكن
  static const Color ink = Color(0xFF0B0B0D);
  static const Color coal = Color(0xFF17171C);
  static const Color cardDark = Color(0xFF1F1F26);
  static const Color lineDark = Color(0x33FFFFFF);

  // الفاتح
  static const Color paper = Color(0xFFF7F5F0);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color lineLight = Color(0x1F000000);

  static const double radius = 22.0;

  /// تدرّج خلفية الوضع الداكن.
  static const LinearGradient darkBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF141419), ink, Color(0xFF1C1608)],
  );

  /// تدرّج خلفية الوضع الفاتح.
  static const LinearGradient lightBackground = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFFFFFF), paper, Color(0xFFF3EAD3)],
  );

  /// زخرفة زجاجية حسب سطوع الثيم الحالي.
  static BoxDecoration glass(BuildContext context, {double radius = radius}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: dark
          ? Colors.white.withValues(alpha: 0.07)
          : Colors.white.withValues(alpha: 0.75),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: dark ? lineDark : lineLight),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.35 : 0.08),
          blurRadius: 18,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  /// زخرفة زجاجية ذهبية خفيفة (للبطاقات المميّزة).
  static BoxDecoration glassGold(BuildContext context,
      {double radius = radius}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: gold.withValues(alpha: dark ? 0.14 : 0.12),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: gold.withValues(alpha: 0.45)),
      boxShadow: [
        BoxShadow(
          color: gold.withValues(alpha: 0.12),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static ThemeData get darkTheme {
    const scheme = ColorScheme.dark(
      primary: gold,
      onPrimary: ink,
      secondary: orange,
      onSecondary: Colors.white,
      surface: cardDark,
      onSurface: Colors.white,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: scheme,
      scaffoldBackgroundColor: ink,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: Colors.white,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
            fontSize: 44, fontWeight: FontWeight.w900, color: Colors.white),
        displayMedium: TextStyle(
            fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white),
        headlineMedium: TextStyle(
            fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white),
        titleLarge: TextStyle(
            fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
        titleMedium: TextStyle(
            fontSize: 17, fontWeight: FontWeight.w600, color: Colors.white),
        bodyLarge: TextStyle(
            fontSize: 17, fontWeight: FontWeight.w500, color: Colors.white),
        bodyMedium: TextStyle(
            fontSize: 15, fontWeight: FontWeight.w400, color: Colors.white70),
        labelLarge: TextStyle(
            fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: ink,
          minimumSize: const Size.fromHeight(58),
          textStyle:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 6,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(58),
          textStyle:
              const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          side: const BorderSide(color: lineDark, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: goldLight,
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: cardDark,
        selectedColor: gold,
        secondarySelectedColor: gold,
        labelStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        secondaryLabelStyle:
            TextStyle(color: ink, fontWeight: FontWeight.w700),
        side: BorderSide(color: lineDark),
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.07),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lineDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lineDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: gold, width: 2),
        ),
        hintStyle: const TextStyle(color: Colors.white38),
        labelStyle: const TextStyle(color: Colors.white70),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? ink
              : Colors.white70,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? gold
              : Colors.white24,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: cardDark,
        contentTextStyle: TextStyle(color: Colors.white, fontSize: 15),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static ThemeData get lightTheme {
    const scheme = ColorScheme.light(
      primary: Color(0xFF8A6A1F),
      onPrimary: Colors.white,
      secondary: orange,
      onSecondary: Colors.white,
      surface: cardLight,
      onSurface: ink,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: paper,
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        foregroundColor: ink,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: ink,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge:
            TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: ink),
        displayMedium:
            TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: ink),
        headlineMedium:
            TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: ink),
        titleLarge:
            TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: ink),
        titleMedium:
            TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: ink),
        bodyLarge:
            TextStyle(fontSize: 17, fontWeight: FontWeight.w500, color: ink),
        bodyMedium: TextStyle(
            fontSize: 15, fontWeight: FontWeight.w400, color: Colors.black54),
        labelLarge:
            TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: ink),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ink,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(58),
          textStyle:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 6,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          minimumSize: const Size.fromHeight(58),
          textStyle:
              const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          side: const BorderSide(color: lineLight, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: const Color(0xFF8A6A1F),
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: const ChipThemeData(
        backgroundColor: cardLight,
        selectedColor: ink,
        secondarySelectedColor: ink,
        labelStyle: TextStyle(color: ink, fontWeight: FontWeight.w600),
        secondaryLabelStyle:
            TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        side: BorderSide(color: lineLight),
        shape: StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lineLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: lineLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: gold, width: 2),
        ),
        hintStyle: const TextStyle(color: Colors.black38),
        labelStyle: const TextStyle(color: Colors.black54),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.white
              : Colors.black45,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? ink
              : Colors.black12,
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: TextStyle(color: Colors.white, fontSize: 15),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
