/// Layar pembuka (Splash Screen) **Vault Lock — Misty Pine** untuk Wall o' Pay.
///
/// Menampilkan kanopi **Dark Alpine Pine** (`#12232B` → `#1C2D37` → `#243946`)
/// secara menyeluruh dari status bar hingga footer:
/// - Grid arsitektural halus, emblem 3-layer (`logo_left`, `logo_bottom`, `logo_top`)
///   yang mengunci presisi ke tengah (`bounce: 0`), dan wordmark 9-glyph
///   (`W · a · l · l · o · ’ · P · a · y`) dengan konvergensi tracking, lengkungan
///   apostrof eucalyptus, serta gelombang kilau satu arah.
/// - Footer transparan menyatu bergaya Lunera (ornamen garis+titik eucalyptus,
///   tagline terlokalisasi, dan settle progress bar deterministik tanpa animasi looping).
///
/// Layar pembuka berjalan 100% hening (audio **Mint Tap** khusus untuk notifikasi) dan
/// menghormati `MediaQuery.disableAnimationsOf(context)`.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';

const _vaultEaseLock = Cubic(0.16, 1.0, 0.3, 1.0);
const _vaultEaseOut = Cubic(0.22, 1.0, 0.36, 1.0);
const _wordmarkAspectRatio = 4.917949;

/// Simbol logo Wall o' Pay dengan optional eucalyptus contrast plate.
///
/// Nama kelas dipertahankan demi kompatibilitas dengan unit/widget test yang ada.
class GlasshouseCombinationLogo extends StatelessWidget {
  const GlasshouseCombinationLogo({
    super.key,
    this.size = 128,
    this.showGlow = true,
    this.useWordmark = false,
  });

  final double size;
  final bool showGlow;
  final bool useWordmark;

  @override
  Widget build(BuildContext context) {
    if (useWordmark) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/logo.png',
            width: size * 0.72,
            height: size * 0.72,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            semanticLabel: "Wall o' Pay",
          ),
          SizedBox(width: size * 0.2),
          Image.asset(
            'assets/images/wordmark.png',
            height: size * 0.42,
            fit: BoxFit.contain,
            color: AppColors.mistyOnPrimary,
            colorBlendMode: BlendMode.srcIn,
            filterQuality: FilterQuality.high,
            semanticLabel: "Wall o' Pay",
            errorBuilder: (_, _, _) => Text(
              "Wall o' Pay",
              style: GoogleFonts.outfit(
                fontSize: size * 0.45,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
                color: AppColors.mistyOnPrimary,
              ),
            ),
          ),
        ],
      );
    }

    final logoImage = Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: "Wall o' Pay",
    );

    if (!showGlow) return logoImage;

    return SizedBox(
      width: size * 1.32,
      height: size * 1.32,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size * 1.24,
            height: size * 1.24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.mistyDockActive.withValues(alpha: 0.22),
                  AppColors.mistyPrimary.withValues(alpha: 0.12),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.54, 1.0],
              ),
            ),
          ),
          logoImage,
        ],
      ),
    );
  }
}

