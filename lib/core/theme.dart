/// Konfigurasi sistem desain visual Wall o' Pay (Misty Pine — Hybrid Mix),
/// memadukan kanopi & hero pinus berkabut gelap-lembut (#1C2D37 / #21343F) dengan
/// area baca river-mist teduh tanpa silau (#C0CFD4 / #CDDADE) serta aksen eucalyptus tenang.
/// Mencakup token warna ([AppColors]) dan konfigurasi Material 3 ([buildTheme]).
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Palet utama Wall o' Pay — Misty Pine (Hybrid Mix), tersinkron dengan `DESIGN.md`.
class AppColors {
  // Token Kanonikal Misty Pine — Hybrid Mix
  static const mistyCanopyTop = Color(0xFF1C2D37); // Header canopy top
  static const mistyCanopyBottom = Color(0xFF243946); // Header canopy bottom
  static const mistyHeroBg = Color(0xFF21343F); // Smoked pine hero surface
  static const mistyHeroStart = Color(0xFF254451); // Hero smoked glass start
  static const mistyHeroEnd = Color(0xFF19303A); // Hero smoked glass end
  static const mistyDockStart = Color(0xEB223642); // Floating pine dock start
  static const mistyDockEnd = Color(0xEB182832); // Floating pine dock end
  static const mistyDockActive = Color(0xFF96ECE6); // Luminous eucalyptus mist
  static const mistyDockInactive = Color(0xFFA8C2CE); // Soft mist inactive icon
  static const mistyCanvas = Color(0xFFC0CFD4); // Shaded river-mist canvas
  static const mistyCard = Color(0xFFCDDADE); // Soft stone card surface
  static const mistyRecessed = Color(0xFFB4C5CA); // Recessed mist container
  static const mistyBorder = Color(0xFF9BB1B8); // Structural hairline border
  static const mistyInk = Color(0xFF13242C); // Deep pine ink
  static const mistyMuted = Color(0xFF364F5B); // Muted slate-pine text (WCAG AA)
  static const mistyPrimary = Color(0xFF155B58); // Deep Eucalyptus CTA (WCAG AA)
  static const mistyOnPrimary = Color(0xFFE7F2F3); // Soft mist ink on CTA
  static const mistySecondary = Color(0xFF204C74); // Alpine slate-blue accent (WCAG AA)
  static const mistyTransfer = Color(0xFF155464); // Deep river-teal transfer accent (WCAG AA)

  // Surface & Depth Tokens (Misty Pine — Shaded Reading Zone)
  static const bg = mistyCanvas;
  static const cardSurface = mistyCard;
  static const surfaceContainer = mistyRecessed;
  static const borderOutline = mistyBorder;

  // Semantik Finansial Terkalibrasi WCAG AA (Misty Pine)
  static const income = Color(0xFF125A48);
  static const expense = Color(0xFF8B353E);
  static const warning = Color(0xFF744D12);
  static const positiveHighlight = Color(0xFF7CE4C5);

  // High-contrast semantic tokens on dark Hero Card & dark pine surfaces
  static const incomeOnDark = Color(0xFF7CE4C5);
  static const expenseOnDark = Color(0xFFF3A3A7);
  static const warningOnDark = Color(0xFFE8C57B);

  // Atmospheric Header Canopy Tokens
  static const headerCanopyTop = mistyCanopyTop;
  static const headerCanopyBottom = mistyCanopyBottom;
}

