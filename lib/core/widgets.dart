/// Kumpulan komponen UI bersama (reusable widgets) yang dipakai di seluruh fitur,
/// seperti AppBar melengkung (`pageAppBar`), `AppCard`, `HeroCard`, `PeriodSwitcher`, dan `UserAvatar`.
library;

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show SystemUiOverlayStyle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_glyphs/phosphor_glyphs.dart';

import '../data/app_database.dart';
import '../data/prefs.dart';
import '../data/profile.dart';
import '../data/providers.dart';
import 'format.dart';
import 'icons.dart';
import 'l10n.dart';
import 'period.dart';
import 'theme.dart';

/// AppBar bergaya Glassy Dashboard untuk halaman tab utama (Transactions, Budget, Insights).
PreferredSizeWidget pageAppBar(
  BuildContext context, {
  required Widget title,
  List<Widget>? actions,
  Widget? bottom,
  double bottomHeight = 0,
}) {
  final colors = context.themeColors;
  return AppBar(
    title: title,
    actions: actions,
    centerTitle: false,
    backgroundColor: colors.isDark
        ? const Color(0xFF0E051E)
        : colors.headerCanopyTop,
    foregroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.light,
    iconTheme: const IconThemeData(color: Colors.white),
    actionsIconTheme: const IconThemeData(color: Colors.white),
    titleTextStyle: Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w800, color: Colors.white),
    flexibleSpace: ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: Opacity(
                  opacity: colors.isDark ? 0.50 : 0.42,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: 14,
                      sigmaY: 14,
                      tileMode: TileMode.clamp,
                    ),
                    child: Image.asset(
                      colors.verticalBgAsset,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors.isDark
                    ? const [Color(0xB8130829), Color(0xCC0B0418)]
                    : [
                        colors.headerCanopyTop.withValues(alpha: 0.80),
                        colors.headerCanopyBottom.withValues(alpha: 0.88),
                      ],
              ),
            ),
          ),
          if (colors.isDark)
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.85, -0.8),
                    radius: 1.35,
                    colors: [Color(0x36FF4D8D), Color(0x00FF4D8D)],
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
    bottom: PreferredSize(
      preferredSize: Size.fromHeight(bottom != null ? bottomHeight + 1 : 1),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (bottom != null) SizedBox(height: bottomHeight, child: bottom),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: colors.isDark ? 0.18 : 0.28),
          ),
        ],
      ),
    ),
  );
}

/// AppBar bergaya frosted glass untuk halaman sekunder/detail di luar tab utama.
PreferredSizeWidget secondaryAppBar(
  BuildContext context, {
  required Widget title,
  List<Widget>? actions,
  PreferredSizeWidget? bottom,
}) {
  final colors = context.themeColors;
  return AppBar(
    title: title,
    actions: actions,
    centerTitle: false,
    backgroundColor: Colors.transparent,
    foregroundColor: colors.textPrimary,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    systemOverlayStyle: colors.isDark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark,
    iconTheme: IconThemeData(color: colors.textPrimary),
    actionsIconTheme: IconThemeData(color: colors.textPrimary),
    titleTextStyle: Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w700, color: colors.textPrimary),
    flexibleSpace: ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          ExcludeSemantics(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: Opacity(
                  opacity: colors.isDark ? 0.44 : 0.36,
                  child: ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: 14,
                      sigmaY: 14,
                      tileMode: TileMode.clamp,
                    ),
                    child: Image.asset(
                      colors.verticalBgAsset,
                      fit: BoxFit.cover,
                      alignment: Alignment.topCenter,
                      gaplessPlayback: true,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                    ),
                  ),
                ),
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors.isDark
                    ? const [Color(0xC2130829), Color(0xD40B0418)]
                    : const [Color(0xD9F0EAF8), Color(0xE6EBE5F4)],
              ),
            ),
          ),
        ],
      ),
    ),
    bottom:
        bottom ??
        PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: colors.glassBorder.withValues(
              alpha: colors.isDark ? 0.65 : 0.85,
            ),
          ),
        ),
  );
}

/// Gaya field input yang seragam untuk tema Vice City Sunset & Daylight.
InputDecoration appInput(
  BuildContext context, {
  String? label,
  String? hint,
  Widget? prefixIcon,
  String? prefixText,
  String? helper,
  Widget? suffixIcon,
}) {
  final scheme = Theme.of(context).colorScheme;
  final colors = context.themeColors;
  OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: c, width: w),
  );
  return InputDecoration(
    labelText: label,
    labelStyle: TextStyle(
      color: colors.accentSecondary.withValues(
        alpha: colors.isDark ? 0.9 : 1.0,
      ),
      fontWeight: FontWeight.w600,
    ),
    hintText: hint,
    hintStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.65)),
    prefixIcon: prefixIcon,
    prefixText: prefixText,
    prefixStyle: TextStyle(color: colors.primary, fontWeight: FontWeight.w700),
    helperText: helper,
    helperStyle: TextStyle(color: scheme.onSurface.withValues(alpha: 0.72)),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: colors.isDark ? colors.glassSurface : colors.surfaceContainer,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    border: border(colors.isDark ? colors.glassBorder : colors.inputBorder),
    enabledBorder: border(
      colors.isDark ? colors.glassBorder : colors.inputBorder,
    ),
    focusedBorder: border(
      colors.isDark ? colors.primary.withValues(alpha: 0.75) : colors.primary,
      1.5,
    ),
  );
}

