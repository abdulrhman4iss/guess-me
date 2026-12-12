import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app/theme.dart';

/// زجاج كامل فريد: هوية اللعبة البصرية في كل الشاشات.
///
/// لمعة زجاجية لامعة من الأعلى، حدود مضيئة، ظلال عميقة تعطي
/// إحساس الطفو فوق الخلفية، وشفافية عالية — مع blur خفيف جدًا
/// (sigma 6 فقط) حتى يبقى النص والمحتوى حادًا وواضحًا تمامًا:
/// زجاج نقي ولامع، وليس ضبابًا ثقيلًا أبدًا.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = AppTheme.radius,
    this.width,
    this.gold = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final double? width;

  /// بطاقة ذهبية (للبطاقات المميّزة مثل بطاقة الشخصية والفائز).
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // تعبئة زجاجية متدرجة: لمعة علوية قوية تذوب للأسفل.
    final List<Color> fill = gold
        ? [
            AppTheme.gold.withValues(alpha: dark ? 0.30 : 0.34),
            AppTheme.gold.withValues(alpha: dark ? 0.10 : 0.14),
            AppTheme.orange.withValues(alpha: dark ? 0.16 : 0.18),
          ]
        : dark
            ? [
                Colors.white.withValues(alpha: 0.22),
                Colors.white.withValues(alpha: 0.07),
                Colors.white.withValues(alpha: 0.12),
              ]
            : [
                Colors.white.withValues(alpha: 0.95),
                Colors.white.withValues(alpha: 0.62),
                AppTheme.gold.withValues(alpha: 0.14),
              ];
    return Container(
      margin: margin,
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          // ظل عميق: البطاقة تطفو فوق الخلفية.
          BoxShadow(
            color: gold
                ? AppTheme.gold.withValues(alpha: dark ? 0.30 : 0.28)
                : Colors.black.withValues(alpha: dark ? 0.45 : 0.14),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
          // توهج خفيف ملاصق للحدود.
          BoxShadow(
            color: (dark ? Colors.white : AppTheme.gold)
                .withValues(alpha: dark ? 0.08 : 0.18),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          // blur خفيف جدًا فقط (sigma 6) — النص يبقى حادًا.
          filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: fill,
                stops: const [0.0, 0.45, 1.0],
              ),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: gold
                    ? (dark ? AppTheme.goldLight : AppTheme.goldDeep)
                        .withValues(alpha: 0.75)
                    : dark
                        ? Colors.white.withValues(alpha: 0.42)
                        : Colors.white.withValues(alpha: 0.95),
                width: 1.4,
              ),
            ),
            child: Stack(
              children: [
                // لمعة زجاجية قطرية من الزاوية العلوية.
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.center,
                          colors: [
                            Colors.white
                                .withValues(alpha: dark ? 0.20 : 0.55),
                            Colors.white.withValues(alpha: 0.0),
                          ],
                          stops: const [0.0, 0.55],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// خلفية زجاجية لكل الصفحات: تدرّج غني + كرات توهج ذهبية
/// وبرتقالية وكحلية ناعمة في الزوايا + خط لمعة قطري خفيف،
/// حتى يظهر الزجاج فوقها بعمق في الوضعين الداكن والفاتح.
/// كل التوهجات بعيدة عن منطقة النص فلا تغطي المحتوى.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

  Widget _orb({
    required double size,
    required Color color,
    required double alpha,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.72],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          decoration: BoxDecoration(
            gradient: dark
                ? AppTheme.darkBackground
                : AppTheme.lightBackground,
          ),
        ),
        // كرة ذهبية — الزاوية العلوية.
        Positioned(
          top: -130,
          right: -110,
          child: _orb(
            size: 340,
            color: AppTheme.gold,
            alpha: dark ? 0.34 : 0.30,
          ),
        ),
        // كرة برتقالية — الزاوية السفلية.
        Positioned(
          bottom: -140,
          left: -120,
          child: _orb(
            size: 360,
            color: AppTheme.orange,
            alpha: dark ? 0.26 : 0.22,
          ),
        ),
        // كرة كحلية/ذهبية فاتحة — منتصف الجانب، تعطي عمقًا للزجاج.
        Positioned(
          top: 260,
          left: -170,
          child: _orb(
            size: 320,
            color: dark ? const Color(0xFF3B5BFF) : const Color(0xFFFFC46B),
            alpha: dark ? 0.22 : 0.26,
          ),
        ),
        // لمعة قطرية خفيفة تعبر الخلفية.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [
                    Colors.white.withValues(alpha: dark ? 0.07 : 0.35),
                    Colors.white.withValues(alpha: 0.0),
                    Colors.white.withValues(alpha: dark ? 0.04 : 0.18),
                  ],
                  stops: const [0.0, 0.45, 1.0],
                ),
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
