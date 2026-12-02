/// Konfigurasi root aplikasi (`MaterialApp`), gerbang autentikasi (`AuthGate`),
/// serta kerangka navigasi utama 4 tab (`HomeShell`).
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_glyphs/phosphor_glyphs.dart';

import 'core/brand.dart';
import 'core/icons.dart';
import 'core/l10n.dart';
import 'core/theme.dart';
import 'core/widgets.dart';

import 'package:firebase_auth/firebase_auth.dart';

import 'data/cloud.dart';
import 'data/cloud_sync.dart';
import 'data/feature_prefs.dart';
import 'data/module_prefs.dart';
import 'data/notifications.dart';
import 'data/prefs.dart';
import 'data/providers.dart';
import 'data/update_checker.dart';
import 'data/recurring_service.dart' hide recurringRulesProvider;
import 'data/share_service.dart';
import 'features/auth/auth_page.dart';
import 'features/budget/budget_page.dart';
import 'features/insights/insights_page.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/onboarding_gate.dart';
import 'features/security/lock_screen.dart';
import 'features/transactions/transaction_form.dart';
import 'features/transactions/transactions_page.dart';

/// Widget root `MaterialApp` yang mengatur tema Botanical Forest, bahasa aktif,
/// dan delegasi lokalisasi aplikasi.
class WallOPayApp extends ConsumerWidget {
  const WallOPayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(appPrefsProvider);

    return MaterialApp(
      title: "Wall o' Pay",
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      debugShowCheckedModeBanner: false,
      themeMode: prefs.themeMode,
      theme: buildLightTheme(),
      darkTheme: buildDarkTheme(),
      locale: Locale(prefs.localeCode),
      supportedLocales: AppLocale.supported,
      localizationsDelegates: [
        AppStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      home: const _Root(),
    );
  }
}

