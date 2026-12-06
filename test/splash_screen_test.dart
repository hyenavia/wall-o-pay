import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wall_o_pay/core/l10n.dart';
import 'package:wall_o_pay/core/theme.dart';
import 'package:wall_o_pay/data/notifications.dart';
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
      theme: theme ?? buildTheme(),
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

  group('Vault Lock — Misty Pine Hybrid Mix Splash Screen Tests', () {
    testWidgets(
      'Renders combination logo, 9-glyph kinetic wordmark, and English tagline',
      (tester) async {
        var finished = false;

        await tester.pumpWidget(
          buildSplashApp(onFinish: () => finished = true),
        );

        expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);
        expect(
          findAssetImageContaining('assets/images/logo.png'),
          findsOneWidget,
        );
        expect(find.byType(VaultLockWordmark), findsOneWidget);
        expect(
          findAssetImageContaining('assets/images/splash/glyph_'),
          findsNWidgets(9),
        );
        expect(find.bySemanticsLabel("Wall o' Pay"), findsWidgets);
        expect(find.text('Clearer cashflow, calmer days.'), findsOneWidget);
        expect(finished, isTrue);
      },
    );

    testWidgets('Renders Indonesian localized tagline properly', (
      tester,
    ) async {
      await tester.pumpWidget(buildSplashApp(locale: const Locale('id')));

      expect(
        find.text('Arus kas lebih jernih, hari lebih tenang.'),
        findsOneWidget,
      );
      expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);
      expect(find.byType(VaultLockWordmark), findsOneWidget);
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
      'VaultLockEmblem renders all 3 split logo layers cleanly across progress states',
      (tester) async {
        for (final p in [0.0, 0.5, 1.0]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: VaultLockEmblem(
                    size: 112,
                    leftProgress: p,
                    bottomProgress: p,
                    topProgress: p,
                  ),
                ),
              ),
            ),
          );
          expect(
            findAssetImageContaining('assets/images/splash/logo_left.png'),
            findsOneWidget,
          );
          expect(
            findAssetImageContaining('assets/images/splash/logo_bottom.png'),
            findsOneWidget,
          );
          expect(
            findAssetImageContaining('assets/images/splash/logo_top.png'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'VaultLockWordmark animates all 9 glyphs cleanly across convergence and shimmer states',
      (tester) async {
        for (final p in [0.0, 0.35, 0.65, 1.0]) {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: Center(
                  child: VaultLockWordmark(
                    height: 36,
                    fallbackFontSize: 30,
                    progress: p,
                    reducedMotion: false,
                    inkColor: AppColors.mistyOnPrimary,
                    accentColor: AppColors.mistyDockActive,
                  ),
                ),
              ),
            ),
          );
          expect(
            findAssetImageContaining('assets/images/splash/glyph_'),
            findsNWidgets(9),
          );
          expect(
            findAssetImageContaining('assets/images/splash/glyph_apos.png'),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        }
      },
    );

    testWidgets(
      'Portrait compact phone with large text scale renders without overflow',
      (tester) async {
        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          buildSplashApp(
            theme: buildTheme(),
            textScaler: const TextScaler.linear(1.8),
          ),
        );
        await tester.pump();

        expect(
          findAssetImageContaining('misty_pine_splash_bg'),
          findsOneWidget,
        );
        expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);
        expect(find.byType(VaultLockWordmark), findsOneWidget);
        expect(find.text('Clearer cashflow, calmer days.'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Landscape phone uses hero texture and horizontal layout cleanly',
      (tester) async {
        tester.view.physicalSize = const Size(844, 390);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(buildSplashApp(theme: buildTheme()));
        await tester.pump();
        expect(findAssetImageContaining('misty_pine_hero_bg'), findsOneWidget);
        expect(find.byType(Row), findsWidgets);
        expect(find.byType(VaultLockWordmark), findsOneWidget);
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
        buildSplashApp(theme: buildTheme(), disableAnimations: true),
      );
      await tester.pump();

      expect(find.byType(GlasshouseCombinationLogo), findsOneWidget);
      expect(find.byType(VaultLockWordmark), findsOneWidget);
      expect(find.text('Clearer cashflow, calmer days.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('Mint Tap Notification Ringtone Configuration Tests', () {
    test(
      'All Android notification channels use custom Mint Tap sound and v2 channel IDs',
      () {
        final channels = <AndroidNotificationDetails?>[
          NotificationService.buildBudgetAlertDetails().android,
          NotificationService.buildDebtReminderDetails().android,
          NotificationService.buildInstallmentReminderDetails().android,
          NotificationService.buildRecapDigestDetails().android,
          NotificationService.buildDailyReminderDetails().android,
        ];

        for (final details in channels) {
          expect(details, isNotNull);
          expect(details!.channelId, endsWith('_v2'));
          expect(details.playSound, isTrue);
          expect(details.sound, isA<RawResourceAndroidNotificationSound>());
          expect(
            (details.sound as RawResourceAndroidNotificationSound).sound,
            equals('mint_tap'),
          );
        }
      },
    );

    test('Android raw resource mint_tap.wav and R8 keep.xml exist on disk', () {
      final wav = File('android/app/src/main/res/raw/mint_tap.wav');
      final keep = File('android/app/src/main/res/raw/keep.xml');
      expect(wav.existsSync(), isTrue);
      expect(wav.lengthSync(), greaterThan(10000));
      expect(keep.existsSync(), isTrue);
      expect(keep.readAsStringSync(), contains('@raw/mint_tap'));
    });
  });
}
