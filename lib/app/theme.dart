import 'package:flutter/material.dart';

/// الثيم الاحترافي للعبة «مين أنا؟»
/// أسود / أبيض زجاجي مع لمسات ذهبية هادئة واحترافية.
class AppTheme {
  AppTheme._();

  // الألوان الأساسية: ذهبي وبرتقالي هادئان (تشبع أقل، مظهر راقٍ)
  static const Color gold = Color(0xFFD9A94A);
  static const Color goldLight = Color(0xFFE8C87E);
  static const Color goldDeep = Color(0xFF96700F);
  static const Color orange = Color(0xFFE08A4C);
  static const Color orangeSoft = Color(0xFFE8A56B);

  // ألوان الإجابة
  static const Color success = Color(0xFF3FA46A);
  static const Color successDeep = Color(0xFF2E7D52);
  static const Color danger = Color(0xFFD95D5D);
  static const Color dangerDeep = Color(0xFFB23A3A);

  // الداكن: كحلي عميق يقترب من الأسود
  static const Color ink = Color(0xFF05070F);
  static const Color coal = Color(0xFF0D1326);
  static const Color cardDark = Color(0xFF151D38);
  static const Color lineDark = Color(0x40FFFFFF);

  // الفاتح: أبيض نظيف دافئ
  static const Color paper = Color(0xFFFFFBF2);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color lineLight = Color(0x24000000);

  /// لون التمييز للنصوص والأيقونات: ذهبي فاتح على الداكن،
  /// وذهبي غامق قوي التباين على الفاتح.
  static Color accent(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? goldLight
          : goldDeep;

  /// لون نص ثانوي واضح في الوضعين.
  static Color muted(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
          ? Colors.white70
          : Colors.black54;

  static const double radius = 20.0;

  /// تدرّج خلفية الوضع الداكن.
  static const LinearGradient darkBackground = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      Color(0xFF141C3A),
      Color(0xFF0A1024),
      ink,
      Color(0xFF1E1608),
    ],
    stops: [0.0, 0.38, 0.72, 1.0],
  );

  /// تدرّج خلفية الوضع الفاتح.
  static const LinearGradient lightBackground = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      Color(0xFFFFFFFF),
      Color(0xFFFBF3E2),
      paper,
      Color(0xFFF3E2BC),
    ],
    stops: [0.0, 0.38, 0.72, 1.0],
  );

  /// زخرفة زجاجية حسب سطوع الثيم الحالي.
  static BoxDecoration glass(BuildContext context, {double radius = radius}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: dark
          ? Colors.white.withValues(alpha: 0.10)
          : Colors.white.withValues(alpha: 0.85),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: dark ? lineDark : lineLight),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: dark ? 0.25 : 0.06),
          blurRadius: 10,
          offset: const Offset(0, 5),
        ),
      ],
    );
  }

  /// زخرفة زجاجية ذهبية خفيفة (للبطاقات المميّزة).
  static BoxDecoration glassGold(BuildContext context,
      {double radius = radius}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: gold.withValues(alpha: dark ? 0.18 : 0.16),
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
          color: (dark ? goldLight : goldDeep).withValues(alpha: 0.55)),
      boxShadow: [
        BoxShadow(
          color: gold.withValues(alpha: 0.08),
          blurRadius: 10,
          offset: const Offset(0, 5),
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
          backgroundColor: gold.withValues(alpha: 0.92),
          foregroundColor: ink,
          side: BorderSide(
              color: goldLight.withValues(alpha: 0.85), width: 1.2),
          shadowColor: gold.withValues(alpha: 0.30),
          minimumSize: const Size.fromHeight(58),
          textStyle:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 2,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          backgroundColor: Colors.white.withValues(alpha: 0.09),
          minimumSize: const Size.fromHeight(58),
          textStyle:
              const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          side: BorderSide(
              color: Colors.white.withValues(alpha: 0.42), width: 1.4),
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
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white.withValues(alpha: 0.10),
        selectedColor: gold,
        secondarySelectedColor: gold,
        labelStyle:
            const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        secondaryLabelStyle:
            const TextStyle(color: ink, fontWeight: FontWeight.w800),
        side: BorderSide(color: Colors.white.withValues(alpha: 0.35)),
        shape: const StadiumBorder(),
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
      dialogTheme: const DialogThemeData(
        backgroundColor: cardDark,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
            fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
        contentTextStyle: TextStyle(fontSize: 15, color: Colors.white70),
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
      primary: goldDeep,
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
          backgroundColor: const Color(0xFFBE8F33),
          foregroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFFF0D9A8), width: 1.2),
          shadowColor: gold.withValues(alpha: 0.35),
          minimumSize: const Size.fromHeight(58),
          textStyle:
              const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 2,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: Colors.white.withValues(alpha: 0.68),
          minimumSize: const Size.fromHeight(58),
          textStyle:
              const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          side: const BorderSide(color: Color(0x59B57E14), width: 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: goldDeep,
          textStyle:
              const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: Colors.white.withValues(alpha: 0.72),
        selectedColor: gold,
        secondarySelectedColor: gold,
        labelStyle:
            const TextStyle(color: ink, fontWeight: FontWeight.w600),
        secondaryLabelStyle:
            const TextStyle(color: ink, fontWeight: FontWeight.w800),
        side: const BorderSide(color: Color(0x40B57E14)),
        shape: const StadiumBorder(),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.72),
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
              ? gold
              : Colors.black12,
        ),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
            fontSize: 20, fontWeight: FontWeight.w800, color: ink),
        contentTextStyle: TextStyle(fontSize: 15, color: Colors.black87),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: TextStyle(color: Colors.white, fontSize: 15),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