/// Menampilkan layar splash bertema Vice City, diikuti sapuan cahaya Sunset Bloom
/// saat masuk ke gerbang autentikasi / kunci PIN / beranda.
class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> with SingleTickerProviderStateMixin {
  bool _ready = ShareService.hasPendingShortcut;
  bool _bloomTriggered = ShareService.hasPendingShortcut;
  bool _bloomDone = ShareService.hasPendingShortcut;
  late final AnimationController _bloomController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 780),
  );
  Timer? _fallbackTimer;

  @override
  void initState() {
    super.initState();
    _bloomController.addListener(_handleBloomTick);
    _bloomController.addStatusListener(_handleBloomStatus);
    if (!_ready) {
      // Fallback pengaman agar aplikasi selalu lanjut jika terjadi interupsi lifecycle
      _fallbackTimer = Timer(
        const Duration(milliseconds: 2200),
        _triggerBloomTransition,
      );
    }
  }

  void _handleBloomTick() {
    if (!_ready && _bloomController.value >= 0.34 && mounted) {
      setState(() => _ready = true);
    }
  }

  void _handleBloomStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      setState(() {
        _ready = true;
        _bloomDone = true;
      });
    }
  }

  void _triggerBloomTransition() {
    if (!mounted || _bloomTriggered) return;
    _bloomTriggered = true;
    _fallbackTimer?.cancel();
    if (MediaQuery.disableAnimationsOf(context)) {
      setState(() {
        _ready = true;
        _bloomDone = true;
      });
      return;
    }
    setState(() {});
    _bloomController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _bloomController.removeListener(_handleBloomTick);
    _bloomController.removeStatusListener(_handleBloomStatus);
    _bloomController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = _ready
        ? const AuthGate(key: ValueKey('gate'))
        : SplashPage(
            key: const ValueKey('splash'),
            onFinish: _triggerBloomTransition,
          );

    if (!_bloomTriggered || _bloomDone) {
      return content;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        content,
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _SunsetBloomPainter(
                  animation: _bloomController,
                  colors: context.themeColors,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Painter sapuan cahaya lembut (*Sunset Bloom*) adaptif tema setelah Splash Screen.
/// Menggunakan [RadialGradient] & [LinearGradient] murni tanpa [BackdropFilter]
/// agar tetap mulus 60/120fps di perangkat Android.
class _SunsetBloomPainter extends CustomPainter {
  _SunsetBloomPainter({required this.animation, required this.colors})
    : super(repaint: animation);

  final Animation<double> animation;
  final AppThemeColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final p = animation.value.clamp(0.0, 1.0);
    if (p <= 0.0 || p >= 1.0 || size.isEmpty) return;

    const peak = 0.34;
    final strength = p <= peak
        ? Curves.easeInOutCubic.transform((p / peak).clamp(0.0, 1.0))
        : 1.0 -
              Curves.easeOutCubic.transform(
                ((p - peak) / (1.0 - peak)).clamp(0.0, 1.0),
              );
    if (strength <= 0.002) return;

    final rect = Offset.zero & size;
    final maxDim = math.max(size.width, size.height);
    final isDark = colors.isDark;

    // 1. Lapisan tirai cahaya penuh agar pertukaran Splash -> Gate mulus tanpa kedip.
    final veilPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: isDark
            ? [
                AppColors.midnightNavy.withValues(alpha: strength * 0.94),
                AppColors.deepNavy.withValues(alpha: strength * 0.96),
                AppColors.sunsetMagenta.withValues(alpha: strength * 0.42),
              ]
            : [
                AppColors.softWhite.withValues(alpha: strength * 0.94),
                colors.bg.withValues(alpha: strength * 0.96),
                AppColors.sunsetOrange.withValues(alpha: strength * 0.32),
              ],
      ).createShader(rect);
    canvas.drawRect(rect, veilPaint);

    // 2. Sapuan utama Sunset / Daylight Bloom yang mekar naik dari tengah-bawah.
    final bloomCenter = Offset(
      size.width * 0.5,
      size.height * (0.64 - 0.28 * Curves.easeOutCubic.transform(p)),
    );
    final bloomRadius =
        maxDim * (0.36 + 0.98 * Curves.easeOutCubic.transform(p));
    final bloomRect = Rect.fromCircle(center: bloomCenter, radius: bloomRadius);
    final bloomPaint = Paint()
      ..shader = RadialGradient(
        stops: const [0.0, 0.36, 0.72, 1.0],
        colors: isDark
            ? [
                AppColors.goldenYellow.withValues(alpha: strength * 0.72),
                AppColors.sunsetOrange.withValues(alpha: strength * 0.58),
                AppColors.sunsetMagenta.withValues(alpha: strength * 0.42),
                AppColors.neonPurple.withValues(alpha: 0.0),
              ]
            : [
                AppColors.softWhite.withValues(alpha: strength * 0.88),
                AppColors.goldenYellow.withValues(alpha: strength * 0.52),
                AppColors.sunsetOrange.withValues(alpha: strength * 0.36),
                colors.primary.withValues(alpha: 0.0),
              ],
      ).createShader(bloomRect);
    canvas.drawCircle(bloomCenter, bloomRadius, bloomPaint);

    // 3. Aksen aura pesisir sekunder (Neon Cyan di Dark / Primary tint di Light).
    final accentCenter = Offset(
      size.width * (0.82 - 0.16 * p),
      size.height * (0.22 + 0.14 * p),
    );
    final accentRadius = maxDim * (0.42 + 0.38 * p);
    final accentRect = Rect.fromCircle(
      center: accentCenter,
      radius: accentRadius,
    );
    final accentPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          (isDark ? AppColors.neonCyan : colors.accentSecondary).withValues(
            alpha: strength * (isDark ? 0.30 : 0.22),
          ),
          (isDark ? AppColors.neonCyan : colors.accentSecondary).withValues(
            alpha: 0.0,
          ),
        ],
      ).createShader(accentRect);
    canvas.drawCircle(accentCenter, accentRadius, accentPaint);
  }

  @override
  bool shouldRepaint(covariant _SunsetBloomPainter oldDelegate) =>
      oldDelegate.animation != animation || oldDelegate.colors != colors;
}

