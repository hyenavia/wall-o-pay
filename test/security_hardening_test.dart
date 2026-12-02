import 'dart:io';

import 'package:drift/native.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wall_o_pay/core/l10n.dart';
import 'package:wall_o_pay/core/period.dart';
import 'package:wall_o_pay/core/theme.dart';
import 'package:wall_o_pay/data/app_database.dart';
import 'package:wall_o_pay/data/auth_service.dart';
import 'package:wall_o_pay/data/budget_rule.dart';
import 'package:wall_o_pay/data/cloud.dart';
import 'package:wall_o_pay/data/cloud_sync.dart';
import 'package:wall_o_pay/data/export_service.dart';
import 'package:wall_o_pay/data/feature_prefs.dart';
import 'package:wall_o_pay/data/lock.dart';
import 'package:wall_o_pay/data/module_prefs.dart';
import 'package:wall_o_pay/data/notifications.dart';
import 'package:wall_o_pay/data/prefs.dart';
import 'package:wall_o_pay/data/profile.dart';
import 'package:wall_o_pay/data/providers.dart';
import 'package:wall_o_pay/data/recurring_service.dart';
import 'package:wall_o_pay/data/share_service.dart';
import 'package:wall_o_pay/data/tables.dart';
import 'package:wall_o_pay/data/transaction_parser.dart';
import 'package:wall_o_pay/data/update_checker.dart';
import 'package:wall_o_pay/features/auth/auth_page.dart';
import 'package:wall_o_pay/features/security/lock_screen.dart';
import 'package:wall_o_pay/features/settings/settings_actions.dart';

class _FakeUser extends Fake implements User {
  _FakeUser(this.uid);
  @override
  final String uid;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorageChannel =
      MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  const localAuthChannel = MethodChannel('plugins.flutter.io/local_auth');

  group('Threat Model Security Remediation Tests (TM-01 .. TM-14)', () {
    late SharedPreferences prefs;
    late Map<String, String> secureStore;
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      secureStore = <String, String>{};
      db = AppDatabase(NativeDatabase.memory());

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(secureStorageChannel, (call) async {
        final args =
            (call.arguments as Map?)?.cast<dynamic, dynamic>() ?? const {};
        final key = args['key'] as String?;
        switch (call.method) {
          case 'read':
            return key == null ? null : secureStore[key];
          case 'write':
            if (key != null && args['value'] != null) {
              secureStore[key] = args['value'] as String;
            }
            return null;
          case 'delete':
            if (key != null) secureStore.remove(key);
            return null;
          case 'deleteAll':
            secureStore.clear();
            return null;
          case 'readAll':
            return Map<String, String>.from(secureStore);
          default:
            return null;
        }
      });
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(localAuthChannel, (call) async {
        if (call.method == 'getAvailableBiometrics') return <String>[];
        return false;
      });
      await Lock.instance.load();
      await Lock.instance.clearLocal('guest');
      await Lock.instance.clearLocal('user-sec-1');
    });

    tearDown(() async {
      Lock.instance.nowWallMsOverride = null;
      Lock.instance.monotonicMsOverride = null;
      Lock.instance.pendingPinResetConfirmationUid.value = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(secureStorageChannel, null);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(localAuthChannel, null);
      await Lock.instance.clearLocal('guest');
      await Lock.instance.clearLocal('user-sec-1');
      await Lock.instance.clearLocal('uid-a');
      await db.close();
    });

