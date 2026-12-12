import 'package:flutter/material.dart';

import '../app/theme.dart';

/// شريط تقدّم المؤقت — للفريق فقط.
///
/// يظهر شريطًا رفيعًا وعدّاد ثوانٍ صغيرًا في أعلى الشاشة؛
/// اللاعب المخمّن لا يراه أصلًا لأنه يضع الهاتف على جبهته.
/// عند [hidden] يختفي تمامًا (ويُستبدل بعدّاد صوتي في شاشة اللعب).
class TimerBar extends StatelessWidget {
  const TimerBar({
    super.key,
    required this.remainingSeconds,
    required this.totalSeconds,
    this.hidden = false,
  });

  final int remainingSeconds;
  final int totalSeconds;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    if (hidden) return const SizedBox.shrink();

    final progress = totalSeconds > 0
        ? (remainingSeconds / totalSeconds).clamp(0.0, 1.0)
        : 0.0;
    final low = remainingSeconds <= 10;
    final color = progress > 0.5
        ? AppTheme.gold
        : progress > 0.25
            ? AppTheme.orange
            : Colors.redAccent;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(
              Icons.timer_outlined,
              size: 20,
              color: low ? Colors.redAccent : AppTheme.accent(context),
            ),
            const SizedBox(width: 6),
            Text(
              '$remainingSeconds ث',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: low ? Colors.redAccent : null,
                    fontWeight: FontWeight.w900,
                  ),
            ),
            const Spacer(),
            if (low)
              const Text(
                'الوقت ينتهي!',
                style: TextStyle(
                  color: Colors.redAccent,
                  fontWeight: FontWeight.w800,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            backgroundColor: Theme.of(context).brightness == Brightness.dark
                ? Colors.white12
                : Colors.black12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