/// Nama kategori yang ikut diterjemahkan (untuk kategori bawaan).
String categoryName(BuildContext context, Category? c) =>
    context.tr(c?.name ?? 'Uncategorized');

/// Warna progres anggaran: hijau/primary, kuning mendekati batas, merah jika lewat.
Color budgetColor(double ratio, ColorScheme scheme, [AppThemeColors? colors]) {
  if (ratio > 1) return colors?.expense ?? AppColors.expense;
  if (ratio >= 0.8) return colors?.warning ?? AppColors.warning;
  return scheme.primary;
}

/// Pembungkus sentuhan taktil 0ms berbasis [Listener] yang memberikan respons tekan instan
/// pada kartu kaca, chip, maupun tab tanpa mengganggu gesture gulir vertikal maupun callback [InkWell].
class TactilePressSurface extends StatefulWidget {
  const TactilePressSurface({
    super.key,
    required this.child,
    this.pressedScale = 0.975,
  });

  final Widget child;
  final double pressedScale;

  @override
  State<TactilePressSurface> createState() => _TactilePressSurfaceState();
}

class _TactilePressSurfaceState extends State<TactilePressSurface> {
  bool _pressed = false;
  Offset? _downPosition;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        _downPosition = event.position;
        _setPressed(true);
      },
      onPointerMove: (event) {
        final start = _downPosition;
        if (_pressed &&
            start != null &&
            (event.position - start).distance > 10.0) {
          _setPressed(false);
        }
      },
      onPointerUp: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      onPointerCancel: (_) {
        _downPosition = null;
        _setPressed(false);
      },
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: Duration(milliseconds: _pressed ? 80 : 180),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}

/// Pelukis garis tepi kaca spekular diagonal (rim lighting) khas Glassy Dashboard V24.
/// Memantulkan sorotan terang di sudut kiri-atas, meredup lembut di tengah, lalu
/// memberi pantulan sekunder tipis di sudut kanan-bawah.
class GlassRimBorderPainter extends CustomPainter {
  const GlassRimBorderPainter({
    required this.radius,
    required this.isDark,
    this.featured = false,
    this.strokeWidth = 1.15,
    this.accentColor,
  });

  final double radius;
  final bool isDark;
  final bool featured;
  final double strokeWidth;
  final Color? accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(strokeWidth / 2),
      Radius.circular(math.max(0, radius - strokeWidth / 2)),
    );

    final topColor = isDark
        ? Colors.white.withValues(alpha: featured ? 0.50 : 0.40)
        : Colors.white.withValues(alpha: 0.94);
    final midColor = featured && accentColor != null
        ? accentColor!.withValues(alpha: isDark ? 0.30 : 0.24)
        : (isDark
              ? Colors.white.withValues(alpha: 0.08)
              : const Color(0xFFCFC2E3).withValues(alpha: 0.52));
    final bottomColor = isDark
        ? (featured && accentColor != null
              ? accentColor!.withValues(alpha: 0.42)
              : Colors.white.withValues(alpha: 0.22))
        : Colors.white.withValues(alpha: 0.72);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        stops: const [0.0, 0.48, 1.0],
        colors: [topColor, midColor, bottomColor],
      ).createShader(rect);

    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant GlassRimBorderPainter oldDelegate) =>
      oldDelegate.radius != radius ||
      oldDelegate.isDark != isDark ||
      oldDelegate.featured != featured ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.accentColor != accentColor;
}