/// Mengaktifkan fitur `tabularFigures` pada seluruh gaya teks agar digit angka memiliki lebar seragam.
TextTheme _applyTabularFigures(TextTheme textTheme) {
  const tabular = [FontFeature.tabularFigures()];
  return textTheme.copyWith(
    displayLarge: textTheme.displayLarge?.copyWith(fontFeatures: tabular),
    displayMedium: textTheme.displayMedium?.copyWith(fontFeatures: tabular),
    displaySmall: textTheme.displaySmall?.copyWith(fontFeatures: tabular),
    headlineLarge: textTheme.headlineLarge?.copyWith(fontFeatures: tabular),
    headlineMedium: textTheme.headlineMedium?.copyWith(fontFeatures: tabular),
    headlineSmall: textTheme.headlineSmall?.copyWith(fontFeatures: tabular),
    titleLarge: textTheme.titleLarge?.copyWith(fontFeatures: tabular),
    titleMedium: textTheme.titleMedium?.copyWith(fontFeatures: tabular),
    titleSmall: textTheme.titleSmall?.copyWith(fontFeatures: tabular),
    bodyLarge: textTheme.bodyLarge?.copyWith(fontFeatures: tabular),
    bodyMedium: textTheme.bodyMedium?.copyWith(fontFeatures: tabular),
    bodySmall: textTheme.bodySmall?.copyWith(fontFeatures: tabular),
    labelLarge: textTheme.labelLarge?.copyWith(fontFeatures: tabular),
    labelMedium: textTheme.labelMedium?.copyWith(fontFeatures: tabular),
    labelSmall: textTheme.labelSmall?.copyWith(fontFeatures: tabular),
  );
}

/// Membangun objek [ThemeData] Material 3 untuk tema tunggal
/// **Misty Pine — Hybrid Mix**.
/// Menggunakan Google Fonts Outfit untuk heading/angka finansial dan Inter untuk body.
ThemeData buildTheme([Brightness brightness = Brightness.light]) {
  const colors = AppThemeColors.mistyPineHybrid;
  const baseScheme = ColorScheme.light();

  final scheme = baseScheme.copyWith(
    primary: colors.primary,
    onPrimary: colors.onPrimary,
    primaryContainer: colors.surfaceContainer,
    onPrimaryContainer: colors.textPrimary,
    secondary: colors.accentSecondary,
    onSecondary: colors.onPrimary,
    surface: colors.cardSurface,
    onSurface: colors.textPrimary,
    onSurfaceVariant: colors.textMuted,
    surfaceContainerHighest: colors.surfaceContainer,
    outline: colors.inputBorder,
    outlineVariant: colors.borderOutline,
    error: colors.expense,
    onError: colors.onPrimary,
  );

  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: scheme,
  );

  final outfitTheme = GoogleFonts.outfitTextTheme(base.textTheme);
  final interTheme = GoogleFonts.interTextTheme(base.textTheme);

  // Padukan Outfit untuk display/heading dan Inter untuk body/label deskripsi
  final blendedTextTheme = interTheme.copyWith(
    displayLarge: outfitTheme.displayLarge,
    displayMedium: outfitTheme.displayMedium,
    displaySmall: outfitTheme.displaySmall,
    headlineLarge: outfitTheme.headlineLarge,
    headlineMedium: outfitTheme.headlineMedium,
    headlineSmall: outfitTheme.headlineSmall,
    titleLarge: outfitTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
    titleMedium: outfitTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    titleSmall: outfitTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
  );

  final styledTextTheme = _applyTabularFigures(
    blendedTextTheme.apply(
      bodyColor: colors.textPrimary,
      displayColor: colors.textPrimary,
    ),
  );

  return base.copyWith(
    scaffoldBackgroundColor: colors.bg,
    cardColor: colors.cardSurface,
    canvasColor: colors.cardSurface,
    dividerColor: colors.borderOutline,
    dividerTheme: DividerThemeData(color: colors.borderOutline, thickness: 1),
    dialogTheme: DialogThemeData(
      backgroundColor: const Color(0xF0D2DEE2),
      surfaceTintColor: Colors.transparent,
      elevation: 16,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(color: colors.borderOutline, width: 1.1),
      ),
    ),
    textTheme: styledTextTheme,
    extensions: [colors],
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: colors.textPrimary),
      titleTextStyle: TextStyle(
        color: colors.textPrimary,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: AppColors.mistyDockStart,
      selectedItemColor: AppColors.mistyDockActive,
      unselectedItemColor: AppColors.mistyDockInactive,
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: const Color(0xF2CEDBE0),
      modalBackgroundColor: const Color(0xF2CEDBE0),
      modalBarrierColor: const Color(0x5213242C),
      surfaceTintColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 640),
      dragHandleColor: colors.textMuted.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        side: BorderSide(color: colors.borderOutline, width: 1.1),
      ),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: const Color(0xF5D2DFE3),
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.borderOutline, width: 1.0),
      ),
      textStyle: TextStyle(color: colors.textPrimary),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: const Color(0xF21E323D),
      contentTextStyle: const TextStyle(color: AppColors.mistyOnPrimary),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: AppColors.mistyDockActive.withValues(alpha: 0.28),
          width: 1.0,
        ),
      ),
      behavior: SnackBarBehavior.floating,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.fabBackground,
      foregroundColor: colors.fabForeground,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: AppColors.mistyDockActive.withValues(alpha: 0.35),
          width: 1.0,
        ),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        backgroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.primary;
          }
          return colors.surfaceContainer.withValues(
            alpha: colors.isDark ? 0.65 : 0.85,
          );
        }),
        foregroundColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return colors.onPrimary;
          }
          return colors.isDark ? colors.accentSecondary : colors.textPrimary;
        }),
        side: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return BorderSide(
              color: colors.isDark
                  ? AppColors.mistyDockActive.withValues(alpha: 0.55)
                  : colors.primary,
              width: 1.2,
            );
          }
          return BorderSide(
            color: colors.isDark ? colors.borderOutline : colors.inputBorder,
            width: 1.0,
          );
        }),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: colors.surfaceContainer.withValues(
        alpha: colors.isDark ? 0.65 : 0.85,
      ),
      selectedColor: colors.primary,
      secondarySelectedColor: colors.primary,
      labelStyle: TextStyle(
        color: colors.textPrimary,
        fontWeight: FontWeight.w600,
      ),
      secondaryLabelStyle: TextStyle(
        color: colors.onPrimary,
        fontWeight: FontWeight.w700,
      ),
      side: BorderSide(
        color: colors.isDark ? colors.borderOutline : colors.inputBorder,
        width: 1.0,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      iconTheme: IconThemeData(color: colors.accentSecondary, size: 18),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 48),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: GoogleFonts.inter(
          fontWeight: FontWeight.w700,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.primary;
        }
        return null;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return colors.primary.withValues(alpha: 0.45);
        }
        return null;
      }),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: colors.primary,
      thumbColor: colors.primary,
      overlayColor: colors.primary.withValues(alpha: 0.16),
      trackHeight: 4.0,
    ),
  );
}