/// Aplikasi bisa dipakai setelah login/daftar atau melalui Mode Tamu (offline).
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = ref.watch(firebaseReadyProvider);
    final skip = ref.watch(skipAuthProvider);
    if (!ready) {
      return skip
          ? const LockGate(
              key: ValueKey('guest'),
              child: OnboardingGate(child: HomeShell()),
            )
          : FirebaseMissingPage(
              onContinue: () => ref.read(skipAuthProvider.notifier).skip(),
            );
    }

    final auth = ref.watch(authStateProvider);
    return auth.when(
      loading: () => skip
          ? const LockGate(
              key: ValueKey('guest'),
              child: OnboardingGate(child: HomeShell()),
            )
          : const _AuthLoadingScreen(),
      error: (e, _) => skip
          ? const LockGate(
              key: ValueKey('guest'),
              child: OnboardingGate(child: HomeShell()),
            )
          : const AuthPage(),
      data: (user) {
        if (user != null) {
          return LockGate(
            key: ValueKey(user.uid),
            uid: user.uid,
            child: const OnboardingGate(child: HomeShell()),
          );
        }
        if (skip) {
          return const LockGate(
            key: ValueKey('guest'),
            child: OnboardingGate(child: HomeShell()),
          );
        }
        return const AuthPage();
      },
    );
  }
}

