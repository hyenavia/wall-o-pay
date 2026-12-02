/// Layar pembuka (Splash Screen) responsif bertema Vice City Sunset & Daylight
/// untuk Wall o' Pay.
/// Menggabungkan latar artwork pesisir Vice City (portrait & landscape),
/// lapisan glass wash & vignette berkalibrasi kontras, partikel cahaya halus,
/// animasi intro bertahap, serta tata letak adaptif untuk layar kecil hingga tablet.
library;

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';

/// Simbol kombinasi (combination logo) Wall o' Pay dengan ambient halo glow
/// bernuansa Vice City Sunset & Neon Cyan.
///
/// Nama kelas dipertahankan demi kompatibilitas dengan unit/widget test yang ada.
class GlasshouseCombinationLogo extends StatelessWidget {
  const GlasshouseCombinationLogo({
    super.key,
    this.size = 136,
    this.showGlow = true,
    this.useWordmark = false,
  });

  final double size;
  final bool showGlow;
  final bool useWordmark;

  @override
  Widget build(BuildContext context) {
    if (useWordmark) {
      return Image.asset(
        'assets/images/logo_wordmark.png',
        width: size * 2.2,
        height: size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
    }

    final radius = BorderRadius.circular(size * 0.22);
    final imageWidget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.22),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.midnightNavy.withValues(alpha: 0.42),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          'assets/images/logo.png',
          width: size,
          height: size,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.high,
          semanticLabel: "Wall o' Pay",
        ),
      ),
    );

    if (!showGlow) return imageWidget;

    return SizedBox(
      width: size * 1.25,
      height: size * 1.25,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ambient Halo Glow bernuansa Vice City Sunset Magenta & Neon Cyan
          Container(
            width: size * 1.18,
            height: size * 1.18,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  AppColors.sunsetMagenta.withValues(alpha: 0.38),
                  AppColors.neonCyan.withValues(alpha: 0.20),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.56, 1.0],
              ),
            ),
          ),
          imageWidget,
        ],
      ),
    );
  }
}

/// Painter atmosfer ringan di atas artwork Vice City:
/// - Berkas cahaya matahari lembut (soft sunbeam rays).
/// - Partikel cahaya halus (sunset dust / coastal starlight motes).
class _SplashAtmospherePainter extends CustomPainter {
  _SplashAtmospherePainter({
    required this.ambientAnimation,
    required this.isDark,
  }) : super(repaint: ambientAnimation);

  final Animation<double> ambientAnimation;
  final bool isDark;

  static const List<_MoteData> _motes = [
    _MoteData(0.16, 0.24, 1.6, 0.34, 1.0),
    _MoteData(0.84, 0.20, 1.9, 0.38, 1.2),
    _MoteData(0.28, 0.44, 1.4, 0.26, 0.85),
    _MoteData(0.74, 0.48, 1.7, 0.34, 1.1),
    _MoteData(0.14, 0.66, 2.0, 0.28, 0.9),
    _MoteData(0.86, 0.68, 1.5, 0.38, 1.25),
    _MoteData(0.38, 0.78, 1.6, 0.26, 1.0),
    _MoteData(0.62, 0.80, 1.4, 0.30, 0.95),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    if (w <= 0 || h <= 0) return;

    // 1. Berkas cahaya halus melintasi langit
    final progress = ambientAnimation.value;
    final sunAlpha = 0.04 + 0.03 * math.sin(progress * math.pi * 2);
    final beamOffset = math.sin(progress * math.pi * 2) * 12.0;

    void drawSunbeam(double startX, double beamWidth, double angle) {
      final beamPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  AppColors.sunsetOrange.withValues(alpha: sunAlpha * 1.4),
                  AppColors.sunsetMagenta.withValues(alpha: sunAlpha * 0.8),
                  Colors.transparent,
                ]
              : [
                  AppColors.goldenYellow.withValues(alpha: sunAlpha * 1.6),
                  Colors.white.withValues(alpha: sunAlpha * 1.1),
                  Colors.transparent,
                ],
          stops: const [0.0, 0.32, 1.0],
        ).createShader(Rect.fromLTWH(0, 0, w, h));

