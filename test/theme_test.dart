import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wall_o_pay/core/theme.dart';
import 'package:wall_o_pay/core/widgets.dart';
import 'package:wall_o_pay/data/prefs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Theme System Tests', () {
    late SharedPreferences sp;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      sp = await SharedPreferences.getInstance();
    });
    test('Misty Pine Hybrid Mix tokens, color scheme, and rounded shapes are configured correctly', () {
      final theme = buildTheme();
      final colors = theme.extension<AppThemeColors>()!;

      expect(colors, AppThemeColors.mistyPineHybrid);
      expect(colors.primary, AppColors.mistyPrimary);
      expect(colors.heroBackground, AppColors.mistyHeroBg);
      expect(colors.income, AppColors.income);
      expect(colors.expense, AppColors.expense);
      expect(colors.onHeroIncome, AppColors.incomeOnDark);
      expect(colors.onHeroExpense, AppColors.expenseOnDark);
      expect(colors.warning, AppColors.warning);
      expect(theme.colorScheme.primary, colors.primary);
      expect(theme.colorScheme.secondary, colors.accentSecondary);
      expect(theme.colorScheme.error, colors.expense);
      expect(theme.dividerColor, colors.borderOutline);
      expect(theme.dividerTheme.color, colors.borderOutline);
      expect(theme.dialogTheme.shape, isA<RoundedRectangleBorder>());
      expect(theme.snackBarTheme.shape, isA<RoundedRectangleBorder>());
      expect(theme.floatingActionButtonTheme.shape, isA<RoundedRectangleBorder>());
    });

    test('budgetColor dynamically responds to ratio and theme colors', () {
      const mistyColors = AppThemeColors.mistyPineHybrid;
      const scheme = ColorScheme.light();

      expect(budgetColor(0.5, scheme, mistyColors), scheme.primary);
      expect(budgetColor(0.85, scheme, mistyColors), mistyColors.warning);
      expect(budgetColor(1.2, scheme, mistyColors), mistyColors.expense);
    });

    test('appMoneyStyle applies Outfit with tabular figures', () {
      final moneyStyle = appMoneyStyle(
        null,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      );
      expect(moneyStyle.fontFamily, contains('Outfit'));
      expect(moneyStyle.fontFeatures, contains(const FontFeature.tabularFigures()));
    });

    test('Misty Pine Switch and Slider theme styles are configured', () {
      final theme = buildTheme();
      final colors = theme.extension<AppThemeColors>()!;

      expect(theme.switchTheme.thumbColor?.resolve({WidgetState.selected}), colors.primary);
      expect(theme.sliderTheme.activeTrackColor, colors.primary);
      expect(theme.sliderTheme.thumbColor, colors.primary);
    });

    testWidgets('AnimatedMoneyCounter animates and formats currency properly', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: AnimatedMoneyCounter(amount: 1500000),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Rp 1.500.000'), findsOneWidget);
    });

    testWidgets('UserAvatar renders CircleAvatar in Misty Pine theme', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(sp)],
          child: MaterialApp(
            theme: buildTheme(),
            home: const Scaffold(
              body: UserAvatar(size: 80),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CircleAvatar), findsOneWidget);
    });
  });
}
