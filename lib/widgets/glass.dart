import 'package:flutter/material.dart';

import '../app/theme.dart';

/// بطاقة زجاجية خفيفة: تعبئة شفافة متدرجة + حدود ناعمة + لمعة علوية.
///
/// بدون BackdropFilter عمدًا: الـ blur على كل بطاقة كان يثقل الرسم
/// ويبطئ التمرير على الهواتف المتوسطة. المظهر الزجاجي يبقى كاملًا
/// (شفافية، لمعة، حدود مضيئة) لكن بتكلفة رسم بسيطة جدًا،
/// فتبقى الحركة سلسة 60 إطارًا.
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

  /// بطاقة ذهبية هادئة (للبطاقات المميّزة مثل بطاقة الشخصية والفائز).
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    // تعبئة زجاجية هادئة: لمعة علوية خفيفة تذوب للأسفل.
    final List<Color> fill = gold
        ? [
            AppTheme.gold.withValues(alpha: dark ? 0.20 : 0.22),
            AppTheme.gold.withValues(alpha: dark ? 0.08 : 0.10),
          ]
        : dark
            ? [
                Colors.white.withValues(alpha: 0.13),
                Colors.white.withValues(alpha: 0.05),
              ]
            : [
                Colors.white.withValues(alpha: 0.88),
                Colors.white.withValues(alpha: 0.60),
              ];
    return Container(
      margin: margin,
      width: width,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: fill,
        ),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: gold
              ? (dark ? AppTheme.goldLight : AppTheme.goldDeep)
                  .withValues(alpha: 0.55)
              : dark
                  ? Colors.white.withValues(alpha: 0.28)
                  : Colors.white.withValues(alpha: 0.90),
          width: 1.2,
        ),
        boxShadow: [
          // ظل واحد خفيف فقط — أرخص بكثير من الظلال العميقة المتعددة.
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.28 : 0.08),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Stack(
          children: [
            // لمعة زجاجية قطرية خفيفة من الزاوية العلوية.
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.center,
                      colors: [
                        Colors.white.withValues(alpha: dark ? 0.10 : 0.35),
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
    );
  }
}

/// خلفية هادئة لكل الصفحات: تدرّج ناعم + توهجان خفيفان في الزوايا.
///
/// الخلفية داخل RepaintBoundary حتى لا تُعاد رسمها مع تحديثات
/// المحتوى (المؤقت، الوميض، التمرير).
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
        RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              Container(
                decoration: BoxDecoration(
                  gradient: dark
                      ? AppTheme.darkBackground
                      : AppTheme.lightBackground,
                ),
              ),
              // توهج ذهبي هادئ — الزاوية العلوية.
              Positioned(
                top: -110,
                right: -90,
                child: _orb(
                  size: 260,
                  color: AppTheme.gold,
                  alpha: dark ? 0.20 : 0.18,
                ),
              ),
              // توهج دافئ خفيف — الزاوية السفلية.
              Positioned(
                bottom: -120,
                left: -100,
                child: _orb(
                  size: 280,
                  color: AppTheme.orange,
                  alpha: dark ? 0.14 : 0.12,
                ),
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}
