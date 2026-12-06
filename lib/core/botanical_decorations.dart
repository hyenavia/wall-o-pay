/// Kumpulan [CustomPainter] untuk menggambar pendaran kabut pinus,
/// cincin kontur lembut, dan bias cahaya alami bertema Misty Pine (Hybrid Mix)
/// pada header, kartu sorotan (HeroCard), dan latar belakang halaman.
library;

import 'package:flutter/material.dart';
import 'theme.dart';

/// Painter pendaran kabut pinus halus untuk header (AppBar & HomeHeader).
class BotanicalCanopyPainter extends CustomPainter {
  const BotanicalCanopyPainter({
    this.color = AppColors.mistySecondary,
    this.opacity = 0.08,
    this.isDark = true,
  });

  final Color color;
  final double opacity;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final w = size.width;
    final h = size.height;

    final glow = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, -0.6),
        radius: 0.9,
        colors: [
          AppColors.mistyDockActive.withValues(alpha: opacity * 0.85),
          AppColors.mistyPrimary.withValues(alpha: opacity * 0.45),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), glow);
  }

  @override
  bool shouldRepaint(covariant BotanicalCanopyPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.opacity != opacity ||
      oldDelegate.isDark != isDark;
}

/// Painter aksen kartu finansial Misty Pine (Eucalyptus Glow & Contour Rings) untuk HeroCard.
class BotanicalHeroCardPainter extends CustomPainter {
  const BotanicalHeroCardPainter({
    this.glowColor = AppColors.mistyPrimary,
    this.lineColor = AppColors.mistySecondary,
    this.isDark = true,
  });

  final Color glowColor;
  final Color lineColor;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final w = size.width;
    final h = size.height;

    // 1. Misty Pine Eucalyptus Glow di sudut kanan atas
    final glowPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.85, -0.75),
        radius: 0.9,
        colors: [
          AppColors.mistyDockActive.withValues(alpha: 0.16),
          AppColors.mistyPrimary.withValues(alpha: 0.10),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), glowPaint);

    // 2. Contour rings halus di sudut kanan bawah
    final strokePaint = Paint()
      ..color = AppColors.mistyDockActive.withValues(alpha: 0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..strokeCap = StrokeCap.round;

    final center = Offset(w * 1.05, h * 1.05);
    canvas.drawCircle(center, w * 0.28, strokePaint);
    canvas.drawCircle(center, w * 0.44, strokePaint);
  }

  @override
  bool shouldRepaint(covariant BotanicalHeroCardPainter oldDelegate) =>
      oldDelegate.glowColor != glowColor ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.isDark != isDark;
}

/// Painter latar belakang utama bertema Misty Pine (Hybrid Mix):
/// bias kabut eucalyptus halus di bagian atas layar.
class BotanicalBackgroundPainter extends CustomPainter {
  const BotanicalBackgroundPainter({
    this.color = AppColors.mistyPrimary,
    this.isDark = false,
  });

  final Color color;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final w = size.width;
    final h = size.height;

    final mistPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.4, -0.75),
        radius: 1.1,
        colors: [
          AppColors.mistyPrimary.withValues(alpha: 0.08),
          AppColors.mistySecondary.withValues(alpha: 0.04),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), mistPaint);
  }

  @override
  bool shouldRepaint(covariant BotanicalBackgroundPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.isDark != isDark;
}
