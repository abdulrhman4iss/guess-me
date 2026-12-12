import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../app/theme.dart';

/// زجاج خفيف ونظيف: لمعة زجاجية وحدود مضيئة وشفافية عالية،
/// مع blur خفيف جدًا (sigma 6) فقط حتى يبقى النص والمحتوى
/// حادًا وواضحًا تمامًا — زجاج نقي ولامع، وليس ضبابًا ثقيلًا.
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
    // لمعة علوية لامعة تتدرج للأسفل — شفافية عالية، بلا طبقة بيضاء معتمة.
    final List<Color> fill = gold
        ? [
            AppTheme.gold.withValues(alpha: dark ? 0.20 : 0.22),
            AppTheme.gold.withValues(alpha: dark ? 0.08 : 0.10),
            AppTheme.gold.withValues(alpha: dark ? 0.12 : 0.14),
          ]
        : dark
            ? [
                Colors.white.withValues(alpha: 0.18),
                Colors.white.withValues(alpha: 0.06),
                Colors.white.withValues(alpha: 0.10),
              ]
            : [
                Colors.white.withValues(alpha: 0.90),
                Colors.white.withValues(alpha: 0.60),
                Colors.white.withValues(alpha: 0.75),
              ];
    return Container(
      margin: margin,
      width: width,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          // blur خفيف جدًا فقط (sigma 6) — النص يبقى حادًا.
          filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: Container(
            padding: padding,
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
                    ? AppTheme.gold.withValues(alpha: 0.50)
                    : dark
                        ? Colors.white.withValues(alpha: 0.30)
                        : Colors.white.withValues(alpha: 0.90),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: gold
                      ? AppTheme.gold.withValues(alpha: 0.12)
                      : Colors.black.withValues(alpha: dark ? 0.25 : 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// خلفية زجاجية لكل الصفحات: تدرّج [AppTheme] الحالي +
/// كرات توهج ذهبية/برتقالية خافتة جدًا في الزوايا البعيدة
/// (خارج منطقة النص) حتى لا تغطي المحتوى أو تغبّشه.
class GlassBackground extends StatelessWidget {
  const GlassBackground({super.key, required this.child});

  final Widget child;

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
        // لمعة خفيفة من الأعلى.
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: 180,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withValues(alpha: dark ? 0.05 : 0.30),
                  Colors.white.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        // كرة توهج ذهبية خافتة جدًا — الزاوية العلوية، بعيدة عن النص.
        Positioned(
          top: -110,
          right: -110,
          width: 280,
          height: 280,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppTheme.gold.withValues(alpha: dark ? 0.16 : 0.12),
                  AppTheme.gold.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        // كرة توهج برتقالية خافتة جدًا — الزاوية السفلية، بعيدة عن النص.
        Positioned(
          bottom: -120,
          left: -120,
          width: 300,
          height: 300,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppTheme.orange.withValues(alpha: dark ? 0.12 : 0.10),
                  AppTheme.orange.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
        child,
      ],
    );
  }
}
