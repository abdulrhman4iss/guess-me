import 'package:flutter/material.dart';

import '../app/theme.dart';
import '../models/game_settings.dart';
import '../services/settings_service.dart';
import '../widgets/glass.dart';
import '../widgets/issa_logo.dart';
import 'characters_screen.dart';
import 'setup_screen.dart';

/// الشاشة الرئيسية: الشعار، أزرار اللعب والإعدادات وكيف تلعب، و© issa.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    this.isDark = true,
    this.onToggleTheme,
  });

  final bool isDark;
  final VoidCallback? onToggleTheme;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // الشعار الدائري في الأعلى، بارز فوق العنوان.
                    CircularIssaLogo(isDark: isDark, size: 92),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: IconButton(
                        tooltip: isDark ? 'الوضع الفاتح' : 'الوضع الداكن',
                        onPressed: onToggleTheme,
                        icon: Icon(
                          isDark
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                          color: AppTheme.accent(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Image.asset(
                        'assets/logo.png',
                        height: 190,
                        // فك الصورة بحجم العرض فقط: أخف وأسرع.
                        cacheHeight: 380,
                        errorBuilder: (_, __, ___) => const Icon(
                          Icons.help_outline,
                          size: 120,
                          color: AppTheme.gold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'مين أنا؟',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .displayLarge
                            ?.copyWith(color: AppTheme.accent(context)),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'خمّن الشخصية قبل ما ينتهي الوقت!',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 34),
                      _MenuButton(
                        label: 'ابدأ اللعب',
                        icon: Icons.play_arrow_rounded,
                        primary: true,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const SetupScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _MenuButton(
                        label: 'الشخصيات',
                        icon: Icons.people_outline,
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const CharactersScreen(),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      _MenuButton(
                        label: 'الإعدادات',
                        icon: Icons.settings_outlined,
                        onPressed: () => _showSettingsDialog(context),
                      ),
                      const SizedBox(height: 14),
                      _MenuButton(
                        label: 'كيف تلعب؟',
                        icon: Icons.help_outline,
                        onPressed: () => _showHowToPlayDialog(context),
                      ),
                    ],
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 18, top: 8),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '© issa',
                      style: TextStyle(
                        color: AppTheme.gold,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    final service = SettingsService();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => FutureBuilder<GameSettings>(
        future: service.loadSettings(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const AlertDialog(
              content: SizedBox(
                height: 80,
                child: Center(child: CircularProgressIndicator()),
              ),
            );
          }
          var settings = snapshot.data!;
          return StatefulBuilder(
            builder: (context, setState) {
              Future<void> save(GameSettings next) async {
                settings = next;
                await service.saveSettings(next);
                if (dialogContext.mounted) setState(() {});
              }

              return AlertDialog(
                title: const Text('الإعدادات'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SwitchListTile(
                      title: const Text('الصوت'),
                      subtitle:
                          const Text('تنبيهات صوتية للعدّاد والإجابات'),
                      value: settings.sounds,
                      onChanged: (value) => save(
                        GameSettings(
                          roundSeconds: settings.roundSeconds,
                          rounds: settings.rounds,
                          mode: settings.mode,
                          teamMode: settings.teamMode,
                          categories: settings.categories,
                          sounds: value,
                          vibration: settings.vibration,
                        ),
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('الاهتزاز'),
                      subtitle: const Text('اهتزاز عند الصح والتخطي'),
                      value: settings.vibration,
                      onChanged: (value) => save(
                        GameSettings(
                          roundSeconds: settings.roundSeconds,
                          rounds: settings.rounds,
                          mode: settings.mode,
                          teamMode: settings.teamMode,
                          categories: settings.categories,
                          sounds: settings.sounds,
                          vibration: value,
                        ),
                      ),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    child: const Text('تم'),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  void _showHowToPlayDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('كيف تلعب؟'),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _Step(number: '1', text: 'أضف أسماء اللاعبين (لاعبان أو أكثر)، واختر وضع الفريقين إن أردت.'),
              _Step(number: '2', text: 'اللاعب المخمّن يضع الهاتف على جبهته والشاشة باتجاه الفريق.'),
              _Step(number: '3', text: 'الفريق يرى اسم الشخصية ويشرحها بالكلام (أو بالتمثيل حسب الوضع) دون ذكر اسمها.'),
              _Step(number: '4', text: 'أمل الهاتف للأسفل = إجابة صحيحة، وللأعلى = تخطي. أو استخدم الأزرار الكبيرة.'),
              _Step(number: '5', text: 'تلميحات تظهر تدريجيًا مع الوقت: الدولة، ثم المهنة، ثم العمل المشهور.'),
              _Step(number: '6', text: 'تنتهي الجولة تلقائيًا مع المؤقت وتُحسب النقاط، والفائز هو صاحب أعلى نتيجة.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('فهمت، لنلعب!'),
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.text});

  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppTheme.gold,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: AppTheme.ink,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontSize: 15,
                    height: 1.5,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 26),
        const SizedBox(width: 10),
        Text(label),
      ],
    );
    if (primary) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(onPressed: onPressed, child: child),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: dark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.white.withValues(alpha: 0.7),
        ),
        child: child,
      ),
    );
  }
}