/// Kerangka utama aplikasi setelah pengguna melewati autentikasi, kunci PIN, dan onboarding.
/// Menyediakan navigasi bawah 4 tab (Home, Transactions, Budget, Insight), tombol tambah transaksi,
/// serta memantau siklus hidup aplikasi (lifecycle) untuk sinkronisasi otomatis dan pengingat.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell>
    with WidgetsBindingObserver {
  final Set<int> _visitedTabs = {0};
  bool? _railExtendedOverride;

  static const _pages = <Widget>[
    HomePage(),
    TransactionsPage(),
    BudgetPage(),
    InsightsPage(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ShareService.initialize(context, ref);
    RecurringService.checkAndGenerateDue(ref.read(databaseProvider));
    checkDebtDueReminders(ref.read(databaseProvider));
    checkInstallmentDueReminders(ref.read(databaseProvider));
    _checkRecapNotification();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final user = ref.read(currentUserProvider);
      if (user != null) {
        await ref.read(autoSyncServiceProvider).startSync(user.uid);
      }
    });
    Future.delayed(const Duration(milliseconds: 1500), () async {
      if (!mounted) return;
      await UpdateCheckerService.checkAndNotify(ref, context: context);
    });
  }

  void _checkRecapNotification() {
    final features = ref.read(featurePrefsProvider);
    final appPrefs = ref.read(appPrefsProvider);
    checkHarvestRecapNotification(
      db: ref.read(databaseProvider),
      prefs: ref.read(sharedPreferencesProvider),
      enabled: features.recapAlerts,
      periodType: appPrefs.periodType,
      firstDayOfWeek: appPrefs.firstDayOfWeek,
      firstDayOfMonth: appPrefs.firstDayOfMonth,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      UpdateCheckerService.checkAndNotify(ref, context: context);
      RecurringService.checkAndGenerateDue(ref.read(databaseProvider));
      checkDebtDueReminders(ref.read(databaseProvider));
      checkInstallmentDueReminders(ref.read(databaseProvider));
      _checkRecapNotification();
      ShareService.checkSharedData(context);
      final user = ref.read(currentUserProvider);
      if (user != null) {
        ref.read(autoSyncServiceProvider).triggerTwoWaySync();
      }
    }
  }

  @override
  void dispose() {
    ShareService.detachContext(context);
    UpdateCheckerService.cancelPendingPrompt();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<User?>(currentUserProvider, (previous, next) {
      if (next != null) {
        unawaited(ref.read(autoSyncServiceProvider).startSync(next.uid));
      } else {
        ref.read(autoSyncServiceProvider).stopSync();
      }
    });

    ref.listen<bool>(modulePrefsProvider.select((m) => m.budget), (_, enabled) {
      if (!enabled && ref.read(tabIndexProvider) == 2) {
        ref.read(tabIndexProvider.notifier).set(0);
      }
    });

    final colors = context.themeColors;
    final budgetEnabled = ref.watch(
      modulePrefsProvider.select((m) => m.budget),
    );
    final rawIndex = ref.watch(tabIndexProvider);
    final index = (!budgetEnabled && rawIndex == 2) ? 0 : rawIndex;
    _visitedTabs.add(index);
    final notifier = ref.read(tabIndexProvider.notifier);

    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget item(int i, PhosphorDuotoneIconData icon, String label) {
      final selected = index == i;
      final activeColor = colors.isDark
          ? AppColors.goldenYellow
          : colors.primary;
      final inactiveColor = colors.isDark
          ? AppColors.mutedBlueGray.withValues(alpha: 0.78)
          : colors.textMuted;

      final iconColor = selected ? activeColor : inactiveColor;
      final iconWidget = AnimatedContainer(
        duration: disableAnimations
            ? Duration.zero
            : const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
        decoration: BoxDecoration(
          color: selected
              ? activeColor.withValues(alpha: colors.isDark ? 0.22 : 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? activeColor.withValues(alpha: colors.isDark ? 0.42 : 0.34)
                : Colors.transparent,
            width: 1.0,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: activeColor.withValues(
                      alpha: colors.isDark ? 0.22 : 0.14,
                    ),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ]
              : const [],
        ),
        child: PhosphorDuotoneIcon(
          icon,
          color: iconColor,
          secondaryColor: iconColor.withValues(alpha: selected ? 0.34 : 0.14),
          size: 23,
        ),
      );

      return Expanded(
        child: TactilePressSurface(
          pressedScale: 0.93,
          child: Semantics(
            button: true,
            selected: selected,
            label: label,
            child: ExcludeSemantics(
              child: InkWell(
                onTap: () => notifier.set(i),
                splashColor: Colors.transparent,
                highlightColor: Colors.transparent,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    iconWidget,
                    const SizedBox(height: 2),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selected ? activeColor : inactiveColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    Future<bool> showExitDialog(BuildContext context) async {
      final result = await showDialog<bool>(
        context: context,
        barrierColor: Colors.black.withValues(
          alpha: colors.isDark ? 0.56 : 0.36,
        ),
        builder: (ctx) {
          final dlgColors = ctx.themeColors;
          const radius = 26.0;
          final borderRadius = BorderRadius.circular(radius);
          return Dialog(
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 360),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: dlgColors.isDark ? 0.45 : 0.16,
                      ),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: borderRadius,
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 22,
                      sigmaY: 22,
                      tileMode: TileMode.clamp,
                    ),
                    child: CustomPaint(
                      foregroundPainter: GlassRimBorderPainter(
                        radius: radius,
                        isDark: dlgColors.isDark,
                        featured: true,
                        strokeWidth: 1.25,
                        accentColor: dlgColors.primary,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: borderRadius,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: dlgColors.isDark
                                ? const [Color(0xC8261046), Color(0xB8120726)]
                                : const [Color(0xE8F7F4FC), Color(0xD8EBE4F7)],
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: IgnorePointer(
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      stops: const [0.0, 0.38, 1.0],
                                      colors: [
                                        Colors.white.withValues(
                                          alpha: dlgColors.isDark ? 0.14 : 0.36,
                                        ),
                                        Colors.white.withValues(alpha: 0.0),
                                        Colors.white.withValues(
                                          alpha: dlgColors.isDark ? 0.04 : 0.10,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                24,
                                26,
                                24,
                                22,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: dlgColors.primary.withValues(
                                        alpha: dlgColors.isDark ? 0.20 : 0.14,
                                      ),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: dlgColors.primary.withValues(
                                          alpha: 0.38,
                                        ),
                                      ),
                                    ),
                                    child: PhosphorDuotoneIcon(
                                      PhosphorIconsDuotone.signOut,
                                      color: dlgColors.primary,
                                      secondaryColor: dlgColors.primary
                                          .withValues(alpha: 0.28),
                                      size: 28,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    ctx.tr('Exit Application'),
                                    textAlign: TextAlign.center,
                                    style: Theme.of(ctx).textTheme.titleLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: dlgColors.textPrimary,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    ctx.tr(
                                      'Are you sure you want to exit Wall o\' Pay?',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: Theme.of(ctx).textTheme.bodyMedium
                                        ?.copyWith(color: dlgColors.textMuted),
                                  ),
                                  const SizedBox(height: 22),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TactilePressSurface(
                                          pressedScale: 0.96,
                                          child: OutlinedButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(false),
                                            style: OutlinedButton.styleFrom(
                                              foregroundColor:
                                                  dlgColors.textPrimary,
                                              side: BorderSide(
                                                color: dlgColors.glassBorder,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                            ),
                                            child: Text(
                                              ctx.tr('Stay in App'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: TactilePressSurface(
                                          pressedScale: 0.96,
                                          child: FilledButton(
                                            onPressed: () =>
                                                Navigator.of(ctx).pop(true),
                                            style: FilledButton.styleFrom(
                                              backgroundColor:
                                                  dlgColors.primary,
                                              foregroundColor:
                                                  dlgColors.onPrimary,
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    vertical: 12,
                                                  ),
                                            ),
                                            child: Text(
                                              ctx.tr('Exit'),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
      return result ?? false;
    }

    final screenWidth = MediaQuery.sizeOf(context).width;
    final isWide = screenWidth >= 600;
    final isExpanded = screenWidth >= 900;

    final tabs = <(int, PhosphorDuotoneIconData, String)>[
      (0, PhosphorIconsDuotone.house, context.tr('Home')),
      (1, PhosphorIconsDuotone.receipt, context.tr('Transactions')),
      if (budgetEnabled)
        (2, PhosphorIconsDuotone.chartPieSlice, context.tr('Budget')),
      (3, PhosphorIconsDuotone.chartLineUp, context.tr('Insight')),
    ];
    final railSelectedIndex = tabs
        .indexWhere((t) => t.$1 == index)
        .clamp(0, tabs.length - 1);

    Widget buildFab({required double size, bool showLabel = true}) => SizedBox(
      width: size,
      height: size,
      child: FloatingActionButton(
        tooltip: context.tr('Add transaction'),
        shape: const CircleBorder(),
        backgroundColor: Colors.transparent,
        elevation: 6,
        onPressed: () => showTransactionForm(context),
        child: Container(
          width: size,
          height: size,
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors.isDark
                  ? [AppColors.sunsetMagenta, colors.accentHeroStart]
                  : [colors.primary, AppColors.sunsetMagenta],
            ),
            border: Border.all(
              color: Colors.white.withValues(
                alpha: colors.isDark ? 0.38 : 0.55,
              ),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withValues(alpha: 0.40),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.15,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PhosphorDuotoneIcon(
                  PhosphorIconsDuotone.plus,
                  size: showLabel ? 22 : 26,
                  color: Colors.white,
                ),
                if (showLabel) ...[
                  const SizedBox(height: 1),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.tr('Add').toUpperCase(),
                      maxLines: 1,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                        height: 1.05,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );

    final effectiveExtended = _railExtendedOverride ?? isExpanded;

    final content = IndexedStack(
      index: index,
      children: [
        for (int i = 0; i < _pages.length; i++)
          _visitedTabs.contains(i) ? _pages[i] : const SizedBox.shrink(),
      ],
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (index != 0) {
          notifier.set(0);
          return;
        }
        final shouldExit = await showExitDialog(context);
        if (shouldExit && context.mounted) {
          SystemNavigator.pop();
        }
      },
      child: isWide
          ? Scaffold(
              body: AmbientGlassCanvas(
                child: SafeArea(
                  child: Row(
                    children: [
                      // Floating Collapsible Glassy Sidebar (V5 / V10 inspired)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            const railRadius = 28.0;
                            final railBorderRadius = BorderRadius.circular(
                              railRadius,
                            );
                            return DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: railBorderRadius,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(
                                      alpha: colors.isDark ? 0.32 : 0.10,
                                    ),
                                    blurRadius: 22,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: railBorderRadius,
                                child: BackdropFilter.grouped(
                                  filter: ImageFilter.blur(
                                    sigmaX: 12,
                                    sigmaY: 12,
                                    tileMode: TileMode.clamp,
                                  ),
                                  child: CustomPaint(
                                    foregroundPainter: GlassRimBorderPainter(
                                      radius: railRadius,
                                      isDark: colors.isDark,
                                      featured: true,
                                      strokeWidth: 1.2,
                                      accentColor: colors.primary,
                                    ),
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        borderRadius: railBorderRadius,
                                        gradient: LinearGradient(
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                          colors: colors.isDark
                                              ? const [
                                                  Color(0x68240E42),
                                                  Color(0x52120726),
                                                ]
                                              : const [
                                                  Color(0xC4F7F4FC),
                                                  Color(0xA6EBE4F7),
                                                ],
                                        ),
                                      ),
                                      child: SingleChildScrollView(
                                        child: SizedBox(
                                          height: math.max(
                                            constraints.maxHeight,
                                            380.0,
                                          ),
                                          child: NavigationRail(
                                            extended: effectiveExtended,
                                            backgroundColor: Colors.transparent,
                                            indicatorColor: colors.isDark
                                                ? AppColors.goldenYellow
                                                      .withValues(alpha: 0.22)
                                                : colors.primary.withValues(
                                                    alpha: 0.16,
                                                  ),
                                            indicatorShape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              side: BorderSide(
                                                color:
                                                    (colors.isDark
                                                            ? AppColors
                                                                  .goldenYellow
                                                            : colors.primary)
                                                        .withValues(
                                                          alpha: 0.35,
                                                        ),
                                                width: 1.0,
                                              ),
                                            ),
                                            labelType: effectiveExtended
                                                ? NavigationRailLabelType.none
                                                : NavigationRailLabelType.all,
                                            selectedLabelTextStyle: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: colors.isDark
                                                  ? AppColors.goldenYellow
                                                  : colors.primary,
                                            ),
                                            unselectedLabelTextStyle: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: colors.isDark
                                                  ? AppColors.mutedBlueGray
                                                        .withValues(alpha: 0.84)
                                                  : colors.textMuted,
                                            ),
                                            leading: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const SizedBox(height: 6),
                                                IconButton(
                                                  tooltip: context.tr(
                                                    'Toggle sidebar',
                                                  ),
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  icon: Container(
                                                    width: 30,
                                                    height: 30,
                                                    decoration: BoxDecoration(
                                                      shape: BoxShape.circle,
                                                      color:
                                                          colors.glassSurface,
                                                      border: Border.all(
                                                        color:
                                                            colors.glassBorder,
                                                      ),
                                                    ),
                                                    child: Icon(
                                                      effectiveExtended
                                                          ? Icons
                                                                .chevron_left_rounded
                                                          : Icons
                                                                .chevron_right_rounded,
                                                      size: 18,
                                                      color: colors.textPrimary,
                                                    ),
                                                  ),
                                                  onPressed: () => setState(
                                                    () =>
                                                        _railExtendedOverride =
                                                            !effectiveExtended,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                buildFab(
                                                  size: 54,
                                                  showLabel: false,
                                                ),
                                                const SizedBox(height: 12),
                                              ],
                                            ),
                                            trailing: Expanded(
                                              child: Align(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                        bottom: 10,
                                                      ),
                                                  child: IconButton(
                                                    tooltip: context.tr(
                                                      'Theme',
                                                    ),
                                                    onPressed: () {
                                                      final nextMode =
                                                          colors.isDark
                                                          ? ThemeMode.light
                                                          : ThemeMode.dark;
                                                      ref
                                                          .read(
                                                            appPrefsProvider
                                                                .notifier,
                                                          )
                                                          .setThemeMode(
                                                            nextMode,
                                                          );
                                                    },
                                                    icon: AppDuotoneIcon(
                                                      colors.isDark
                                                          ? PhosphorIconsDuotone
                                                                .sun
                                                          : PhosphorIconsDuotone
                                                                .moonStars,
                                                      size: 20,
                                                      color: colors.textMuted,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            selectedIndex: railSelectedIndex,
                                            onDestinationSelected: (railIdx) =>
                                                notifier.set(tabs[railIdx].$1),
                                            destinations: [
                                              for (final t in tabs)
                                                NavigationRailDestination(
                                                  icon: PhosphorDuotoneIcon(
                                                    t.$2,
                                                    size: 24,
                                                    color: colors.isDark
                                                        ? AppColors
                                                              .mutedBlueGray
                                                              .withValues(
                                                                alpha: 0.84,
                                                              )
                                                        : colors.textMuted,
                                                    secondaryColor:
                                                        (colors.isDark
                                                                ? AppColors
                                                                      .mutedBlueGray
                                                                : colors
                                                                      .textMuted)
                                                            .withValues(
                                                              alpha: 0.14,
                                                            ),
                                                  ),
                                                  selectedIcon: PhosphorDuotoneIcon(
                                                    t.$2,
                                                    size: 24,
                                                    color: colors.isDark
                                                        ? AppColors.goldenYellow
                                                        : colors.primary,
                                                    secondaryColor:
                                                        (colors.isDark
                                                                ? AppColors
                                                                      .goldenYellow
                                                                : colors
                                                                      .primary)
                                                            .withValues(
                                                              alpha: 0.30,
                                                            ),
                                                  ),
                                                  label: Text(t.$3),
                                                ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 920),
                            child: content,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : Scaffold(
              extendBody: true,
              body: content,
              floatingActionButton: buildFab(size: 64, showLabel: true),
              floatingActionButtonLocation:
                  const _GroundedCenterDockedFabLocation(verticalOffset: 32),
              bottomNavigationBar: BottomAppBar(
                height: 82,
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                color: Colors.transparent,
                surfaceTintColor: Colors.transparent,
                elevation: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: colors.isDark ? 0.38 : 0.14,
                        ),
                        blurRadius: 24,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(
                        sigmaX: 14,
                        sigmaY: 14,
                        tileMode: TileMode.clamp,
                      ),
                      child: CustomPaint(
                        foregroundPainter: GlassRimBorderPainter(
                          radius: 28,
                          isDark: colors.isDark,
                          featured: true,
                          strokeWidth: 1.2,
                          accentColor: colors.primary,
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(28),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: colors.isDark
                                  ? const [Color(0x9E200D3B), Color(0x88120726)]
                                  : const [
                                      Color(0xCCF7F4FC),
                                      Color(0xB8EBE4F7),
                                    ],
                            ),
                          ),
                          child: Row(
                            children: [
                              item(
                                0,
                                PhosphorIconsDuotone.house,
                                context.tr('Home'),
                              ),
                              item(
                                1,
                                PhosphorIconsDuotone.receipt,
                                context.tr('Transactions'),
                              ),
                              const SizedBox(width: 72),
                              if (budgetEnabled)
                                item(
                                  2,
                                  PhosphorIconsDuotone.chartPieSlice,
                                  context.tr('Budget'),
                                ),
                              item(
                                3,
                                PhosphorIconsDuotone.chartLineUp,
                                context.tr('Insight'),
                              ),
                            ],
                          ),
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

/// Posisi FAB tengah yang duduk lebih rendah dan menyatu di dalam kapsul kaca
/// (ala tata letak tombol tengah DANA) sehingga tidak terasa terlalu melayang ke atas.
class _GroundedCenterDockedFabLocation extends FloatingActionButtonLocation {
  const _GroundedCenterDockedFabLocation({this.verticalOffset = 32});

  final double verticalOffset;

  @override
  Offset getOffset(ScaffoldPrelayoutGeometry scaffoldGeometry) {
    final base = FloatingActionButtonLocation.centerDocked.getOffset(
      scaffoldGeometry,
    );
    return Offset(base.dx, base.dy + verticalOffset);
  }
}

class _AuthLoadingScreen extends StatelessWidget {
  const _AuthLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Scaffold(
      backgroundColor: colors.bg,
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
        ),
      ),
    );
  }
}
