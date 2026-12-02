import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wall_o_pay/core/l10n.dart';
import 'package:wall_o_pay/core/theme.dart';
import 'package:wall_o_pay/features/splash/splash_page.dart';

void main() {
  Widget buildSplashApp({
    Locale locale = const Locale('en'),
    ThemeData? theme,
    VoidCallback? onFinish,
    bool disableAnimations = false,
    TextScaler textScaler = TextScaler.noScaling,
  }) {
    return MaterialApp(
      theme: theme ?? buildDarkTheme(),
      locale: locale,
      supportedLocales: AppLocale.supported,
      localizationsDelegates: [
        AppStrings.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          disableAnimations: disableAnimations,
          textScaler: textScaler,
        ),
        child: child!,
      ),
      home: SplashPage(onFinish: onFinish),
    );
  }

  Finder findAssetImageContaining(String needle) => find.byWidgetPredicate(
    (w) =>
        w is Image &&
        w.image is AssetImage &&
        (w.image as AssetImage).assetName.contains(needle),
  );

  group('Vice City Responsive Splash Screen Tests', () {
    testWidgets('Renders combination logo, brand name, and English tagline', (
      tester,
    ) async {
      var finished = false;

      await tester.pumpWidget(
        buildSplashApp(onFinish: () => finished = true),
      );

      // Verify the combination logo is rendered
      expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);

      // Verify the application wordmark is displayed
      expect(
        findAssetImageContaining('logo_wordmark_glossy_neon'),
        findsOneWidget,
      );

      // Verify the tagline is displayed in English
      expect(find.text('Grow Your Financial Habits.'), findsOneWidget);

      // Verify onFinish was triggered
      expect(finished, isTrue);
    });

    testWidgets('Renders Indonesian localized tagline properly', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildSplashApp(locale: const Locale('id')),
      );

      // Verify Indonesian translation
      expect(find.text('Tumbuhkan Kebiasaan Finansialmu.'), findsOneWidget);
      expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);
    });

    testWidgets('GlasshouseCombinationLogo renders asset image correctly', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: GlasshouseCombinationLogo(size: 120, showGlow: true),
            ),
          ),
        ),
      );

      expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
    });

    testWidgets(
      'Portrait compact phone with large text scale renders without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          buildSplashApp(
            theme: buildDarkTheme(),
            textScaler: const TextScaler.linear(1.8),
          ),
        );
        await tester.pump();

        expect(
          findAssetImageContaining('vice_city_vertical_bg'),
          findsOneWidget,
        );
        expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);
        expect(find.text('Grow Your Financial Habits.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Landscape phone uses coastal artwork and Row layout in Sunset & Daylight',
      (tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // Sunset (Dark)
        await tester.pumpWidget(buildSplashApp(theme: buildDarkTheme()));
        await tester.pump();
        expect(findAssetImageContaining('coastal_sunset_bg'), findsOneWidget);
        expect(find.byType(Row), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Daylight (Light)
        await tester.pumpWidget(buildSplashApp(theme: buildLightTheme()));
        await tester.pump(const Duration(milliseconds: 250));
        expect(findAssetImageContaining('coastal_daylight_bg'), findsOneWidget);
        expect(find.byType(Row), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('Tablet layout and reduced motion render cleanly', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1024, 768);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        buildSplashApp(theme: buildLightTheme(), disableAnimations: true),
      );
      await tester.pump();

      expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);
      expect(find.text('Grow Your Financial Habits.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
