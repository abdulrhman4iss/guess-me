import 'dart:math' as math;

import 'package:flutter/material.dart';

/// انفجار نجوم وإيموجي احتفالي عند الإجابة الصحيحة.
///
/// Flutter خالص بدون أي حزمة إضافية: جسيمات تنطلق من مركز الشاشة
/// للخارج ثم تسقط وتختفي خلال أقل من ثانية. غيّر [seed] (أو الـ key)
/// لإعادة تشغيل الانفجار من جديد.
class ConfettiBurst extends StatefulWidget {
  const ConfettiBurst({super.key, this.seed = 0});

  /// بذرة عشوائية: كل قيمة جديدة تعطي توزيعًا مختلفًا للجسيمات.
  final int seed;

  @override
  State<ConfettiBurst> createState() => _ConfettiBurstState();
}

class _Particle {
  const _Particle({
    required this.emoji,
    required this.angle,
    required this.distance,
    required this.size,
    required this.delay,
    required this.spin,
  });

  final String emoji;
  final double angle;
  final double distance;
  final double size;
  final double delay;
  final double spin;
}

class _ConfettiBurstState extends State<ConfettiBurst>
    with SingleTickerProviderStateMixin {
  static const List<String> _emojis = <String>[
    '⭐',
    '✨',
    '🎉',
    '💛',
    '🌟',
    '🎊',
  ];

  late final AnimationController _controller;
  late final List<_Particle> _particles;

  @override
  void initState() {
    super.initState();
    final random = math.Random(widget.seed * 7919 + 13);
    _particles = List<_Particle>.generate(28, (index) {
      return _Particle(
        emoji: _emojis[index % _emojis.length],
        angle: random.nextDouble() * math.pi * 2,
        distance: 90 + random.nextDouble() * 190,
        size: 20 + random.nextDouble() * 22,
        delay: random.nextDouble() * 0.18,
        spin: (random.nextDouble() - 0.5) * 4,
      );
    });
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final t = _controller.value;
          if (t >= 1) return const SizedBox.shrink();
          return Stack(
            fit: StackFit.expand,
            children: [
              for (final particle in _particles)
                _buildParticle(particle, t),
            ],
          );
        },
      ),
    );
  }

  Widget _buildParticle(_Particle particle, double t) {
    final local = ((t - particle.delay) / (1 - particle.delay))
        .clamp(0.0, 1.0)
        .toDouble();
    final eased = Curves.easeOutCubic.transform(local);
    final dx = math.cos(particle.angle) * particle.distance * eased;
    final dy = math.sin(particle.angle) * particle.distance * eased +
        240 * local * local;
    return Align(
      alignment: Alignment.center,
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.rotate(
          angle: particle.spin * local,
          child: Opacity(
            opacity: (1 - local).clamp(0.0, 1.0).toDouble(),
            child: Text(
              particle.emoji,
              style: TextStyle(fontSize: particle.size),
            ),
          ),
        ),
      ),
    );
  }
}