/// Membangun tema tunggal Misty Pine — Hybrid Mix (alias kompatibilitas mundur).
ThemeData buildDarkTheme() => buildTheme(Brightness.light);

/// Membangun tema tunggal Misty Pine — Hybrid Mix.
ThemeData buildLightTheme() => buildTheme(Brightness.light);

/// Token warna terpadu untuk **Misty Pine — Hybrid Mix**.
@immutable
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  const AppThemeColors({
    required this.isDark,
    required this.bg,
    required this.cardSurface,
    required this.surfaceContainer,
    required this.featuredSurface,
    required this.featuredBorder,
    required this.glassSurface,
    required this.glassBorder,
    required this.glassHighlight,
    required this.accentHeroStart,
    required this.accentHeroEnd,
    required this.borderOutline,
    required this.inputBorder,
    required this.primary,
    required this.onPrimary,
    required this.accentSecondary,
    required this.highlightGold,
    required this.heroBackground,
    required this.fabBackground,
    required this.fabForeground,
    required this.income,
    required this.expense,
    required this.warning,
    required this.transfer,
    required this.onHeroIncome,
    required this.onHeroExpense,
    required this.textPrimary,
    required this.textMuted,
    required this.headerCanopyTop,
    required this.headerCanopyBottom,
    required this.verticalBgAsset,
    required this.heroBgAsset,
    required this.coastalBgAsset,
  });

  final bool isDark;
  final Color bg;
  final Color cardSurface;
  final Color surfaceContainer;
  final Color featuredSurface;
  final Color featuredBorder;
  final Color glassSurface;
  final Color glassBorder;
  final Color glassHighlight;
  final Color accentHeroStart;
  final Color accentHeroEnd;
  final Color borderOutline;
  final Color inputBorder;
  final Color primary;
  final Color onPrimary;
  final Color accentSecondary;
  final Color highlightGold;
  final Color heroBackground;
  final Color fabBackground;
  final Color fabForeground;
  final Color income;
  final Color expense;
  final Color warning;
  final Color transfer;
  final Color onHeroIncome;
  final Color onHeroExpense;
  final Color textPrimary;
  final Color textMuted;
  final Color headerCanopyTop;
  final Color headerCanopyBottom;
  final String verticalBgAsset;
  final String heroBgAsset;
  final String coastalBgAsset;

  /// Tema tunggal kanonikal: **Misty Pine — Hybrid Mix** (`DESIGN.md`).
  /// Kanopi header, HeroCard, dan dock memakai tone medium-dark pine (#1C2D37 / #21343F),
  /// sementara area baca & kartu memakai river-mist teduh (#C0CFD4 / #CDDADE) tanpa silau.
  static const mistyPineHybrid = AppThemeColors(
    isDark: false,
    bg: AppColors.mistyCanvas,
    cardSurface: AppColors.mistyCard,
    surfaceContainer: AppColors.mistyRecessed,
    featuredSurface: Color(0xFFC5D7DC),
    featuredBorder: Color(0xFF7FA6AE),
    glassSurface: Color(0xD6D2DFE3),
    glassBorder: Color(0xFF9BB1B8),
    glassHighlight: Color(0xC2EBF4F6),
    accentHeroStart: AppColors.mistyHeroStart,
    accentHeroEnd: AppColors.mistyHeroEnd,
    borderOutline: AppColors.mistyBorder,
    inputBorder: Color(0xFF5A7682),
    primary: AppColors.mistyPrimary,
    onPrimary: AppColors.mistyOnPrimary,
    accentSecondary: AppColors.mistySecondary,
    highlightGold: AppColors.warning,
    heroBackground: AppColors.mistyHeroBg,
    fabBackground: AppColors.mistyPrimary,
    fabForeground: AppColors.mistyOnPrimary,
    income: AppColors.income,
    expense: AppColors.expense,
    warning: AppColors.warning,
    transfer: AppColors.mistyTransfer,
    onHeroIncome: AppColors.incomeOnDark,
    onHeroExpense: AppColors.expenseOnDark,
    textPrimary: AppColors.mistyInk,
    textMuted: AppColors.mistyMuted,
    headerCanopyTop: AppColors.mistyCanopyTop,
    headerCanopyBottom: AppColors.mistyCanopyBottom,
    verticalBgAsset: 'assets/images/misty_pine_vertical_bg.jpg',
    heroBgAsset: 'assets/images/misty_pine_hero_bg.jpg',
    coastalBgAsset: 'assets/images/misty_pine_hero_bg.jpg',
  );

  /// Memetakan konstanta aksen dari engine non-context ke token tema
  /// Misty Pine — Hybrid Mix agar kontras WCAG AA tetap terjaga.
  Color resolveAccent(Color raw) {
    if (isDark) return raw;
    if (raw == AppColors.income ||
        raw == AppColors.incomeOnDark ||
        raw == const Color(0xFF38B271)) {
      return income;
    }
    if (raw == AppColors.expense ||
        raw == AppColors.expenseOnDark ||
        raw == const Color(0xFFEF9A9A)) {
      return expense;
    }
    if (raw == AppColors.warning ||
        raw == AppColors.warningOnDark ||
        raw == const Color(0xFFE8A33D)) {
      return warning;
    }
    if (raw == AppColors.mistyPrimary) {
      return primary;
    }
    if (raw == AppColors.mistySecondary) {
      return accentSecondary;
    }
    if (raw == AppColors.mistyDockActive) {
      return highlightGold;
    }
    if (raw == AppColors.mistyTransfer ||
        raw == const Color(0xFF5EEAD4) ||
        raw == const Color(0xFF00897B)) {
      return transfer;
    }
    return raw;
  }

  @override
  AppThemeColors copyWith({
    bool? isDark,
    Color? bg,
    Color? cardSurface,
    Color? surfaceContainer,
    Color? featuredSurface,
    Color? featuredBorder,
    Color? glassSurface,
    Color? glassBorder,
    Color? glassHighlight,
    Color? accentHeroStart,
    Color? accentHeroEnd,
    Color? borderOutline,
    Color? inputBorder,
    Color? primary,
    Color? onPrimary,
    Color? accentSecondary,
    Color? highlightGold,
    Color? heroBackground,
    Color? fabBackground,
    Color? fabForeground,
    Color? income,
    Color? expense,
    Color? warning,
    Color? transfer,
    Color? onHeroIncome,
    Color? onHeroExpense,
    Color? textPrimary,
    Color? textMuted,
    Color? headerCanopyTop,
    Color? headerCanopyBottom,
    String? verticalBgAsset,
    String? heroBgAsset,
    String? coastalBgAsset,
  }) {
    return AppThemeColors(
      isDark: isDark ?? this.isDark,
      bg: bg ?? this.bg,
      cardSurface: cardSurface ?? this.cardSurface,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      featuredSurface: featuredSurface ?? this.featuredSurface,
      featuredBorder: featuredBorder ?? this.featuredBorder,
      glassSurface: glassSurface ?? this.glassSurface,
      glassBorder: glassBorder ?? this.glassBorder,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      accentHeroStart: accentHeroStart ?? this.accentHeroStart,
      accentHeroEnd: accentHeroEnd ?? this.accentHeroEnd,
      borderOutline: borderOutline ?? this.borderOutline,
      inputBorder: inputBorder ?? this.inputBorder,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      highlightGold: highlightGold ?? this.highlightGold,
      heroBackground: heroBackground ?? this.heroBackground,
      fabBackground: fabBackground ?? this.fabBackground,
      fabForeground: fabForeground ?? this.fabForeground,
      income: income ?? this.income,
      expense: expense ?? this.expense,
      warning: warning ?? this.warning,
      transfer: transfer ?? this.transfer,
      onHeroIncome: onHeroIncome ?? this.onHeroIncome,
      onHeroExpense: onHeroExpense ?? this.onHeroExpense,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      headerCanopyTop: headerCanopyTop ?? this.headerCanopyTop,
      headerCanopyBottom: headerCanopyBottom ?? this.headerCanopyBottom,
      verticalBgAsset: verticalBgAsset ?? this.verticalBgAsset,
      heroBgAsset: heroBgAsset ?? this.heroBgAsset,
      coastalBgAsset: coastalBgAsset ?? this.coastalBgAsset,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      isDark: t < 0.5 ? isDark : other.isDark,
      bg: Color.lerp(bg, other.bg, t) ?? bg,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t) ?? cardSurface,
      surfaceContainer:
          Color.lerp(surfaceContainer, other.surfaceContainer, t) ??
          surfaceContainer,
      featuredSurface:
          Color.lerp(featuredSurface, other.featuredSurface, t) ??
          featuredSurface,
      featuredBorder:
          Color.lerp(featuredBorder, other.featuredBorder, t) ?? featuredBorder,
      glassSurface:
          Color.lerp(glassSurface, other.glassSurface, t) ?? glassSurface,
      glassBorder:
          Color.lerp(glassBorder, other.glassBorder, t) ?? glassBorder,
      glassHighlight:
          Color.lerp(glassHighlight, other.glassHighlight, t) ?? glassHighlight,
      accentHeroStart:
          Color.lerp(accentHeroStart, other.accentHeroStart, t) ??
          accentHeroStart,
      accentHeroEnd:
          Color.lerp(accentHeroEnd, other.accentHeroEnd, t) ?? accentHeroEnd,
      borderOutline:
          Color.lerp(borderOutline, other.borderOutline, t) ?? borderOutline,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t) ?? inputBorder,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      accentSecondary:
          Color.lerp(accentSecondary, other.accentSecondary, t) ??
          accentSecondary,
      highlightGold:
          Color.lerp(highlightGold, other.highlightGold, t) ?? highlightGold,
      heroBackground:
          Color.lerp(heroBackground, other.heroBackground, t) ?? heroBackground,
      fabBackground:
          Color.lerp(fabBackground, other.fabBackground, t) ?? fabBackground,
      fabForeground:
          Color.lerp(fabForeground, other.fabForeground, t) ?? fabForeground,
      income: Color.lerp(income, other.income, t) ?? income,
      expense: Color.lerp(expense, other.expense, t) ?? expense,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      transfer: Color.lerp(transfer, other.transfer, t) ?? transfer,
      onHeroIncome:
          Color.lerp(onHeroIncome, other.onHeroIncome, t) ?? onHeroIncome,
      onHeroExpense:
          Color.lerp(onHeroExpense, other.onHeroExpense, t) ?? onHeroExpense,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      headerCanopyTop:
          Color.lerp(headerCanopyTop, other.headerCanopyTop, t) ??
          headerCanopyTop,
      headerCanopyBottom:
          Color.lerp(headerCanopyBottom, other.headerCanopyBottom, t) ??
          headerCanopyBottom,
      verticalBgAsset: t < 0.5 ? verticalBgAsset : other.verticalBgAsset,
      heroBgAsset: t < 0.5 ? heroBgAsset : other.heroBgAsset,
      coastalBgAsset: t < 0.5 ? coastalBgAsset : other.coastalBgAsset,
    );
  }
}

