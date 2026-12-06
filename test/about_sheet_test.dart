import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wall_o_pay/core/l10n.dart';
import 'package:wall_o_pay/core/theme.dart';
import 'package:wall_o_pay/data/update_checker.dart';
import 'package:wall_o_pay/features/settings/about_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('About Sheet Misty Pine Identity Tests', () {
    Widget createTestApp({Locale locale = const Locale('en')}) {
      return MaterialApp(
        theme: buildTheme(),
        locale: locale,
        localizationsDelegates: const [
          AppStrings.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocale.supported,
        home: const Scaffold(
          body: AboutWallOPaySheet(),
        ),
      );
    }

    testWidgets('Renders Misty Pine identity, current version, and omits theme switcher', (tester) async {
      await tester.pumpWidget(createTestApp());
      await tester.pumpAndSettle();

      expect(find.text("About Wall o' Pay"), findsOneWidget);
      expect(
        find.text('v${UpdateCheckerService.currentVersion} • Release'),
        findsOneWidget,
      );
      expect(find.text('Clearer cashflow, calmer days.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Misty Pine'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Misty Pine'), findsOneWidget);

      expect(find.text('Cyberpunk'), findsNothing);
      expect(find.text('Switch to Cyberpunk Grid?'), findsNothing);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
    });

    testWidgets('In Indonesian locale, renders localized Misty Pine lore and actions', (tester) async {
      await tester.pumpWidget(createTestApp(locale: const Locale('id')));
      await tester.pumpAndSettle();

      expect(find.text("Tentang Wall o' Pay"), findsOneWidget);
      expect(find.text('Arus kas lebih jernih, hari lebih tenang.'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Cakrawala Tenang'),
        150,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text('Cakrawala Tenang'), findsOneWidget);
      expect(find.byIcon(Icons.swap_horiz_rounded), findsNothing);
    });
  });
}
