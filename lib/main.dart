import 'package:flutter/material.dart';

import 'app/theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const GuessMeApp());
}

/// نقطة دخول اللعبة: تطبيق عربي RTL بالكامل.
class GuessMeApp extends StatefulWidget {
  const GuessMeApp({super.key});

  @override
  State<GuessMeApp> createState() => _GuessMeAppState();
}

/// اسم توافقي: ملف الاختبار الافتراضي الذي يولّده `flutter create`
/// يشير إلى MyApp، وخطوة `flutter analyze` في البناء تفحصه.
/// بهذا الاسم يبقى الفحص ناجحًا حتى لو أعاد `flutter create` توليد
/// ملف الاختبار الافتراضي.
typedef MyApp = GuessMeApp;

class _GuessMeAppState extends State<GuessMeApp> {
  // الوضع الداكن هو الافتراضي (هوية اللعبة: أسود/أبيض).
  bool _isDark = true;

  void _toggleTheme() {
    setState(() => _isDark = !_isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'مين أنا؟',
      debugShowCheckedModeBanner: false,
      // عربي RTL دون الاعتماد على حزمة flutter_localizations:
      // الاتجاه يُفرض من هنا، وكل الشاشات مبنية باتجاه RTL.
      locale: const Locale('ar'),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: HomeScreen(
        isDark: _isDark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