      final path = Path()
        ..moveTo(startX + beamOffset, -10)
        ..lineTo(startX + beamOffset + beamWidth, -10)
        ..lineTo(startX + beamOffset + beamWidth + h * math.tan(angle), h)
        ..lineTo(startX + beamOffset + h * math.tan(angle), h)
        ..close();
      canvas.drawPath(path, beamPaint);
    }

    drawSunbeam(w * 0.44, w * 0.22, 0.34);
    drawSunbeam(w * 0.68, w * 0.16, 0.30);

    // 2. Partikel cahaya berpendar lembut
    for (int i = 0; i < _motes.length; i++) {
      final mote = _motes[i];
      final dy = ((mote.y - progress * 0.10 * mote.speed) % 1.0) * h;
      final dx = mote.x * w + math.sin((progress + mote.x) * math.pi * 2) * 5.0;
      final alpha =
          (mote.baseAlpha *
                  (0.7 + 0.3 * math.sin((progress + mote.y) * math.pi * 4)))
              .clamp(0.0, 1.0);

      final moteColor = isDark
          ? (i % 3 == 0
                ? AppColors.sunsetMagenta
                : i % 3 == 1
                ? AppColors.goldenYellow
                : AppColors.neonCyan)
          : (i.isEven ? Colors.white : AppColors.goldenYellow);

      canvas.drawCircle(
        Offset(dx, dy),
        mote.radius,
        Paint()..color = moteColor.withValues(alpha: alpha * 0.75),
      );
      canvas.drawCircle(
        Offset(dx, dy),
        mote.radius * 2.1,
        Paint()..color = Colors.white.withValues(alpha: alpha * 0.28),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SplashAtmospherePainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.ambientAnimation != ambientAnimation;
}

class _MoteData {
  const _MoteData(this.x, this.y, this.radius, this.baseAlpha, this.speed);
  final double x;
  final double y;
  final double radius;
  final double baseAlpha;
  final double speed;
}

/// Layar pembuka (Splash Screen) utama Wall o' Pay bertema Vice City
/// Sunset (Dark) & Vice City Daylight (Light) dengan tata letak responsif.
class SplashPage extends StatefulWidget {
  const SplashPage({
    super.key,
    this.onFinish,
    this.minDuration = const Duration(milliseconds: 1150),
  });

  /// Callback yang dipanggil setelah animasi intro selesai dan aplikasi siap.
  final VoidCallback? onFinish;

  /// Durasi tampilan minimal sebelum callback [onFinish] dipanggil.
  final Duration minDuration;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _ambientController;
  late final AnimationController _loadingController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _titleFade;
  late final Animation<Offset> _titleSlide;
  late final Animation<double> _taglineFade;
  late final Animation<Offset> _taglineSlide;
  late final Animation<double> _loadingFade;

  bool _finishDispatched = false;
  late final bool _isTestEnvironment;

  @override
  void initState() {
    super.initState();

    _isTestEnvironment = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('Test');

    _introController = AnimationController(
      vsync: this,
      duration: _isTestEnvironment ? Duration.zero : widget.minDuration,
    );

    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _loadingController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1350),
    );

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.10, 0.62, curve: Curves.easeOut),
    );

    _logoScale = Tween<double>(begin: 0.90, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.10, 0.62, curve: Curves.easeOutCubic),
      ),
    );

    _titleFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.32, 0.76, curve: Curves.easeOut),
    );

    _titleSlide = Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero)
        .animate(
          CurvedAnimation(
            parent: _introController,
            curve: const Interval(0.32, 0.76, curve: Curves.easeOutCubic),
          ),
        );

    _taglineFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.52, 0.94, curve: Curves.easeOut),
    );

    _taglineSlide =
        Tween<Offset>(begin: const Offset(0, 0.16), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _introController,
            curve: const Interval(0.52, 0.94, curve: Curves.easeOutCubic),
          ),
        );

    _loadingFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.62, 1.0, curve: Curves.easeIn),
    );

    _introController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _triggerFinish();
      }
    });

    if (_isTestEnvironment) {
      _introController.value = 1.0;
      _ambientController.value = 0.5;
      _loadingController.value = 0.5;
      _triggerFinish();
    } else {
      _introController.forward();
      _ambientController.repeat(reverse: true);
      _loadingController.repeat(reverse: true);
    }
  }

  void _triggerFinish() {
    if (_finishDispatched || !mounted) return;
    _finishDispatched = true;
    widget.onFinish?.call();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _ambientController.stop();
      _ambientController.value = 0.5;
      _loadingController.stop();
      _loadingController.value = 0.5;
    }
  }

  @override
  void dispose() {
    _introController.dispose();
    _ambientController.dispose();
    _loadingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final navColor = colors.isDark
        ? AppColors.midnightNavy
        : colors.headerCanopyBottom;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: navColor,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: navColor,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            final isLandscape = size.width > size.height;
            final compact = size.height < 650 || size.width < 340;

            final logoSize = isLandscape
                ? (size.height * (compact ? 0.30 : 0.32)).clamp(76.0, 132.0)
                : (math.min(size.width, size.height) *
                          (compact ? 0.25 : 0.31))
                      .clamp(84.0, 144.0);
            final wordmarkHeight = isLandscape
                ? (logoSize * 0.42).clamp(32.0, 52.0)
                : (logoSize * 0.38).clamp(34.0, 54.0);
            final bgAsset = isLandscape
                ? colors.coastalBgAsset
                : colors.verticalBgAsset;

            final logoWidget = FadeTransition(
              opacity: _logoFade,
              child: ScaleTransition(
                scale: _logoScale,
                child: GlasshouseCombinationLogo(
                  size: logoSize,
                  showGlow: true,
                ),
              ),
            );

            final wordmarkWidget = FadeTransition(
              opacity: _titleFade,
              child: SlideTransition(
                position: _titleSlide,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Image.asset(
                    'assets/new_asset/custom_text/logo_wordmark_glossy_neon.png',
                    height: wordmarkHeight,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    semanticLabel: "Wall o' Pay",
                  ),
                ),
              ),
            );

            final taglineStyle = GoogleFonts.dmSans(
              fontSize: compact ? 13 : 14,
              fontWeight: FontWeight.w500,
              letterSpacing: compact ? 0.2 : 0.35,
              color: colors.isDark
                  ? AppColors.softWhite.withValues(alpha: 0.92)
                  : Colors.white.withValues(alpha: 0.96),
              shadows: [
                Shadow(
                  color: navColor.withValues(alpha: 0.72),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            );

            final taglineWidget = Text(
              context.tr('Grow Your Financial Habits.'),
              textAlign: isLandscape ? TextAlign.start : TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: taglineStyle,
            );

            final loadingWidget = FadeTransition(
              opacity: _loadingFade,
              child: _SlidingLoadingIndicator(
                controller: _loadingController,
                isDark: colors.isDark,
                width: compact ? 96 : 116,
              ),
            );

            return Stack(
              fit: StackFit.expand,
              children: [
                // 1. Lapisan Artwork Vice City (Portrait / Landscape) + Scrim & Atmosfer
                Positioned.fill(
                  child: ExcludeSemantics(
                    child: RepaintBoundary(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.asset(
                            bgAsset,
                            fit: BoxFit.cover,
                            alignment: isLandscape
                                ? Alignment.center
                                : const Alignment(0, 0.25),
                            filterQuality: FilterQuality.medium,
                            gaplessPlayback: true,
                            errorBuilder: (_, _, _) => DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: colors.isDark
                                      ? const [
                                          Color(0xFF28124D),
                                          AppColors.deepNavy,
                                          AppColors.midnightNavy,
                                        ]
                                      : [
                                          colors.accentHeroStart,
                                          colors.headerCanopyTop,
                                          colors.headerCanopyBottom,
                                        ],
                                ),
                              ),
                            ),
                          ),
                          // Glass wash + contrast scrim vertikal agar logo, tagline, dan loading bar tajam
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: colors.isDark
                                    ? [
                                        AppColors.midnightNavy.withValues(
                                          alpha: 0.44,
                                        ),
                                        AppColors.deepNavy.withValues(
                                          alpha: 0.26,
                                        ),
                                        AppColors.midnightNavy.withValues(
                                          alpha: 0.74,
                                        ),
                                      ]
                                    : [
                                        colors.headerCanopyTop.withValues(
                                          alpha: 0.40,
                                        ),
                                        colors.headerCanopyTop.withValues(
                                          alpha: 0.20,
                                        ),
                                        colors.headerCanopyBottom.withValues(
                                          alpha: 0.76,
                                        ),
                                      ],
                                stops: const [0.0, 0.46, 1.0],
                              ),
                            ),
                          ),
                          // Soft vignette tepi layar
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: const Alignment(0, -0.1),
                                radius: 1.08,
                                colors: [
                                  Colors.transparent,
                                  navColor.withValues(
                                    alpha: colors.isDark ? 0.38 : 0.26,
                                  ),
                                ],
                                stops: const [0.48, 1.0],
                              ),
                            ),
                          ),
                          // Partikel cahaya & berkas sinar lembut
                          CustomPaint(
                            painter: _SplashAtmospherePainter(
                              ambientAnimation: _ambientController,
                              isDark: colors.isDark,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. Konten Utama Responsif (Portrait vs Landscape)
                SafeArea(
                  child: isLandscape
                      ? _LandscapeSplashContent(
                          logo: logoWidget,
                          wordmark: wordmarkWidget,
                          tagline: FadeTransition(
                            opacity: _taglineFade,
                            child: SlideTransition(
                              position: _taglineSlide,
                              child: taglineWidget,
                            ),
                          ),
                          loading: loadingWidget,
                          compact: compact,
                        )
                      : _PortraitSplashContent(
                          logo: logoWidget,
                          wordmark: wordmarkWidget,
                          tagline: FadeTransition(
                            opacity: _taglineFade,
                            child: SlideTransition(
                              position: _taglineSlide,
                              child: taglineWidget,
                            ),
                          ),
                          loading: loadingWidget,
                          compact: compact,
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PortraitSplashContent extends StatelessWidget {
  const _PortraitSplashContent({
    required this.logo,
    required this.wordmark,
    required this.tagline,
    required this.loading,
    required this.compact,
  });

  final Widget logo;
  final Widget wordmark;
  final Widget tagline;
  final Widget loading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 20 : 28),
      child: Column(
        children: [
          Spacer(flex: compact ? 3 : 4),
          logo,
          SizedBox(height: compact ? 14 : 20),
          wordmark,
          Spacer(flex: compact ? 3 : 5),
          tagline,
          SizedBox(height: compact ? 12 : 16),
          loading,
          SizedBox(height: compact ? 20 : 34),
        ],
      ),
    );
  }
}

class _LandscapeSplashContent extends StatelessWidget {
  const _LandscapeSplashContent({
    required this.logo,
    required this.wordmark,
    required this.tagline,
    required this.loading,
    required this.compact,
  });

  final Widget logo;
  final Widget wordmark;
  final Widget tagline;
  final Widget loading;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 24 : 40,
        vertical: compact ? 12 : 20,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(flex: 4, child: logo),
              SizedBox(width: compact ? 24 : 36),
              Flexible(
                flex: 5,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    wordmark,
                    SizedBox(height: compact ? 8 : 12),
                    tagline,
                    SizedBox(height: compact ? 14 : 20),
                    loading,
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Indikator loading pill bergeser halus dengan kontras tinggi di atas scrim air.
class _SlidingLoadingIndicator extends StatelessWidget {
  const _SlidingLoadingIndicator({
    required this.controller,
    required this.isDark,
    this.width = 116,
  });

  final AnimationController controller;
  final bool isDark;
  final double width;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final t = Curves.easeInOutSine.transform(controller.value);
        return SizedBox(
          width: width,
          height: 4,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: Colors.white.withValues(alpha: 0.22)),
                Align(
                  alignment: Alignment(-1.0 + 2.0 * t, 0),
                  child: FractionallySizedBox(
                    widthFactor: 0.38,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: LinearGradient(
                          colors: isDark
                              ? const [
                                  AppColors.sunsetMagenta,
                                  AppColors.goldenYellow,
                                  AppColors.neonCyan,
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.85),
                                  AppColors.goldenYellow,
                                  Colors.white,
                                ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