/// Gaya teks untuk angka finansial / nominal mata uang menggunakan [GoogleFonts.outfit]
/// dengan fitur tabularFigures agar digit angka sejajar rapi.
TextStyle appMoneyStyle(
  BuildContext? context, {
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? letterSpacing,
}) {
  const tabular = [FontFeature.tabularFigures()];
  return GoogleFonts.outfit(
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w700,
    color: color,
    letterSpacing: letterSpacing,
    fontFeatures: tabular,
  );
}

/// Gaya teks untuk metadata teknis / kode ledger menggunakan [GoogleFonts.jetBrainsMono]
TextStyle appMonoStyle(
  BuildContext? context, {
  double? fontSize,
  FontWeight? fontWeight,
  Color? color,
  double? letterSpacing,
}) {
  return GoogleFonts.jetBrainsMono(
    fontSize: fontSize,
    fontWeight: fontWeight ?? FontWeight.w500,
    color: color,
    letterSpacing: letterSpacing,
  );
}

/// Helper extension untuk mengakses token warna tema dan tipografi dari [BuildContext].
extension ThemeContextX on BuildContext {
  AppThemeColors get themeColors =>
      Theme.of(this).extension<AppThemeColors>() ??
      AppThemeColors.mistyPineHybrid;

  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;

  /// Shortcut praktis untuk mendapatkan gaya teks angka finansial.
  TextStyle moneyStyle({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
  }) => appMoneyStyle(
    this,
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );

  /// Shortcut praktis untuk mendapatkan gaya teks metadata teknis monospace.
  TextStyle monoStyle({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? letterSpacing,
  }) => appMonoStyle(
    this,
    fontSize: fontSize,
    fontWeight: fontWeight,
    color: color,
    letterSpacing: letterSpacing,
  );
}