    testWidgets(
      'TM-01: Forgot PIN -> Log Out wipes local SQLite database, profile, and sync cursor for logged-in user',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.runAsync(() async {
          await prefs.setString('current_sync_user_id', 'user-sec-1');
          await prefs.setInt('sync_pull_cursor_user-sec-1', 123456789);
          await prefs.setString('nickname_user-sec-1', 'SecretUser');
          await db.addTransaction(
            amount: 950000,
            type: TxType.expense,
            categoryId: 'cat-exp-food',
            date: DateTime(2026, 11, 20),
            note: 'Confidential Dinner',
          );
          await Lock.instance.ensureLocalLoaded('user-sec-1');
          await Lock.instance.setPin('123456');
        });

        expect((await tester.runAsync(db.allActiveTransactions))?.length, 1);
        expect(Lock.instance.state.value.enabled, isTrue);

        var unlockedCalled = false;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              databaseProvider.overrideWithValue(db),
              currentUserProvider.overrideWithValue(_FakeUser('user-sec-1')),
            ],
            child: MaterialApp(
              theme: buildTheme(),
              locale: const Locale('en'),
              supportedLocales: AppLocale.supported,
              localizationsDelegates: const [
                AppStrings.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: LockScreen(onUnlock: () => unlockedCalled = true),
            ),
          ),
        );
        await tester.pump();

        // Tap "Forgot PIN?" and confirm "Log Out" inside runAsync so real SQLite I/O completes
        await tester.tap(find.text('Forgot PIN?'));
        await tester.pumpAndSettle();
        expect(find.text('Log Out'), findsOneWidget);

        await tester.tap(find.text('Log Out'));
        await tester.pump();
        for (var i = 0; i < 10 && !unlockedCalled; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump();
        }
        await tester.pumpAndSettle();

        expect(unlockedCalled, isTrue);
        final remainingTxs =
            await tester.runAsync(db.allActiveTransactions) ?? const [];
        expect(remainingTxs, isEmpty);
        expect(prefs.getString('current_sync_user_id'), isNull);
        expect(prefs.getInt('sync_pull_cursor_user-sec-1'), isNull);
        expect(prefs.getString('nickname_user-sec-1'), isNull);
        expect(secureStore['lock.hash.user-sec-1'], isNull);
        expect(
          prefs.getBool('pending_pin_reset_after_auth_user-sec-1'),
          isTrue,
        );
      },
    );

    test(
      'TM-03: ExportService.buildCsvContent neutralizes formula injection prefixes (=, +, -, @, tab, CR)',
      () async {
        final now = DateTime(2026, 11, 21);
        final cats = {
          'cat-exp-food': Category(
            id: 'cat-exp-food',
            name: '=HYPERLINK("http://evil.tld","Food")',
            type: TxType.expense,
            icon: 'restaurant',
            colorValue: 0xFFEF6C00,
            createdAt: now,
            updatedAt: now,
          ),
        };
        final wallets = {
          'wallet-main': Wallet(
            id: 'wallet-main',
            name: '@SUM(A1:A10)',
            type: 'bank',
            initialBalance: 0,
            icon: 'account_balance',
            colorValue: 0xFF1E4238,
            fundRole: FundRole.cashflow,
            createdAt: now,
            updatedAt: now,
          ),
        };
        final rows = [
          TransactionEntry(
            id: 'tx-formula-1',
            amount: 50000,
            type: TxType.expense,
            categoryId: 'cat-exp-food',
            walletId: 'wallet-main',
            date: now,
            note: '=cmd|\' /C calc\'!A0',
            fundRole: FundRole.cashflow,
            createdAt: now,
            updatedAt: now,
          ),
          TransactionEntry(
            id: 'tx-formula-2',
            amount: 25000,
            type: TxType.expense,
            categoryId: 'cat-exp-food',
            walletId: 'wallet-main',
            date: now,
            note: '  -2+3+cmd|\' /C notepad\'!A0',
            fundRole: FundRole.cashflow,
            createdAt: now,
            updatedAt: now,
          ),
        ];

        final csv = ExportService.buildCsvContent(
          rows: rows,
          categories: cats,
          wallets: wallets,
        );

        expect(csv, contains('"\'=HYPERLINK(""http://evil.tld"",""Food"")"'));
        expect(csv, contains('"\'@SUM(A1:A10)"'));
        expect(csv, contains('"\'=cmd|\' /C calc\'!A0"'));
        expect(csv, contains('"\'  -2+3+cmd|\' /C notepad\'!A0"'));
      },
    );

    test(
      'TM-05 & TM-13: Lock stores lockout counters in FlutterSecureStorage and guards against backward clock rollback',
      () async {
        await Lock.instance.ensureLocalLoaded('user-sec-1');
        await Lock.instance.setPin('654321');

        for (var i = 0; i < 4; i++) {
          expect(Lock.instance.verify('000000'), isFalse);
          expect(Lock.instance.isLockedOut, isFalse);
        }
        // Fails count is stored in secureStore, not plaintext SharedPreferences
        expect(secureStore['lock.fails.user-sec-1'], '4');
        expect(prefs.getInt('lock.fails.user-sec-1'), isNull);

        // 5th failure triggers lockout tier 1 (30s)
        expect(Lock.instance.verify('000000'), isFalse);
        expect(Lock.instance.isLockedOut, isTrue);
        expect(secureStore['lock.lockoutTier.user-sec-1'], '1');
        expect(secureStore['lock.lockoutUntil.user-sec-1'], isNotNull);
        expect(prefs.getInt('lock.lockoutUntil.user-sec-1'), isNull);

        // Simulate backward clock tampering (lockoutUntil is suddenly 2 hours in the future relative to wall clock)
        final farFutureMs = DateTime.now()
            .add(const Duration(hours: 2))
            .millisecondsSinceEpoch;
        secureStore['lock.lockoutUntil.user-sec-1'] = farFutureMs.toString();
        await Lock.instance.ensureLocalLoaded('user-sec-1');

        // remainingLockoutSeconds must be clamped to <= 300s (5 minutes max tier)
        expect(Lock.instance.remainingLockoutSeconds, lessThanOrEqualTo(300));
        expect(Lock.instance.remainingLockoutSeconds, greaterThan(250));
      },
    );

    test(
      'TM-09: clampRemoteUpdatedAt, applyRemote validation, and isSafeReceiptDeletionPath prevent poisoning & arbitrary file delete',
      () async {
        final now = DateTime(2026, 11, 21, 12, 0);
        final poisonedFuture = DateTime(2099, 1, 1);
        final clamped =
            AppDatabase.clampRemoteUpdatedAt(poisonedFuture, now: now);
        expect(clamped, now);

        // applyRemote clamps far-future updatedAt, strips unsafe .sqlite receiptPath, and rejects negative amount
        final txSync =
            db.syncTables.firstWhere((t) => t.name == 'transactions');
        final rejectedNegative = await txSync.applyRemote({
          'id': 'tx-neg',
          'amount': -50000,
          'type': 'expense',
          'categoryId': 'cat-exp-food',
          'note': 'Negative',
          'date': now.millisecondsSinceEpoch,
          'walletId': 'wallet-main',
          'toWalletId': null,
          'receiptPath': null,
          'needWant': null,
          'createdAt': now.millisecondsSinceEpoch,
          'updatedAt': now.millisecondsSinceEpoch,
          'deletedAt': null,
        });
        expect(rejectedNegative, isFalse);

        final appliedPoisoned = await txSync.applyRemote({
          'id': 'tx-poison',
          'amount': 75000,
          'type': 'expense',
          'categoryId': 'cat-exp-food',
          'note': 'Poisoned receipt & timestamp',
          'date': now.millisecondsSinceEpoch,
          'walletId': 'wallet-main',
          'toWalletId': null,
          'receiptPath': '/data/user/0/com.example.wall_o_pay/databases/wall_o_pay.sqlite',
          'needWant': null,
          'createdAt': now.millisecondsSinceEpoch,
          'updatedAt': poisonedFuture.millisecondsSinceEpoch,
          'deletedAt': null,
        });
        expect(appliedPoisoned, isTrue);

        final saved = (await db.allActiveTransactions()).single;
        expect(saved.id, 'tx-poison');
        expect(saved.receiptPath, isNull);
        expect(
          saved.updatedAt.isBefore(DateTime.now().add(const Duration(minutes: 1))),
          isTrue,
        );

        // Verify isSafeReceiptDeletionPath blocks deleting arbitrary files outside allowed receipt/cache directories
        final tempRoot = Directory.systemTemp.createTempSync('wop_sec_test_');
        addTearDown(() {
          if (tempRoot.existsSync()) tempRoot.deleteSync(recursive: true);
        });
        final allowedReceiptsDir = Directory('${tempRoot.path}/shared_receipts')
          ..createSync(recursive: true);
        final otherDbDir = Directory('${tempRoot.path}/databases')
          ..createSync(recursive: true);

        final safeReceiptFile =
            File('${allowedReceiptsDir.path}/receipt_123.jpg');
        final sensitiveDbFile = File('${otherDbDir.path}/wall_o_pay.sqlite');
        final xmlPrefFile =
            File('${allowedReceiptsDir.path}/shared_prefs.xml');

        expect(
          AppDatabase.isSafeReceiptDeletionPath(
            safeReceiptFile.path,
            allowedParentDirs: [allowedReceiptsDir.path],
          ),
          isTrue,
        );
        expect(
          AppDatabase.isSafeReceiptDeletionPath(
            sensitiveDbFile.path,
            allowedParentDirs: [allowedReceiptsDir.path],
          ),
          isFalse,
        );
        expect(
          AppDatabase.isSafeReceiptDeletionPath(
            xmlPrefFile.path,
            allowedParentDirs: [allowedReceiptsDir.path],
          ),
          isFalse,
        );
      },
    );

    test(
      'TM-12 & TM-14: UpdateCheckerService.isTrustedReleaseUrl and ProfileController.maxPhotoBase64Length enforce bounds',
      () {
        expect(
          UpdateCheckerService.isTrustedReleaseUrl(
            'https://github.com/hyenavia/wall-o-pay/releases/latest/download/Wall_o_Pay.apk',
          ),
          isTrue,
        );
        expect(
          UpdateCheckerService.isTrustedReleaseUrl(
            'https://objects.githubusercontent.com/github-production-release-asset/Wall_o_Pay.apk',
          ),
          isTrue,
        );
        expect(
          UpdateCheckerService.isTrustedReleaseUrl(
            'http://github.com/hyenavia/wall-o-pay/releases/latest/download/Wall_o_Pay.apk',
          ),
          isFalse,
        );
        expect(
          UpdateCheckerService.isTrustedReleaseUrl(
            'https://evil.example.com/Wall_o_Pay.apk',
          ),
          isFalse,
        );
        expect(
          UpdateCheckerService.isTrustedReleaseUrl(
            'https://github.com/other-user/other-repo/releases/download/v1.0/app.apk',
          ),
          isFalse,
        );

        expect(ProfileController.maxPhotoBase64Length, 800000);
      },
    );

    testWidgets(
      'P0-1: Forgot PIN fails closed when signOut throws (PIN remains active, gate stays locked, pending reset rolled back)',
      (tester) async {
        tester.view.physicalSize = const Size(1080, 2400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.runAsync(() async {
          await Lock.instance.ensureLocalLoaded('user-sec-1');
          await Lock.instance.setPin('123456');
        });

        var unlockedCalled = false;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              databaseProvider.overrideWithValue(db),
              currentUserProvider.overrideWithValue(_FakeUser('user-sec-1')),
            ],
            child: MaterialApp(
              theme: buildTheme(),
              locale: const Locale('en'),
              supportedLocales: AppLocale.supported,
              localizationsDelegates: const [
                AppStrings.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: LockScreen(
                onUnlock: () => unlockedCalled = true,
                signOutOverride: () async => throw Exception('network-down'),
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.tap(find.text('Forgot PIN?'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Log Out'));
        await tester.pump();
        for (var i = 0; i < 10; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump();
          if (find
              .text('Unable to log out right now. Please try again.')
              .evaluate()
              .isNotEmpty) {
            break;
          }
        }
        await tester.pumpAndSettle();

        expect(unlockedCalled, isFalse);
        expect(Lock.instance.state.value.enabled, isTrue);
        expect(secureStore['lock.hash.user-sec-1'], isNotNull);
        expect(prefs.getBool(Lock.pendingPinResetKey('user-sec-1')), isNull);
        expect(
          find.text('Unable to log out right now. Please try again.'),
          findsOneWidget,
        );
      },
    );

    test(
      'P0-2: Pending PIN reset expires after TTL and startSync queues explicit confirmation instead of silently disabling PIN',
      () async {
        final baseNow = 1700000000000;
        await Lock.markPendingPinReset(prefs, 'user-sec-1', nowMs: baseNow);
        expect(
          Lock.hasValidPendingPinReset(prefs, 'user-sec-1', nowMs: baseNow + 60000),
          isTrue,
        );
        expect(
          Lock.hasValidPendingPinReset(
            prefs,
            'user-sec-1',
            nowMs: baseNow + Lock.pendingPinResetTtlMs + 1,
          ),
          isFalse,
        );

        await Lock.markPendingPinReset(prefs, 'user-sec-1');
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
          ],
        );
        addTearDown(container.dispose);

        await container.read(autoSyncServiceProvider).startSync('user-sec-1');
        expect(Lock.instance.pendingPinResetConfirmationUid.value, 'user-sec-1');
        // Flag must remain until owner explicitly confirms in HomeShell dialog
        expect(prefs.getBool(Lock.pendingPinResetKey('user-sec-1')), isTrue);
      },
    );

    test(
      'P0-3: Forward OS wall-clock jump cannot bypass monotonic PIN brute-force lockout',
      () async {
        var wallMs = 1700000000000;
        var monoMs = 50000;
        Lock.instance.nowWallMsOverride = () => wallMs;
        Lock.instance.monotonicMsOverride = () => monoMs;

        await Lock.instance.ensureLocalLoaded('user-sec-1');
        await Lock.instance.setPin('654321');

        for (var i = 0; i < 5; i++) {
          expect(Lock.instance.verify('000000'), isFalse);
        }
        expect(Lock.instance.isLockedOut, isTrue);
        expect(secureStore['lock.fails.user-sec-1'], '5');

        // Jump wall clock forward by 10 minutes while monotonic clock only advances 1s
        wallMs += 10 * 60 * 1000;
        monoMs += 1000;

        expect(Lock.instance.isLockedOut, isTrue);
        expect(Lock.instance.remainingLockoutSeconds, greaterThanOrEqualTo(28));
        expect(Lock.instance.verify('654321'), isFalse);

        // Advance monotonic clock past 30s lockout penalty -> valid PIN succeeds
        monoMs += 30000;
        expect(Lock.instance.isLockedOut, isFalse);
        expect(Lock.instance.verify('654321'), isTrue);
      },
    );

    testWidgets(
      'P0-4: SettingsActions.clearAccountLocalState purges Account A budget, prefs, PIN secrets, and notification keys',
      (tester) async {
        await tester.runAsync(() async {
          await prefs.setString('pref_budget_total_pools', '{"2026-12":5000000}');
          await prefs.setString('pref_budget_total_pools_uid-a', '{"2026-12":5000000}');
          await prefs.setString('pref_currency', 'USD');
          await prefs.setString('pref_currency_uid-a', 'USD');
          await prefs.setBool('pref_rollover', true);
          await prefs.setBool('pref_module_goals', false);
          await prefs.setBool('pref_hide_balance', true);
          await prefs.setInt('alert_2026-12_cat-exp-food', 100);
          await prefs.setString('notified_debt_d1', '2026-12-02');
          await prefs.setString('current_sync_user_id', 'uid-a');
          await Lock.instance.ensureLocalLoaded('uid-a');
          await Lock.instance.setPin('246810');
        });

        late WidgetRef capturedRef;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              sharedPreferencesProvider.overrideWithValue(prefs),
              databaseProvider.overrideWithValue(db),
            ],
            child: MaterialApp(
              home: Consumer(
                builder: (context, ref, _) {
                  capturedRef = ref;
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
        );
        await tester.pump();

        await tester.runAsync(
          () => SettingsActions.clearAccountLocalState(capturedRef, userUid: 'uid-a'),
        );

        expect(prefs.getString('pref_budget_total_pools'), isNull);
        expect(prefs.getString('pref_budget_total_pools_uid-a'), isNull);
        expect(prefs.getString('pref_currency'), isNull);
        expect(prefs.getString('pref_currency_uid-a'), isNull);
        expect(prefs.getBool('pref_rollover'), isNull);
        expect(prefs.getBool('pref_module_goals'), isNull);
        expect(prefs.getBool('pref_hide_balance'), isNull);
        expect(prefs.getInt('alert_2026-12_cat-exp-food'), isNull);
        expect(prefs.getString('notified_debt_d1'), isNull);
        expect(prefs.getString('current_sync_user_id'), isNull);
        expect(secureStore['lock.hash.uid-a'], isNull);
        expect(capturedRef.read(budgetRuleProvider).totalPools, isEmpty);
        expect(capturedRef.read(featurePrefsProvider).rollover, isFalse);
        expect(capturedRef.read(modulePrefsProvider).goals, isTrue);
        expect(capturedRef.read(hideBalanceProvider), isFalse);
      },
    );

    test(
      'P0-5: Persistent discardGuestDataOnNextLogin survives restart, hasAnyUserData detects non-tx guest data, and guest PIN migration does not outrank cloud PIN',
      () async {
        expect(await db.hasAnyUserData(), isFalse);
        await db.addDebt(
          person: 'Budi',
          amount: 250000,
          direction: DebtDirection.borrowed,
        );
        expect(await db.hasAnyTransaction(), isFalse);
        expect(await db.hasAnyUserData(), isTrue);

        final container1 = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
          ],
        );
        await container1
            .read(autoSyncServiceProvider)
            .setDiscardGuestDataOnNextLogin(true);
        container1.dispose();

        // Simulate app restart with fresh ProviderContainer
        final container2 = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            databaseProvider.overrideWithValue(db),
          ],
        );
        addTearDown(container2.dispose);
        expect(
          container2.read(autoSyncServiceProvider).discardGuestDataOnNextLogin,
          isTrue,
        );
        await container2.read(autoSyncServiceProvider).startSync('uid-new');
        expect(await db.hasAnyUserData(), isFalse);
        expect(
          prefs.getBool(AutoSyncService.pendingDiscardGuestKey),
          isNull,
        );

        // Migrated guest PIN uses updatedAt=1 so it never overwrites a real cloud PIN
        await Lock.instance.ensureLocalLoaded(null);
        await Lock.instance.setPin('111111');
        await Lock.instance.migrateGuestToUser('uid-target');
        expect(prefs.getInt('lock.updatedAt.uid-target'), 1);
      },
    );

    test(
      'P0-6: Budget alert privacy redaction gate and Android 12+ dataExtractionRules manifest wiring',
      () async {
        await Lock.instance.ensureLocalLoaded(null);
        await Lock.instance.clearLocal('guest');
        await prefs.setBool('pref_hide_balance', false);
        expect(shouldRedactSensitiveNotification(prefs), isFalse);

        await prefs.setBool('pref_hide_balance', true);
        expect(shouldRedactSensitiveNotification(prefs), isTrue);

        await prefs.setBool('pref_hide_balance', false);
        await Lock.instance.setPin('123456');
        expect(shouldRedactSensitiveNotification(prefs), isTrue);

        final manifest =
            File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
        expect(
          manifest,
          contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
        );
        final rulesXml = File(
          'android/app/src/main/res/xml/data_extraction_rules.xml',
        ).readAsStringSync();
        expect(rulesXml, contains('<device-transfer>'));
        expect(rulesXml, contains('<exclude domain="database" />'));
        expect(rulesXml, contains('<exclude domain="sharedpref" />'));
      },
    );

    test(
      'P1-1: firestore.rules closes public /usernames access, blocks new writes, and binds /users/{uid}.email to auth token',
      () {
        final rules = File('firestore.rules').readAsStringSync();
        expect(rules, isNot(contains('allow get: if true')));
        expect(rules, contains('allow read, delete: if isDocOwner();'));
        expect(rules, contains('allow create, update: if false;'));
        expect(
          rules,
          contains('data.email.lower() == request.auth.token.email.lower()'),
        );
        expect(rules, contains('allow read, write: if false;'));
      },
    );

    testWidgets(
      'P1-2: Email-only login validation and AuthPage UI/l10n reject bare usernames',
      (tester) async {
        expect(
          AuthService.normalizeAndValidateEmail('  user@example.com  '),
          'user@example.com',
        );
        expect(
          () => AuthService.normalizeAndValidateEmail('just_a_username'),
          throwsA(
            isA<AuthFailure>().having((e) => e.code, 'code', 'invalid-email'),
          ),
        );
        expect(
          () => AuthService.normalizeAndValidateEmail('bad@domain'),
          throwsA(
            isA<AuthFailure>().having((e) => e.code, 'code', 'invalid-email'),
          ),
        );

        final id = AppStrings('id');
        expect(
          id.tr('Enter your email and password.'),
          'Isi email dan kata sandi.',
        );
        expect(
          id.tr('Incorrect email or password.'),
          'Email atau kata sandi salah.',
        );
        expect(
          id.tr(
            'Failed to erase cloud data. Your account was not deleted. Please try again.',
          ),
          'Gagal menghapus data cloud. Akun kamu tidak dihapus. Silakan coba lagi.',
        );

        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            firebaseReadyProvider.overrideWithValue(true),
          ],
        );
        addTearDown(container.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: buildTheme(),
              locale: const Locale('en'),
              supportedLocales: AppLocale.supported,
              localizationsDelegates: const [
                AppStrings.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const AuthPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Email'), findsOneWidget);
        expect(find.text('Email or username'), findsNothing);
        final emailField = tester.widget<TextField>(find.byType(TextField).first);
        expect(emailField.keyboardType, TextInputType.emailAddress);
      },
    );

    test(
      'P1-3: Atomic sign-up deletes /users/{uid} before user.delete() on failure and rethrows real error',
      () async {
        final events1 = <String>[];
        await expectLater(
          AuthService.runAtomicSignUpSteps(
            writeUserRoot: () async {
              events1.add('writeUserRoot');
              throw StateError('firestore-unavailable');
            },
            updateDisplayName: () async => events1.add('updateDisplayName'),
            deleteUserRoot: () async => events1.add('deleteUserRoot'),
            deleteAuthUser: () async => events1.add('deleteAuthUser'),
          ),
          throwsA(isA<StateError>()),
        );
        expect(events1, ['writeUserRoot', 'deleteAuthUser']);

        final events2 = <String>[];
        await expectLater(
          AuthService.runAtomicSignUpSteps(
            writeUserRoot: () async => events2.add('writeUserRoot'),
            updateDisplayName: () async {
              events2.add('updateDisplayName');
              throw StateError('display-name-failed');
            },
            deleteUserRoot: () async => events2.add('deleteUserRoot'),
            deleteAuthUser: () async => events2.add('deleteAuthUser'),
          ),
          throwsA(isA<StateError>()),
        );
        expect(
          events2,
          ['writeUserRoot', 'updateDisplayName', 'deleteUserRoot', 'deleteAuthUser'],
        );
      },
    );

    test(
      'P1-4: Fail-closed account deletion enforces password re-auth and aborts before user.delete() on cloud wipe failure',
      () async {
        var wiped = false;
        var deleted = false;
        await expectLater(
          AuthService.runFailClosedAccountDeletion(
            hasPasswordProvider: true,
            password: '',
            email: 'user@example.com',
            reauthenticate: (_, _) async {},
            wipeCloudData: () async => wiped = true,
            deleteAuthUser: () async => deleted = true,
          ),
          throwsA(
            isA<AuthFailure>()
                .having((e) => e.code, 'code', 'requires-recent-login'),
          ),
        );
        expect(wiped, isFalse);
        expect(deleted, isFalse);

        final events = <String>[];
        await expectLater(
          AuthService.runFailClosedAccountDeletion(
            hasPasswordProvider: true,
            password: 'secret-password',
            email: 'user@example.com',
            reauthenticate: (_, _) async => events.add('reauth'),
            wipeCloudData: () async {
              events.add('wipe');
              throw const AuthFailure('cloud-wipe-failed');
            },
            deleteAuthUser: () async => events.add('deleteAuthUser'),
          ),
          throwsA(
            isA<AuthFailure>()
                .having((e) => e.code, 'code', 'cloud-wipe-failed'),
          ),
        );
        expect(events, ['reauth', 'wipe']);

        final okEvents = <String>[];
        await AuthService.runFailClosedAccountDeletion(
          hasPasswordProvider: true,
          password: 'secret-password',
          email: 'user@example.com',
          reauthenticate: (_, _) async => okEvents.add('reauth'),
          wipeCloudData: () async => okEvents.add('wipe'),
          deleteAuthUser: () async => okEvents.add('deleteAuthUser'),
        );
        expect(okEvents, ['reauth', 'wipe', 'deleteAuthUser']);
      },
    );

    test(
      'P2-1: Android IPC hardening in MainActivity/Manifest and ShareService bounded queue',
      () {
        final manifest =
            File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
        expect(manifest, contains('android:usesCleartextTraffic="false"'));

        final kotlin = File(
          'android/app/src/main/kotlin/com/example/wall_o_pay/MainActivity.kt',
        ).readAsStringSync();
        expect(kotlin, contains('if (scheme != "content") return false'));
        expect(kotlin, contains('resolveContentProvider'));
        expect(kotlin, contains('isValidImageMagicBytes'));
        expect(kotlin, contains('shareExecutor.execute'));
        expect(kotlin, contains('SHARE_READ_TIMEOUT_MS'));
        expect(kotlin, contains('PENDING_STAGED_DIR_NAME'));
        expect(kotlin, contains('parsed.scheme?.lowercase() == "https"'));

        ShareService.resetForTesting();
        for (var i = 0; i < 12; i++) {
          ShareService.enqueueForTesting({
            'text': 'x' * 6000,
          });
        }
        expect(
          ShareService.pendingQueueLength,
          ShareService.maxPendingQueueSize,
        );
        ShareService.resetForTesting();
      },
    );

    test(
      'P2-2: TransactionParser eliminates extractMerchantNote ReDoS and caps unsafe amounts',
      () {
        final adversarial = 'di${' ' * 50000}!';
        final sw = Stopwatch()..start();
        final note = TransactionParser.extractMerchantNote(adversarial, 'GoPay');
        sw.stop();
        expect(note, 'Transaksi GoPay');
        expect(sw.elapsedMilliseconds, lessThan(250));

        expect(
          TransactionParser.extractMerchantNote(
            'Transaksi GoPay di Kopi Kenangan sebesar Rp 25.000 berhasil',
            'GoPay',
          ),
          'Kopi Kenangan',
        );
        expect(TransactionParser.extractAmount('Rp 25.000'), 25000);
        expect(
          TransactionParser.extractAmount('Rp 999999999999999'),
          isNull,
        );
      },
    );

    test(
      'P2-3: Backup import pre-validates preferences and budgetConfig atomically before writing SQLite',
      () async {
        final exporter = ExportService(db);
        final txJson = {
          'id': 'tx-atomic-1',
          'amount': 50000,
          'type': TxType.expense.name,
          'categoryId': 'cat-exp-food',
          'date': DateTime(2026, 12, 1).millisecondsSinceEpoch,
          'note': 'Should rollback',
          'walletId': 'wallet-main',
          'fundRole': FundRole.cashflow.name,
          'createdAt': DateTime(2026, 12, 1).millisecondsSinceEpoch,
          'updatedAt': DateTime(2026, 12, 1).millisecondsSinceEpoch,
        };

        final badPrefsRes = await exporter.importBackupMap({
          'app': 'wall_o_pay',
          'version': 1,
          'preferences': {'firstDayOfMonth': 200000000},
          'transactions': [txJson],
        });
        expect(badPrefsRes, startsWith('Import failed:'));
        expect(await db.allActiveTransactions(), isEmpty);

        final badBudgetRes = await exporter.importBackupMap({
          'app': 'wall_o_pay',
          'version': 1,
          'budgetConfig': {
            'totalPools': {'2026-12': -500},
          },
          'transactions': [txJson],
        });
        expect(badBudgetRes, startsWith('Import failed:'));
        expect(await db.allActiveTransactions(), isEmpty);
      },
    );

    test(
      'P2-4: BudgetRuleNotifier.importConfig merges non-destructively and Period/AppPrefs clamp out-of-range days',
      () async {
        final container = ProviderContainer(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            firebaseReadyProvider.overrideWithValue(false),
          ],
        );
        addTearDown(container.dispose);

        final budget = container.read(budgetRuleProvider.notifier);
        await budget.setTotalBudget('2026-11', 5000000);
        await budget.setCategoryBucket('cat-exp-food', BudgetBucket.needs);

        // Empty config payload must NOT wipe existing local config
        await budget.importConfig({'totalPools': {}});
        expect(container.read(budgetRuleProvider).getTotalBudget('2026-11'), 5000000);
        expect(
          container.read(budgetRuleProvider).categoryBuckets['cat-exp-food'],
          BudgetBucket.needs,
        );

        // New period merges while preserving existing period
        await budget.importConfig({
          'totalPools': {'2026-12': 7000000},
        });
        expect(container.read(budgetRuleProvider).getTotalBudget('2026-11'), 5000000);
        expect(container.read(budgetRuleProvider).getTotalBudget('2026-12'), 7000000);

        // Out-of-range payday never throws ArgumentError
        final period = Period.containing(
          PeriodType.monthly,
          DateTime(2026, 12, 2),
          firstDayOfMonth: 200000000,
        );
        expect(period.start.year, 2026);
        expect(AppPrefsController.sanitizeFirstDayOfMonth(200000000), 1);
        expect(AppPrefsController.sanitizeFirstDayOfWeek(99), DateTime.monday);
      },
    );

    test(
      'P2-5: Recurring rules reject invalid dayOfMonth/dayOfWeek on import, RecurringService clamps safely, and CSV neutralizes leading NUL+formula',
      () async {
        final nowMs = DateTime(2026, 12, 1).millisecondsSinceEpoch;
        final badApplied = await db.importBackup({
          'app': 'wall_o_pay',
          'version': 1,
          'recurringRules': [
            {
              'id': 'rec-bad-1',
              'title': 'Bad Month',
              'amount': 100000,
              'type': TxType.expense.name,
              'categoryId': 'cat-exp-housing',
              'walletId': 'wallet-main',
              'frequency': RecurFrequency.monthly.name,
              'dayOfMonth': -200000000,
              'startDate': nowMs,
              'nextDueDate': nowMs,
              'isActive': true,
              'note': '',
              'createdAt': nowMs,
              'updatedAt': nowMs,
            },
            {
              'id': 'rec-bad-2',
              'title': 'Bad Week',
              'amount': 100000,
              'type': TxType.expense.name,
              'categoryId': 'cat-exp-housing',
              'walletId': 'wallet-main',
              'frequency': RecurFrequency.weekly.name,
              'dayOfWeek': 99,
              'startDate': nowMs,
              'nextDueDate': nowMs,
              'isActive': true,
              'note': '',
              'createdAt': nowMs,
              'updatedAt': nowMs,
            },
          ],
        });
        expect(badApplied, 0);

        final nextDue = RecurringService.calculateNextDueDate(
          RecurFrequency.monthly,
          DateTime(2026, 11, 1),
          dayOfMonth: -200000000,
          referenceNow: DateTime(2026, 11, 1),
        );
        expect(nextDue, DateTime(2026, 12, 1));

        final csv = ExportService.buildCsvContent(
          rows: [
            TransactionEntry(
              id: 'tx-csv-1',
              amount: 10000,
              type: TxType.expense,
              categoryId: 'cat-exp-food',
              date: DateTime(2026, 12, 1),
              note: '\x00=SUM(A1:A2)',
              walletId: 'wallet-main',
              fundRole: FundRole.cashflow,
              createdAt: DateTime(2026, 12, 1),
              updatedAt: DateTime(2026, 12, 1),
            ),
          ],
          categories: const {},
          wallets: const {},
        );
        expect(csv, contains("\"'=SUM(A1:A2)\""));
      },
    );

    test(
      'P3-1: UpdateCheckerService separates external UI links from APK updates and caps API response size',
      () async {
        expect(
          UpdateCheckerService.isTrustedExternalUiUrl(
            'https://github.com/hyenavia/wall-o-pay',
          ),
          isTrue,
        );
        expect(
          UpdateCheckerService.isTrustedExternalUiUrl(
            'https://forms.gle/jzhTG5HmxA96xCsX8',
          ),
          isTrue,
        );
        expect(
          UpdateCheckerService.isTrustedExternalUiUrl(
            'https://forms.gle/W5MNr8eeZcmiiPbp9',
          ),
          isTrue,
        );
        expect(
          UpdateCheckerService.isTrustedExternalUiUrl(
            'https://hyenavia.github.io/wall-o-pay/',
          ),
          isTrue,
        );

        expect(
          UpdateCheckerService.isTrustedExternalUiUrl(
            'http://github.com/hyenavia/wall-o-pay',
          ),
          isFalse,
        );
        expect(
          UpdateCheckerService.isTrustedExternalUiUrl(
            'https://github.com/other/repo',
          ),
          isFalse,
        );
        expect(
          UpdateCheckerService.isTrustedExternalUiUrl('https://evil.example/x'),
          isFalse,
        );
        expect(
          UpdateCheckerService.isTrustedExternalUiUrl('javascript:alert(1)'),
          isFalse,
        );

        final okBody = await UpdateCheckerService.readBoundedUtf8Body(
          Stream.fromIterable([
            [123, 34, 111, 107, 34, 58, 116, 114, 117, 101, 125], // {"ok":true}
          ]),
          maxBytes: 64,
        );
        expect(okBody, '{"ok":true}');

        await expectLater(
          UpdateCheckerService.readBoundedUtf8Body(
            Stream.fromIterable([List<int>.filled(100, 65)]),
            maxBytes: 64,
          ),
          throwsA(isA<FormatException>()),
        );
      },
    );

    test(
      'P3-2: release.yml enforces main-only trigger, split least-privilege jobs, SHA-pinned actions, secret shredding, and SHA256SUMS',
      () {
        final workflow =
            File('.github/workflows/release.yml').readAsStringSync();
        expect(workflow, isNot(contains("'v*'")));
        expect(workflow, contains('permissions: {}'));
        expect(workflow, contains('build_and_verify:'));
        expect(workflow, contains('publish_release:'));
        expect(workflow, contains('persist-credentials: false'));
        expect(
          workflow,
          contains('rm -f android/app/release-keystore.jks android/key.properties'),
        );
        expect(workflow, contains('sha256sum *.apk > SHA256SUMS.txt'));
        expect(workflow, contains('sha256sum -c SHA256SUMS.txt'));

        final usesLines = workflow
            .split('\n')
            .map((l) => l.trim())
            .where((l) => l.startsWith('uses:'))
            .toList();
        expect(usesLines, isNotEmpty);
        final pinnedShaRe = RegExp(r'^uses:\s+[\w\-./]+@[0-9a-f]{40}\b');
        for (final line in usesLines) {
          expect(
            pinnedShaRe.hasMatch(line),
            isTrue,
            reason: 'Action must be pinned to a 40-char commit SHA: $line',
          );
        }
      },
    );

    test(
      'P3-3: .gitignore excludes secret key/plist/adminsdk files and has no stray tilde entries',
      () {
        final lines = File('.gitignore')
            .readAsLinesSync()
            .map((l) => l.trim())
            .toList();
        expect(lines, contains('*.p12'));
        expect(lines, contains('*.pfx'));
        expect(lines, contains('*.pem'));
        expect(lines, contains('*.key'));
        expect(lines, contains('ios/Runner/GoogleService-Info.plist'));
        expect(lines, contains('*firebase-adminsdk*.json'));
        expect(lines, contains('threat-model/'));
        expect(lines, contains('/~/'));
        expect(lines, isNot(contains('~')));
      },
    );
  });
}