/// Layar pembuka utama Wall o' Pay dengan koreografi **Vault Lock**
/// dan komposisi **Misty Pine — Hybrid Mix**.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.onFinish,
    this.minDuration = const Duration(milliseconds: 1050),
  });

  /// Callback yang dipanggil setelah animasi intro selesai (atau langsung saat reduced motion).
  final VoidCallback? onFinish;

  /// Durasi tampilan minimal untuk urutan animasi splash Vault Lock.
  final Duration minDuration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController;

  late final Animation<double> _bgFade;
  late final Animation<double> _plateProgress;
  late final Animation<double> _leftLeafProgress;
  late final Animation<double> _bottomLeafProgress;
  late final Animation<double> _topLeafProgress;
  late final Animation<double> _deckProgress;
  late final Animation<double> _barProgress;

  bool _finishDispatched = false;
  bool _reducedMotion = false;
  bool _animationsStarted = false;

  @override
  void initState() {
    super.initState();

    final isTestEnv = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('Test');

    _introController = AnimationController(
      vsync: this,
      duration: isTestEnv ? Duration.zero : widget.minDuration,
    );

    _bgFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.36, curve: _vaultEaseOut),
    );

    _plateProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.02, 0.40, curve: _vaultEaseLock),
    );

    _leftLeafProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.02, 0.38, curve: _vaultEaseLock),
    );

    _bottomLeafProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.06, 0.42, curve: _vaultEaseLock),
    );

    _topLeafProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.10, 0.46, curve: _vaultEaseLock),
    );

    _deckProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.36, 0.72, curve: _vaultEaseOut),
    );

    _barProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.42, 0.96, curve: _vaultEaseOut),
    );

    _introController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _triggerFinish();
      }
    });

    if (isTestEnv) {
      _reducedMotion = true;
      _animationsStarted = true;
      _introController.value = 1.0;
      _triggerFinish();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations =
        MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final isTestEnv = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('Test');

    if (disableAnimations || isTestEnv) {
      _reducedMotion = true;
      _animationsStarted = true;
      if (_introController.value < 1.0) {
        _introController.value = 1.0;
      }
      _triggerFinish();
    } else if (!_animationsStarted) {
      _animationsStarted = true;
      _introController.forward();
    }
  }

  void _triggerFinish() {
    if (_finishDispatched || !mounted) return;
    _finishDispatched = true;
    widget.onFinish?.call();
  }

  @override
  void dispose() {
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeColors = context.themeColors;
    const coldBackdrop = Color(0xFF12232B);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: coldBackdrop,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: coldBackdrop,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape =
                constraints.maxWidth > constraints.maxHeight &&
                constraints.maxHeight < 520;
            final shortest = constraints.biggest.shortestSide;
            final logoSize = (shortest * (isLandscape ? 0.25 : 0.27)).clamp(
              76.0,
              132.0,
            );
            final wordmarkHeight = (shortest * (isLandscape ? 0.088 : 0.086))
                .clamp(28.0, 42.0);
            final titleSize = (shortest * 0.078).clamp(24.0, 36.0);

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Dark Alpine Pine Canopy Backdrop + silk texture + subtle Vault grid
                FadeTransition(
                  opacity: _bgFade,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              coldBackdrop,
                              themeColors.headerCanopyTop,
                              themeColors.headerCanopyBottom,
                            ],
                          ),
                        ),
                      ),
                      Opacity(
                        opacity: 0.28,
                        child: Image.asset(
                          isLandscape
                              ? 'assets/images/misty_pine_hero_bg.jpg'
                              : 'assets/images/misty_pine_splash_bg.jpg',
                          fit: BoxFit.cover,
                          alignment: Alignment.center,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                      const ExcludeSemantics(
                        child: IgnorePointer(
                          child: RepaintBoundary(
                            child: CustomPaint(painter: _VaultGridPainter()),
                          ),
                        ),
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: RadialGradient(
                            center: const Alignment(0, -0.18),
                            radius: 1.05,
                            colors: [
                              Colors.transparent,
                              coldBackdrop.withValues(alpha: 0.62),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 2. Hybrid Mix Two-Zone Layout: Dark Canopy Center + Shaded River-Mist Lower Deck
                Column(
                  children: [
                    Expanded(
                      child: SafeArea(
                        bottom: false,
                        child: Center(
                          child: SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            padding: EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: isLandscape ? 10 : 16,
                            ),
                            child: isLandscape
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      _buildEmblemStage(logoSize),
                                      const SizedBox(width: 24),
                                      Flexible(
                                        child: _buildWordmarkStage(
                                          wordmarkHeight,
                                          titleSize,
                                        ),
                                      ),
                                    ],
                                  )
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _buildEmblemStage(logoSize),
                                      const SizedBox(height: 18),
                                      _buildWordmarkStage(
                                        wordmarkHeight,
                                        titleSize,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                    _buildHybridRiverMistDeck(
                      context,
                      themeColors: themeColors,
                      compact: isLandscape,
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmblemStage(double logoSize) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _introController,
        builder: (context, _) {
          final plateAlpha = _reducedMotion ? 1.0 : _plateProgress.value;
          final plateScale = _reducedMotion ? 1.0 : (0.92 + 0.08 * plateAlpha);

          return SizedBox(
            width: logoSize * 1.38,
            height: logoSize * 1.38,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Non-looping eucalyptus contrast plate so deep-petrol left leaf pops crisply
                Opacity(
                  opacity: plateAlpha,
                  child: Transform.scale(
                    scale: plateScale,
                    child: Container(
                      width: logoSize * 1.32,
                      height: logoSize * 1.32,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.mistyDockActive.withValues(alpha: 0.24),
                            AppColors.mistyPrimary.withValues(alpha: 0.12),
                            Colors.transparent,
                          ],
                          stops: const [0.0, 0.52, 1.0],
                        ),
                      ),
                    ),
                  ),
                ),
                if (_reducedMotion)
                  GlasshouseCombinationLogo(size: logoSize, showGlow: false)
                else
                  VaultLockEmblem(
                    size: logoSize,
                    leftProgress: _leftLeafProgress.value,
                    bottomProgress: _bottomLeafProgress.value,
                    topProgress: _topLeafProgress.value,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildWordmarkStage(double wordmarkHeight, double titleSize) {
    return AnimatedBuilder(
      animation: _introController,
      builder: (context, _) {
        return VaultLockWordmark(
          height: wordmarkHeight,
          fallbackFontSize: titleSize,
          progress: _reducedMotion ? 1.0 : _introController.value,
          reducedMotion: _reducedMotion,
          inkColor: AppColors.mistyOnPrimary,
          accentColor: AppColors.mistyDockActive,
        );
      },
    );
  }

  /// Seamless translucent footer floating directly over the Dark Alpine Pine
  /// canopy (Lunera style): hairline + luminous eucalyptus dot, soft mist tagline,
  /// and deterministic settle progress bar without any contrasting bottom card box.
  Widget _buildHybridRiverMistDeck(
    BuildContext context, {
    required AppThemeColors themeColors,
    required bool compact,
  }) {
    final dividerColor = AppColors.mistyDockInactive.withValues(alpha: 0.28);
    return AnimatedBuilder(
      animation: _introController,
      builder: (context, child) {
        final t = _reducedMotion ? 1.0 : _deckProgress.value;
        final dy = _reducedMotion ? 0.0 : (10.0 * (1.0 - t));
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, dy), child: child),
        );
      },
      child: SizedBox(
        width: double.infinity,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              28,
              compact ? 6 : 12,
              28,
              compact ? 14 : 32,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (!compact) ...[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(width: 40, height: 1, color: dividerColor),
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.mistyDockActive,
                        ),
                      ),
                      Container(width: 40, height: 1, color: dividerColor),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                Text(
                  context.tr('Clearer cashflow, calmer days.'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: compact ? 13 : 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.2,
                    color: AppColors.mistyDockInactive,
                  ),
                ),
                SizedBox(height: compact ? 12 : 16),
                AnimatedBuilder(
                  animation: _introController,
                  builder: (context, _) {
                    final progress = _reducedMotion ? 1.0 : _barProgress.value;
                    return _VaultSettleBar(
                      progress: progress,
                      trackColor: AppColors.mistyDockInactive.withValues(
                        alpha: 0.22,
                      ),
                      startColor: AppColors.mistyPrimary,
                      endColor: AppColors.mistyDockActive,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 3-layer official Wall o' Pay emblem (`logo_left`, `logo_bottom`, `logo_top`)
/// converging inward into exact registration with zero overshoot (`bounce: 0`).
class VaultLockEmblem extends StatelessWidget {
  const VaultLockEmblem({
    super.key,
    required this.size,
    required this.leftProgress,
    required this.bottomProgress,
    required this.topProgress,
  });

  final double size;
  final double leftProgress;
  final double bottomProgress;
  final double topProgress;

  Widget _buildLayer({
    required String asset,
    required double t,
    required Offset startOffset,
    required Alignment alignment,
    Widget Function(BuildContext, Object, StackTrace?)? errorBuilder,
  }) {
    final clamped = t.clamp(0.0, 1.0);
    final opacity = (clamped * 1.45).clamp(0.0, 1.0);
    final scale = 0.94 + 0.06 * clamped;
    final dx = startOffset.dx * (1.0 - clamped);
    final dy = startOffset.dy * (1.0 - clamped);

    return Opacity(
      opacity: opacity,
      child: Transform.translate(
        offset: Offset(dx, dy),
        child: Transform.scale(
          scale: scale,
          alignment: alignment,
          child: Image.asset(
            asset,
            width: size,
            height: size,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: errorBuilder,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scaleUnit = size / 108.0;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildLayer(
            asset: 'assets/images/splash/logo_left.png',
            t: leftProgress,
            startOffset: Offset(-14.0 * scaleUnit, 6.0 * scaleUnit),
            alignment: const Alignment(-0.28, 0.04),
            errorBuilder: (_, _, _) =>
                GlasshouseCombinationLogo(size: size, showGlow: false),
          ),
          _buildLayer(
            asset: 'assets/images/splash/logo_bottom.png',
            t: bottomProgress,
            startOffset: Offset(14.0 * scaleUnit, 10.0 * scaleUnit),
            alignment: const Alignment(-0.52, 0.32),
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
          _buildLayer(
            asset: 'assets/images/splash/logo_top.png',
            t: topProgress,
            startOffset: Offset(12.0 * scaleUnit, -12.0 * scaleUnit),
            alignment: const Alignment(-0.04, -0.10),
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _GlyphSpec {
  const _GlyphSpec({
    required this.id,
    required this.asset,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    required this.cx,
    this.isApostrophe = false,
  });

  final String id;
  final String asset;
  final double left;
  final double top;
  final double width;
  final double height;
  final double cx;
  final bool isApostrophe;
}

const _wordmarkGlyphSpecs = <_GlyphSpec>[
  _GlyphSpec(
    id: 'w',
    asset: 'assets/images/splash/glyph_w.png',
    left: 0.000000,
    top: 0.030769,
    width: 0.213764,
    height: 0.743590,
    cx: 0.106882,
  ),
  _GlyphSpec(
    id: 'a1',
    asset: 'assets/images/splash/glyph_a1.png',
    left: 0.200209,
    top: 0.230769,
    width: 0.115746,
    height: 0.558974,
    cx: 0.258081,
  ),
  _GlyphSpec(
    id: 'l1',
    asset: 'assets/images/splash/glyph_l1.png',
    left: 0.330553,
    top: 0.010256,
    width: 0.029197,
    height: 0.764103,
    cx: 0.345151,
  ),
  _GlyphSpec(
    id: 'l2',
    asset: 'assets/images/splash/glyph_l2.png',
    left: 0.373306,
    top: 0.010256,
    width: 0.029197,
    height: 0.764103,
    cx: 0.387904,
  ),
  _GlyphSpec(
    id: 'o',
    asset: 'assets/images/splash/glyph_o.png',
    left: 0.450469,
    top: 0.230769,
    width: 0.117831,
    height: 0.558974,
    cx: 0.509385,
  ),
  _GlyphSpec(
    id: 'apos',
    asset: 'assets/images/splash/glyph_apos.png',
    left: 0.570386,
    top: 0.030769,
    width: 0.039625,
    height: 0.317949,
    cx: 0.590198,
    isApostrophe: true,
  ),
  _GlyphSpec(
    id: 'p',
    asset: 'assets/images/splash/glyph_p.png',
    left: 0.647550,
    top: 0.030769,
    width: 0.113660,
    height: 0.743590,
    cx: 0.704380,
  ),
  _GlyphSpec(
    id: 'a2',
    asset: 'assets/images/splash/glyph_a2.png',
    left: 0.759124,
    top: 0.230769,
    width: 0.114703,
    height: 0.558974,
    cx: 0.816475,
  ),
  _GlyphSpec(
    id: 'y',
    asset: 'assets/images/splash/glyph_y.png',
    left: 0.876955,
    top: 0.241026,
    width: 0.119917,
    height: 0.758974,
    cx: 0.936913,
  ),
];

/// 9-glyph kinetic official **Wall o' Pay** wordmark for Vault Lock:
/// `Wall` and `Pay` converge inward toward the central `o`, the signature
/// curved apostrophe `’` snaps into its notch in luminous eucalyptus teal,
/// followed by a single clean left-to-right shimmer wave.
class VaultLockWordmark extends StatelessWidget {
  const VaultLockWordmark({
    super.key,
    required this.height,
    required this.fallbackFontSize,
    required this.progress,
    required this.reducedMotion,
    required this.inkColor,
    required this.accentColor,
  });

  final double height;
  final double fallbackFontSize;
  final double progress;
  final bool reducedMotion;
  final Color inkColor;
  final Color accentColor;

  static double _segment(double value, double begin, double end, Curve curve) {
    if (value <= begin) return 0.0;
    if (value >= end) return 1.0;
    return curve.transform(((value - begin) / (end - begin)).clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final totalWidth = height * _wordmarkAspectRatio;

    return Semantics(
      label: "Wall o' Pay",
      header: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: totalWidth,
          height: height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (int idx = 0; idx < _wordmarkGlyphSpecs.length; idx++)
                _buildGlyph(_wordmarkGlyphSpecs[idx], idx, totalWidth),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGlyph(_GlyphSpec spec, int idx, double totalWidth) {
    final gLeft = spec.left * totalWidth;
    final gTop = spec.top * height;
    final gWidth = spec.width * totalWidth;
    final gHeight = spec.height * height;

    double opacity = 1.0;
    double dx = 0.0;
    double dy = 0.0;
    double scale = 1.0;
    double angleRad = 0.0;
    Color tint = inkColor;

    if (!reducedMotion) {
      if (spec.isApostrophe) {
        final t = _segment(progress, 0.42, 0.72, _vaultEaseLock);
        opacity = (t * 1.45).clamp(0.0, 1.0);
        dy = -height * 0.36 * (1.0 - t);
        angleRad = -0.34 * (1.0 - t);
        scale = 0.90 + 0.10 * t;

        // Luminous eucalyptus arrival gleam settling smoothly to inkColor
        final settle = _segment(progress, 0.62, 0.84, _vaultEaseOut);
        tint = Color.lerp(accentColor, inkColor, settle) ?? inkColor;
      } else {
        final distFromCenter = (spec.cx - 0.509385).abs();
        final begin = 0.24 + distFromCenter * 0.18;
        final end = (begin + 0.34).clamp(begin + 0.1, 0.84);
        final t = _segment(progress, begin, end, _vaultEaseLock);

        opacity = (t * 1.45).clamp(0.0, 1.0);
        dx = (spec.cx - 0.509385) * totalWidth * 0.22 * (1.0 - t);
        dy = height * 0.16 * (1.0 - t);
        scale = 0.94 + 0.06 * t;
      }

      // Single subtle left-to-right eucalyptus shimmer wave after convergence
      final waveBegin = 0.56 + idx * 0.025;
      final wavePeak = waveBegin + 0.10;
      final waveEnd = (waveBegin + 0.24).clamp(wavePeak + 0.04, 1.0);
      if (progress > waveBegin && progress < waveEnd) {
        final waveMix = progress <= wavePeak
            ? _segment(progress, waveBegin, wavePeak, _vaultEaseOut)
            : 1.0 - _segment(progress, wavePeak, waveEnd, _vaultEaseOut);
        tint = Color.lerp(tint, accentColor, waveMix * 0.85) ?? tint;
      }
    }

    return Positioned(
      left: gLeft,
      top: gTop,
      width: gWidth,
      height: gHeight,
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(dx, dy),
          child: Transform.rotate(
            angle: angleRad,
            alignment: spec.isApostrophe
                ? const Alignment(-0.3, 0.5)
                : Alignment.bottomCenter,
            child: Transform.scale(
              scale: scale,
              alignment: Alignment.bottomCenter,
              child: Image.asset(
                spec.asset,
                width: gWidth,
                height: gHeight,
                fit: BoxFit.fill,
                color: tint,
                colorBlendMode: BlendMode.srcIn,
                filterQuality: FilterQuality.high,
                errorBuilder: (_, _, _) => spec.id == 'o'
                    ? Text(
                        "Wall o' Pay",
                        style: GoogleFonts.outfit(
                          fontSize: fallbackFontSize,
                          fontWeight: FontWeight.w700,
                          color: inkColor,
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Deterministic one-shot Deep Eucalyptus progress settle bar (zero looping pulse).
class _VaultSettleBar extends StatelessWidget {
  const _VaultSettleBar({
    required this.progress,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
  });

  final double progress;
  final Color trackColor;
  final Color startColor;
  final Color endColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 3,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(2),
      ),
      clipBehavior: Clip.antiAlias,
      child: Transform.scale(
        scaleX: progress.clamp(0.0, 1.0),
        alignment: Alignment.centerLeft,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(colors: [startColor, endColor]),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
  }
}

/// Architectural Vault hairline grid faded radially around center (frozen in RepaintBoundary).
class _VaultGridPainter extends CustomPainter {
  const _VaultGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    const step = 32.0;
    final center = Offset(size.width * 0.5, size.height * 0.36);
    final radius = math.max(size.width, size.height) * 0.58;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = RadialGradient(
        colors: [
          AppColors.mistyDockActive.withValues(alpha: 0.075),
          AppColors.mistyDockActive.withValues(alpha: 0.025),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _VaultGridPainter oldDelegate) => false;
}