/// Kartu kaca buram optik (True Frosted Acrylic Glass) bergaya Glassy Dashboard V24
/// menggunakan [BackdropFilter.grouped] agar berbagi 1 GPU pass dengan [AmbientGlassCanvas],
/// dilengkapi rim lighting diagonal serta respons tekan taktil 0ms saat disentuh.
/// Mendukung mode [featured] untuk kartu fokus utama.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.featured = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool featured;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    const radius = 22.0;
    final borderRadius = BorderRadius.circular(radius);

    final gradientColors = featured
        ? (colors.isDark
              ? [
                  colors.featuredSurface.withValues(alpha: 0.74),
                  colors.featuredSurface.withValues(alpha: 0.48),
                ]
              : [
                  colors.featuredSurface.withValues(alpha: 0.76),
                  colors.featuredSurface.withValues(alpha: 0.60),
                ])
        : (colors.isDark
              ? const [Color(0x42261144), Color(0x28140829)]
              : const [Color(0xB3F7F4FC), Color(0x91EBE4F7)]);

    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: colors.isDark ? 0.24 : 0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter.grouped(
          filter: ImageFilter.blur(
            sigmaX: 16,
            sigmaY: 16,
            tileMode: TileMode.clamp,
          ),
          child: CustomPaint(
            foregroundPainter: GlassRimBorderPainter(
              radius: radius,
              isDark: colors.isDark,
              featured: featured,
              strokeWidth: featured ? 1.25 : 1.05,
              accentColor: colors.primary,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                clipBehavior: Clip.antiAlias,
                borderRadius: borderRadius,
                child: Stack(
                  children: [
                    // Pantulan kilau kaca akrilik diagonal lembut dari sudut kiri-atas
                    Positioned.fill(
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              stops: const [0.0, 0.36, 1.0],
                              colors: [
                                Colors.white.withValues(
                                  alpha: colors.isDark ? 0.14 : 0.34,
                                ),
                                Colors.white.withValues(alpha: 0.0),
                                Colors.white.withValues(
                                  alpha: colors.isDark ? 0.04 : 0.10,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Garis kilau spekular tipis di tepi atas kartu
                    Positioned(
                      top: 0,
                      left: 20,
                      right: 20,
                      height: 1,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                colors.glassHighlight.withValues(alpha: 0.0),
                                colors.glassHighlight,
                                colors.glassHighlight.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onTap,
                      child: Padding(padding: padding, child: child),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    return TactilePressSurface(child: card);
  }
}

/// Kartu sorotan kaca kristal berwarna (HeroCard) untuk saldo, total anggaran,
/// dan sorotan utama bergaya Glassy V24 dengan [BackdropFilter.grouped] & rim lighting.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    const radius = 26.0;
    final borderRadius = BorderRadius.circular(radius);

    return TactilePressSurface(
      pressedScale: 0.985,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: [
            BoxShadow(
              color: colors.accentHeroStart.withValues(
                alpha: colors.isDark ? 0.30 : 0.24,
              ),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: BackdropFilter.grouped(
            filter: ImageFilter.blur(
              sigmaX: 20,
              sigmaY: 20,
              tileMode: TileMode.clamp,
            ),
            child: CustomPaint(
              foregroundPainter: GlassRimBorderPainter(
                radius: radius,
                isDark: true,
                featured: true,
                strokeWidth: 1.25,
                accentColor: Colors.white,
              ),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      colors.accentHeroStart.withValues(
                        alpha: colors.isDark ? 0.80 : 0.84,
                      ),
                      colors.accentHeroEnd.withValues(
                        alpha: colors.isDark ? 0.64 : 0.74,
                      ),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    // Tekstur ilustrasi hero sesuai tema aktif di bawah lapisan kristal
                    Positioned.fill(
                      child: ExcludeSemantics(
                        child: IgnorePointer(
                          child: Opacity(
                            opacity: colors.isDark ? 0.14 : 0.18,
                            child: Image.asset(
                              colors.heroBgAsset,
                              fit: BoxFit.cover,
                              alignment: Alignment.center,
                              gaplessPlayback: true,
                              errorBuilder: (_, _, _) =>
                                  const SizedBox.shrink(),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Pantulan kaca diagonal & sorotan akrilik di sudut kanan atas
                    const Positioned.fill(
                      child: ExcludeSemantics(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                stops: [0.0, 0.40, 1.0],
                                colors: [
                                  Color(0x36FFFFFF),
                                  Color(0x00FFFFFF),
                                  Color(0x14FFFFFF),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Positioned.fill(
                      child: ExcludeSemantics(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(0.85, -0.75),
                                radius: 1.15,
                                colors: [Color(0x2EFFFFFF), Color(0x00FFFFFF)],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Kilau spekular tipis di tepi atas kartu
                    const Positioned(
                      top: 0,
                      left: 24,
                      right: 24,
                      height: 1.2,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Color(0x00FFFFFF),
                                Color(0x88FFFFFF),
                                Color(0x00FFFFFF),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: padding,
                      child: DefaultTextStyle.merge(
                        style: const TextStyle(color: Colors.white),
                        child: child,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Lencana ikon kategori persegi membulat bergaya Vice City Sunset & Daylight.
class CategoryBadge extends StatelessWidget {
  const CategoryBadge({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
    this.categoryKey,
  });

  final IconData icon;
  final Color color;
  final double size;
  final String? categoryKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final duotoneIcon = phosphorForCategoryOrIcon(categoryKey, icon);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(size * 0.32),
      side: BorderSide(
        color: color.withValues(alpha: colors.isDark ? 0.30 : 0.24),
        width: 1.0,
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: ShapeDecoration(
        color: color.withValues(alpha: colors.isDark ? 0.15 : 0.12),
        shape: shape,
      ),
      child: Center(
        child: AppDuotoneIcon(duotoneIcon, size: size * 0.56, color: color),
      ),
    );
  }
}

/// Indikator bilah progres horizontal dengan ujung membulat dan animasi sapuan halus
/// yang ikut terputar ulang saat perpindahan tab melalui [TabReplayScope].
class AppProgressBar extends StatelessWidget {
  const AppProgressBar({
    super.key,
    required this.value,
    this.color,
    this.backgroundColor,
    this.height = 8,
  });

  final double value;
  final Color? color;
  final Color? backgroundColor;
  final double height;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final clamped = value.clamp(0.0, 1.0).toDouble();
    final epoch = TabReplayScope.epochOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget buildBar(double v) => ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: LinearProgressIndicator(
        value: v,
        minHeight: height,
        color: color ?? scheme.primary,
        backgroundColor: backgroundColor ?? scheme.outlineVariant,
      ),
    );

    if (disableAnimations) {
      return buildBar(clamped);
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(epoch),
      tween: Tween<double>(begin: 0.0, end: clamped),
      duration: const Duration(milliseconds: 680),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) => buildBar(animatedValue),
    );
  }
}

/// Chip pilihan bergaya kapsul stadium bertema Enchanted Glasshouse.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.subtitle,
    this.icon,
    this.categoryKey,
    this.duotoneIcon,
  });

  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onSelected;
  final IconData? icon;
  final String? categoryKey;
  final PhosphorDuotoneIconData? duotoneIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final resolvedDuotone =
        duotoneIcon ??
        phosphorForKey(categoryKey) ??
        (icon != null ? phosphorForIcon(icon!) : null);
    final fg = selected
        ? (colors.isDark ? colors.textPrimary : colors.onPrimary)
        : colors.textPrimary;
    final iconColor = selected
        ? (colors.isDark ? colors.primary : colors.onPrimary)
        : colors.accentSecondary;

    Widget? avatarWidget;
    if (resolvedDuotone != null) {
      avatarWidget = AppDuotoneIcon(
        resolvedDuotone,
        size: 17,
        color: iconColor,
      );
    } else if (icon != null) {
      avatarWidget = Icon(icon, size: 18, color: iconColor);
    }

    return TactilePressSurface(
      pressedScale: 0.95,
      child: ChoiceChip(
        avatar: avatarWidget,
        label: subtitle == null
            ? Text(label)
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? (colors.isDark
                                ? colors.primary
                                : colors.onPrimary.withValues(alpha: 0.9))
                          : colors.accentSecondary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
        selected: selected,
        onSelected: (_) => onSelected(),
        showCheckmark: false,
        selectedColor: colors.isDark ? colors.featuredSurface : colors.primary,
        backgroundColor: colors.isDark
            ? colors.surfaceContainer.withValues(alpha: 0.65)
            : colors.surfaceContainer,
        side: BorderSide(
          color: selected
              ? colors.primary.withValues(alpha: colors.isDark ? 0.75 : 1.0)
              : (colors.isDark ? colors.borderOutline : colors.inputBorder),
          width: selected ? 1.2 : 1.0,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        labelStyle: TextStyle(
          color: fg,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
        ),
      ),
    );
  }
}

/// Judul bagian (section) dengan opsi tombol aksi di sisi kanan.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: colors.accentSecondary,
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(actionLabel!),
                  const SizedBox(width: 4),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 11),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Pemilih periode "‹ April 2025 ›" (bulan) atau "‹ 21 Apr – 27 Apr 2025 ›" (minggu).
class PeriodSwitcher extends ConsumerWidget {
  const PeriodSwitcher({super.key, this.compact = false, this.onDark = false});

  final bool compact;

  /// Teks dan ikon putih, untuk dipakai di atas header gelap.
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.themeColors;
    final period = ref.watch(selectedPeriodProvider);
    final notifier = ref.read(selectedAnchorProvider.notifier);
    final style = compact
        ? Theme.of(context).textTheme.labelLarge
        : Theme.of(context).textTheme.titleMedium;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: context.tr('Previous period'),
          visualDensity: compact ? VisualDensity.compact : null,
          onPressed: () => notifier.step(-1),
          color: onDark ? Colors.white : colors.accentSecondary,
          icon: const Icon(Icons.chevron_left),
        ),
        Flexible(
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position:
                    Tween<Offset>(
                      begin: const Offset(0, 0.14),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(parent: anim, curve: Curves.easeOutCubic),
                    ),
                child: child,
              ),
            ),
            child: Text(
              period.label(),
              key: ValueKey(period.label()),
              overflow: TextOverflow.ellipsis,
              style: style?.copyWith(
                fontWeight: FontWeight.w700,
                color: onDark ? Colors.white : colors.textPrimary,
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: context.tr('Next period'),
          visualDensity: compact ? VisualDensity.compact : null,
          onPressed: () => notifier.step(1),
          color: onDark ? Colors.white : colors.accentSecondary,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    );
  }
}

/// Pilihan Monthly / Weekly.
class PeriodTypeToggle extends ConsumerWidget {
  const PeriodTypeToggle({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.themeColors;
    final type = ref.watch(appPrefsProvider.select((p) => p.periodType));
    if (compact) {
      final isMonthly = type == PeriodType.monthly;
      final shape = RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.glassBorder, width: 1.0),
      );

      return InkWell(
        customBorder: shape,
        onTap: () {
          final next = isMonthly ? PeriodType.weekly : PeriodType.monthly;
          ref.read(appPrefsProvider.notifier).setPeriodType(next);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: ShapeDecoration(color: colors.glassSurface, shape: shape),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isMonthly
                    ? Icons.calendar_month_outlined
                    : Icons.view_week_outlined,
                size: 15,
                color: colors.accentSecondary,
              ),
              const SizedBox(width: 5),
              Text(
                context.tr(isMonthly ? 'Monthly' : 'Weekly'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return SegmentedButton<PeriodType>(
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: PeriodType.monthly,
          icon: const Icon(Icons.calendar_month_outlined, size: 18),
          label: Text(context.tr('Monthly')),
        ),
        ButtonSegment(
          value: PeriodType.weekly,
          icon: const Icon(Icons.view_week_outlined, size: 18),
          label: Text(context.tr('Weekly')),
        ),
      ],
      selected: {type},
      onSelectionChanged: (s) =>
          ref.read(appPrefsProvider.notifier).setPeriodType(s.first),
    );
  }
}

/// Foto profil lingkaran organik pengguna. Jika belum ada foto, tampil inisial nickname.
/// Avatar foto profil bulat bersih (foto pengguna atau huruf inisial).
class UserAvatar extends ConsumerWidget {
  const UserAvatar({
    super.key,
    this.size = 48,
    this.onTap,
    this.heroTag,
    this.withGlassFrame = false,
  });

  final double size;
  final VoidCallback? onTap;
  final String? heroTag;
  final bool withGlassFrame;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final photoImage = ref.watch(profileProvider.select((s) => s.photoImage));
    final name = ref.watch(displayNameProvider) ?? '?';

    final initialText = Text(
      (name.isEmpty ? '?' : String.fromCharCode(name.runes.first))
          .toUpperCase(),
      style: TextStyle(
        fontSize: size * 0.4,
        fontWeight: FontWeight.w800,
        color: scheme.onPrimaryContainer,
      ),
    );

    final avatarCore = CircleAvatar(
      radius: size / 2,
      backgroundColor: scheme.primaryContainer,
      child: photoImage == null
          ? initialText
          : ClipOval(
              child: Image(
                image: photoImage,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(child: initialText),
              ),
            ),
    );

    final core = heroTag != null
        ? Hero(tag: heroTag!, child: avatarCore)
        : avatarCore;

    return onTap == null
        ? core
        : InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: core,
          );
  }
}

/// Helper untuk menentukan path ilustrasi kosong Tropical Neon Finance berdasarkan [IconData].
String resolveEmptyIllustration(IconData icon) {
  if (icon == Icons.receipt ||
      icon == Icons.receipt_long ||
      icon == Icons.receipt_long_outlined ||
      icon == Icons.account_balance_wallet ||
      icon == Icons.account_balance_wallet_outlined ||
      icon == Icons.wallet ||
      icon == Icons.payments ||
      icon == Icons.payment ||
      icon == Icons.swap_horiz) {
    return 'assets/new_asset/ui/empty_wallet.png';
  }
  if (icon == Icons.pie_chart ||
      icon == Icons.pie_chart_outline ||
      icon == Icons.pie_chart_rounded ||
      icon == Icons.donut_large) {
    return 'assets/new_asset/ui/empty_budget.png';
  }
  if (icon == Icons.savings ||
      icon == Icons.savings_outlined ||
      icon == Icons.flag ||
      icon == Icons.flag_outlined ||
      icon == Icons.track_changes ||
      icon == Icons.eco_outlined ||
      icon == Icons.eco) {
    return 'assets/illustrations/empty_savings.png';
  }
  if (icon == Icons.insights ||
      icon == Icons.insights_outlined ||
      icon == Icons.bar_chart ||
      icon == Icons.show_chart ||
      icon == Icons.trending_up) {
    return 'assets/new_asset/ui/weekly_monthly_summary.png';
  }
  if (icon == Icons.search ||
      icon == Icons.search_rounded ||
      icon == Icons.search_off ||
      icon == Icons.search_off_rounded ||
      icon == Icons.filter_list) {
    return 'assets/new_asset/ui/no_data_state.png';
  }
  if (icon == Icons.notifications ||
      icon == Icons.notifications_outlined ||
      icon == Icons.notifications_off_outlined ||
      icon == Icons.repeat ||
      icon == Icons.repeat_rounded ||
      icon == Icons.event_repeat ||
      icon == Icons.alarm) {
    return 'assets/illustrations/empty_notifications.png';
  }
  return 'assets/new_asset/ui/empty_wallet.png';
}

/// Tampilan informasi saat daftar masih kosong dengan ilustrasi Tropical Neon Finance.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.message,
    this.illustrationAsset,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? illustrationAsset;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final illustration = illustrationAsset ?? resolveEmptyIllustration(icon);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              illustration,
              width: 140,
              height: 140,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.medium,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.textMuted,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Dialog input nominal. Mengembalikan null jika dibatalkan.
Future<int?> showAmountDialog(
  BuildContext context, {
  required String title,
  int? initial,
  String? helper,
}) {
  return showDialog<int>(
    context: context,
    builder: (_) =>
        _AmountDialog(title: title, initial: initial, helper: helper),
  );
}

class _AmountDialog extends StatefulWidget {
  const _AmountDialog({required this.title, this.initial, this.helper});

  final String title;
  final int? initial;
  final String? helper;

  @override
  State<_AmountDialog> createState() => _AmountDialogState();
}

class _AmountDialogState extends State<_AmountDialog> {
  late final TextEditingController _controller = TextEditingController(
    text: formatThousands(widget.initial ?? 0),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlassDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: amountFormatters(),
        decoration: appInput(
          context,
          prefixText: currencyInputPrefix,
          helper: widget.helper,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(context.tr('Cancel')),
        ),
        FilledButton(
          onPressed: () =>
              Navigator.pop(context, parseAmount(_controller.text)),
          child: Text(context.tr('Save')),
        ),
      ],
    );
  }
}

/// Kartu keadaan kosong bergaya Vice City Sunset dengan ilustrasi dan ajakan positif.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
    this.icon = Icons.receipt_long_outlined,
    this.illustrationAsset,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final IconData icon;
  final String? illustrationAsset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final illustration = illustrationAsset ?? resolveEmptyIllustration(icon);

    return HeroCard(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
      child: Column(
        children: [
          Image.asset(
            illustration,
            width: 124,
            height: 124,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.isDark ? colors.textPrimary : Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.isDark
                  ? colors.textMuted
                  : Colors.white.withValues(alpha: 0.85),
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 18),
            FilledButton(
              onPressed: onAction,
              style: FilledButton.styleFrom(
                backgroundColor: colors.isDark ? colors.primary : Colors.white,
                foregroundColor: colors.isDark
                    ? colors.onPrimary
                    : colors.primary,
                minimumSize: const Size.fromHeight(48),
              ),
              child: Text(actionLabel!),
            ),
          ],
        ],
      ),
    );
  }
}

/// GlobalKey untuk root ScaffoldMessenger agar SnackBar dapat dipanggil secara konsisten
/// dari mana saja, termasuk setelah modal/bottom sheet ditutup.
final GlobalKey<ScaffoldMessengerState> rootScaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

/// Tampilkan SnackBar floating dengan tombol aksi "Urungkan (Undo)".
void showUndoSnackBar({
  BuildContext? context,
  required String message,
  required Future<void> Function() onUndo,
  Duration duration = const Duration(seconds: 4),
}) {
  final messenger =
      rootScaffoldMessengerKey.currentState ??
      (context != null && context.mounted
          ? ScaffoldMessenger.maybeOf(context)
          : null);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: duration,
      action: SnackBarAction(
        label: trG('Undo'),
        textColor: context != null
            ? Theme.of(context).colorScheme.primary
            : AppColors.sage,
        onPressed: () async {
          await onUndo();
          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Text(trG('Item restored')),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    ),
  );
}

typedef ViceCityBackgroundSheet = BotanicalBackgroundSheet;

/// Alias kompatibilitas yang mendelegasikan latar belakang ke [AmbientGlassCanvas].
class BotanicalBackgroundSheet extends StatelessWidget {
  const BotanicalBackgroundSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AmbientGlassCanvas(child: child);
  }
}

/// Scope ringan untuk memicu pemutaran ulang animasi masuk kartu, angka, dan cincin progres
/// saat pengguna berpindah tab utama tanpa mereset state halaman maupun posisi gulir.
class TabReplayScope extends InheritedWidget {
  const TabReplayScope({super.key, required this.epoch, required super.child});

  final int epoch;

  static int epochOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<TabReplayScope>()
            ?.epoch ??
        0;
  }

  @override
  bool updateShouldNotify(TabReplayScope oldWidget) => oldWidget.epoch != epoch;
}

/// Kanvas latar belakang Glassy Dashboard V24 dengan wallpaper tema ter-blur ringan,
/// lapisan scrim kontras, dan tiga orb cahaya ambient dengan parallax saat daftar digulirkan.
class AmbientGlassCanvas extends StatefulWidget {
  const AmbientGlassCanvas({super.key, required this.child});

  final Widget child;

  @override
  State<AmbientGlassCanvas> createState() => _AmbientGlassCanvasState();
}

class _AmbientGlassCanvasState extends State<AmbientGlassCanvas>
    with SingleTickerProviderStateMixin {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  final ValueNotifier<double> _scrollProgress = ValueNotifier<double>(0.0);
  bool _started = false;
  int _lastEpoch = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final epoch = TabReplayScope.epochOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _entrance.value = 1.0;
      _started = true;
      _lastEpoch = epoch;
    } else if (!_started) {
      _started = true;
      _lastEpoch = epoch;
      _entrance.forward();
    } else if (epoch != _lastEpoch) {
      _lastEpoch = epoch;
      _entrance.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _scrollProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors.isDark
              ? const [Color(0xFF0A0418), Color(0xFF130829), Color(0xFF090415)]
              : const [Color(0xFFE7E1F2), Color(0xFFEFEBF8), Color(0xFFE5DFF0)],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: Image.asset(
                    colors.verticalBgAsset,
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    gaplessPlayback: true,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: colors.isDark
                          ? const [
                              Color(0x520A0418),
                              Color(0x6E120726),
                              Color(0x8A090415),
                            ]
                          : const [
                              Color(0x5CEBE5F4),
                              Color(0x73EFEBF8),
                              Color(0x88E5DFF0),
                            ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: RepaintBoundary(
                  child: CustomPaint(
                    isComplex: true,
                    painter: _AmbientOrbPainter(
                      isDark: colors.isDark,
                      entrance: _entrance,
                      scrollProgress: _scrollProgress,
                    ),
                  ),
                ),
              ),
            ),
          ),
          BackdropGroup(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (!disableAnimations &&
                    notification.metrics.axis == Axis.vertical) {
                  final next = (notification.metrics.pixels / 480.0).clamp(
                    0.0,
                    1.0,
                  );
                  if ((next - _scrollProgress.value).abs() > 0.004) {
                    _scrollProgress.value = next;
                  }
                }
                return false;
              },
              child: widget.child,
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientOrbPainter extends CustomPainter {
  _AmbientOrbPainter({
    required this.isDark,
    required this.entrance,
    required this.scrollProgress,
  }) : super(repaint: Listenable.merge([entrance, scrollProgress]));

  final bool isDark;
  final Animation<double> entrance;
  final ValueNotifier<double> scrollProgress;

  @override
  void paint(Canvas canvas, Size size) {
    final maxDim = math.max(size.width, size.height);
    if (maxDim <= 0) return;

    final entranceShift =
        (1.0 - Curves.easeOutCubic.transform(entrance.value)) * 26.0;
    final scrollShift = scrollProgress.value * 26.0;

    void drawOrb(Offset center, double radius, Color color, double alpha) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0.0),
          ],
        ).createShader(rect);
      canvas.drawCircle(center, radius, paint);
    }

    drawOrb(
      Offset(
        size.width * 0.90 - scrollShift * 0.4,
        size.height * 0.08 - entranceShift - scrollShift * 0.8,
      ),
      maxDim * 0.62,
      AppColors.sunsetMagenta,
      isDark ? 0.24 : 0.11,
    );
    drawOrb(
      Offset(
        size.width * 0.10 + entranceShift * 0.5 + scrollShift * 0.6,
        size.height * 0.42 + scrollShift * 0.5,
      ),
      maxDim * 0.55,
      AppColors.neonCyan,
      isDark ? 0.14 : 0.08,
    );
    drawOrb(
      Offset(
        size.width * 0.85 - scrollShift * 0.5,
        size.height * 0.88 + entranceShift * 0.6 - scrollShift * 0.9,
      ),
      maxDim * 0.58,
      AppColors.neonPurple,
      isDark ? 0.18 : 0.07,
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientOrbPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.entrance != entrance ||
      oldDelegate.scrollProgress != scrollProgress;
}

/// Efek kemunculan berurutan (staggered scale + fade + slide) satu-arah berbasis [Interval]
/// tanpa Timer terpisah dan menghormati [MediaQuery.disableAnimationsOf].
class StaggeredFadeSlide extends StatefulWidget {
  const StaggeredFadeSlide({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 440),
    this.offsetY = 18.0,
    this.beginScale = 0.94,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final double beginScale;

  @override
  State<StaggeredFadeSlide> createState() => _StaggeredFadeSlideState();
}

class _StaggeredFadeSlideState extends State<StaggeredFadeSlide>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fade;
  late final Animation<double> _motion;
  bool _started = false;
  int _lastEpoch = 0;

  @override
  void initState() {
    super.initState();
    final totalMs = math.max(
      1,
      widget.delay.inMilliseconds + widget.duration.inMilliseconds,
    );
    final startFrac = (widget.delay.inMilliseconds / totalMs).clamp(0.0, 0.95);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    _fade = CurvedAnimation(
      parent: _controller,
      curve: Interval(startFrac, 1.0, curve: Curves.easeOutCubic),
    );
    _motion = CurvedAnimation(
      parent: _controller,
      curve: Interval(
        startFrac,
        1.0,
        curve: const Cubic(0.22, 1.10, 0.36, 1.0),
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final epoch = TabReplayScope.epochOf(context);
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
      _started = true;
      _lastEpoch = epoch;
    } else if (!_started) {
      _started = true;
      _lastEpoch = epoch;
      _controller.forward();
    } else if (epoch != _lastEpoch) {
      _lastEpoch = epoch;
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final f = _fade.value.clamp(0.0, 1.0);
        final m = _motion.value;
        final scale = widget.beginScale + (1.0 - widget.beginScale) * m;
        return Opacity(
          opacity: f,
          child: Transform.translate(
            offset: Offset(0, widget.offsetY * (1.0 - m)),
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.center,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Widget angka finansial dengan animasi roll-up / counter naik yang halus.
/// Mendukung aksesibilitas (otomatis di-bypass jika [MediaQuery.disableAnimationsOf] bernilai true).
class AnimatedMoneyCounter extends StatelessWidget {
  const AnimatedMoneyCounter({
    super.key,
    required this.amount,
    this.style,
    this.duration = const Duration(milliseconds: 650),
    this.curve = Curves.easeOutCubic,
    this.prefix = '',
  });

  final int amount;
  final TextStyle? style;
  final Duration duration;
  final Curve curve;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final epoch = TabReplayScope.epochOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      return Text(
        '$prefix${rupiah(amount)}',
        style: style,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(epoch),
      tween: Tween<double>(begin: 0.0, end: amount.toDouble()),
      duration: duration,
      curve: curve,
      builder: (context, value, child) {
        return Text(
          '$prefix${rupiah(value.round())}',
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

/// Indikator cincin progres melingkar (radial progress ring) bergaya Glassy Dashboard
/// dengan animasi halus yang menghormati preferensi aksesibilitas [MediaQuery.disableAnimationsOf].
class RadialProgressRing extends StatelessWidget {
  const RadialProgressRing({
    super.key,
    required this.progress,
    required this.color,
    this.trackColor,
    this.size = 68,
    this.strokeWidth = 6.5,
    this.duration = const Duration(milliseconds: 760),
    this.center,
    this.centerBuilder,
  });

  final double progress;
  final Color color;
  final Color? trackColor;
  final double size;
  final double strokeWidth;
  final Duration duration;
  final Widget? center;
  final Widget Function(double animatedProgress)? centerBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final clamped = progress.clamp(0.0, 1.0).toDouble();
    final effectiveTrack =
        trackColor ??
        colors.borderOutline.withValues(alpha: colors.isDark ? 0.45 : 0.55);
    final epoch = TabReplayScope.epochOf(context);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget paintRing(double val) {
      final centerChild = centerBuilder != null ? centerBuilder!(val) : center;
      return SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _RadialRingPainter(
            progress: val,
            color: color,
            trackColor: effectiveTrack,
            strokeWidth: strokeWidth,
          ),
          child: centerChild != null ? Center(child: centerChild) : null,
        ),
      );
    }

    if (disableAnimations) {
      return paintRing(clamped);
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(epoch),
      tween: Tween<double>(begin: 0.0, end: clamped),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => paintRing(value),
    );
  }
}

class _RadialRingPainter extends CustomPainter {
  const _RadialRingPainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final arcPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * progress, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _RadialRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Busur meteran setengah lingkaran (180°) bergaya Glassy V7 dengan ujung bulat,
/// efek glow lembut, dan animasi sweep yang menghormati `disableAnimationsOf`.
class SemiCircleGauge extends StatelessWidget {
  const SemiCircleGauge({
    super.key,
    required this.progress,
    required this.color,
    required this.trackColor,
    this.width = 96,
    this.strokeWidth = 7.5,
    this.duration = const Duration(milliseconds: 780),
    this.centerBuilder,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double width;
  final double strokeWidth;
  final Duration duration;
  final Widget Function(double value)? centerBuilder;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final epoch = TabReplayScope.epochOf(context);
    final height = width * 0.58;

    Widget paintGauge(double val) {
      return SizedBox(
        width: width,
        height: height,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SemiCircleGaugePainter(
                  progress: val,
                  color: color,
                  trackColor: trackColor,
                  strokeWidth: strokeWidth,
                ),
              ),
            ),
            if (centerBuilder != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: centerBuilder!(val),
              ),
          ],
        ),
      );
    }

    if (disableAnimations) {
      return paintGauge(clamped);
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey<int>(epoch),
      tween: Tween<double>(begin: 0.0, end: clamped),
      duration: duration,
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => paintGauge(value),
    );
  }
}

class _SemiCircleGaugePainter extends CustomPainter {
  const _SemiCircleGaugePainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = (size.width - strokeWidth) / 2;
    if (radius <= 0) return;

    final center = Offset(size.width / 2, size.height - strokeWidth / 2);
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, math.pi, false, trackPaint);

    if (progress <= 0) return;

    final sweep = math.pi * progress;

    // Soft outer glow under active arc
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth + 4.5
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
    canvas.drawArc(rect, math.pi, sweep, false, glowPaint);

    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: math.pi,
        endAngle: math.pi * 2,
        colors: [
          color.withValues(alpha: 0.72),
          color,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, math.pi, sweep, false, arcPaint);
  }

  @override
  bool shouldRepaint(covariant _SemiCircleGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Kontainer modal bottom sheet bergaya True Glassy V24 (frosted acrylic + specular rim)
/// agar seluruh modal sheet kustom menyatu dengan estetika Vice City Sunset & Daylight.
class GlassSheetContainer extends StatelessWidget {
  const GlassSheetContainer({
    super.key,
    required this.child,
    this.borderRadius = const BorderRadius.vertical(top: Radius.circular(28)),
    this.margin,
    this.padding,
    this.accentBorderColor,
    this.showDragHandle = false,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final Color? accentBorderColor;
  final bool showDragHandle;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final topBorderColor = accentBorderColor != null
        ? accentBorderColor!.withValues(alpha: colors.isDark ? 0.48 : 0.40)
        : (colors.isDark
              ? Colors.white.withValues(alpha: 0.24)
              : Colors.white.withValues(alpha: 0.92));

    final innerChild = showDragHandle
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.textMuted.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Flexible(child: child),
            ],
          )
        : child;

    final surface = ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
        child: BackdropGroup(
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: colors.isDark
                    ? const [Color(0xC9210F40), Color(0xDC0E0521)]
                    : const [Color(0xE8F7F4FC), Color(0xDCF0E9FA)],
              ),
              border: Border.all(color: topBorderColor, width: 1.1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(
                    alpha: colors.isDark ? 0.42 : 0.14,
                  ),
                  blurRadius: 26,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: innerChild,
          ),
        ),
      ),
    );

    if (margin != null) {
      return Padding(padding: margin!, child: surface);
    }
    return surface;
  }
}

/// Dialog bergaya True Glassy V24 (frosted acrylic + GlassRimBorderPainter) pengganti
/// `AlertDialog` biasa agar seluruh dialog input & konfirmasi konsisten dengan tema kaca.
class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.maxWidth = 420,
    this.padding = const EdgeInsets.fromLTRB(24, 22, 24, 18),
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(28);

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
            child: BackdropGroup(
              child: CustomPaint(
                foregroundPainter: GlassRimBorderPainter(
                  radius: 28,
                  isDark: colors.isDark,
                ),
                child: Container(
                  padding: padding,
                  decoration: BoxDecoration(
                    borderRadius: radius,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: colors.isDark
                          ? const [Color(0xC9241044), Color(0xDC0E0521)]
                          : const [Color(0xEEFAF8FE), Color(0xE0EFE8FA)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: colors.isDark ? 0.45 : 0.14,
                        ),
                        blurRadius: 28,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (title != null) ...[
                        DefaultTextStyle.merge(
                          style:
                              (theme.textTheme.titleLarge ?? const TextStyle())
                                  .copyWith(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: colors.textPrimary,
                                  ),
                          child: title!,
                        ),
                        if (content != null ||
                            (actions != null && actions!.isNotEmpty))
                          const SizedBox(height: 14),
                      ],
                      if (content != null)
                        Flexible(
                          child: DefaultTextStyle.merge(
                            style:
                                (theme.textTheme.bodyMedium ??
                                        const TextStyle())
                                    .copyWith(color: colors.textPrimary),
                            child: content!,
                          ),
                        ),
                      if (actions != null && actions!.isNotEmpty) ...[
                        const SizedBox(height: 18),
                        OverflowBar(
                          alignment: MainAxisAlignment.end,
                          spacing: 8,
                          overflowSpacing: 8,
                          children: actions!,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
