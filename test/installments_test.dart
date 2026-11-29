import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wall_o_pay/data/app_database.dart';
import 'package:wall_o_pay/data/module_prefs.dart';
import 'package:wall_o_pay/data/notifications.dart';
import 'package:wall_o_pay/data/tables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('id');
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('Installments Schedule & Database Tests', () {
    test('installmentDueDate clamps month-end dates and adds weekly intervals', () {
      final first = DateTime(2026, 1, 31);
      expect(
        installmentDueDate(first, InstallmentPeriod.monthly, 0),
        DateTime(2026, 1, 31),
      );
      expect(
        installmentDueDate(first, InstallmentPeriod.monthly, 1),
        DateTime(2026, 2, 28),
      );
      expect(
        installmentDueDate(first, InstallmentPeriod.monthly, 2),
        DateTime(2026, 3, 31),
      );
      expect(
        installmentDueDate(first, InstallmentPeriod.weekly, 0),
        DateTime(2026, 1, 31),
      );
      expect(
        installmentDueDate(first, InstallmentPeriod.weekly, 1),
        DateTime(2026, 2, 7),
      );
    });

    test('addInstallment and payInstallment create linked expense and stop after tenor', () async {
      final instId = await db.addInstallment(
        name: 'Cicilan Laptop',
        kind: InstallmentKind.electronics,
        period: InstallmentPeriod.monthly,
        installmentAmount: 1500000,
        tenor: 2,
        firstDueDate: DateTime(2026, 11, 10),
        categoryId: defaultCategoryIdForInstallmentKind(InstallmentKind.electronics),
        walletId: 'wallet-digital',
      );

      final p1 = await db.payInstallment(
        installmentId: instId,
        amount: 1500000,
        walletId: 'wallet-digital',
        transactionNote: 'Cicilan Laptop (1/2)',
      );
      expect(p1, isNotNull);

      var list = await db.watchInstallments().first;
      expect(list.single.paidCount, 1);

      var payments = await db.watchInstallmentPayments(instId).first;
      expect(payments.length, 1);
      expect(payments.single.sequence, 1);

      final txs = await db.allActiveTransactions();
      expect(txs.length, 1);
      expect(txs.single.type, TxType.expense);
      expect(txs.single.categoryId, 'cat-exp-shopping');
      expect(txs.single.walletId, 'wallet-digital');
      expect(txs.single.note, 'Cicilan Laptop (1/2)');

      final p2 = await db.payInstallment(
        installmentId: instId,
        amount: 1500000,
        walletId: 'wallet-digital',
        transactionNote: 'Cicilan Laptop (2/2)',
      );
      expect(p2, isNotNull);

      list = await db.watchInstallments().first;
      expect(list.single.paidCount, 2);

      // Extra payment beyond tenor returns null and creates no transaction
      final p3 = await db.payInstallment(
        installmentId: instId,
        amount: 1500000,
        walletId: 'wallet-digital',
        transactionNote: 'Cicilan Laptop (3/2)',
      );
      expect(p3, isNull);
      expect((await db.allActiveTransactions()).length, 2);
    });

    test('deleteInstallmentPayment reverts paidCount and soft-deletes transaction; restore re-applies', () async {
      final instId = await db.addInstallment(
        name: 'KPR BTN',
        kind: InstallmentKind.house,
        period: InstallmentPeriod.monthly,
        installmentAmount: 3000000,
        tenor: 12,
        firstDueDate: DateTime(2026, 11, 1),
        categoryId: 'cat-exp-housing',
      );

      final paymentId = await db.payInstallment(
        installmentId: instId,
        amount: 3000000,
        walletId: 'wallet-main',
        transactionNote: 'KPR BTN (1/12)',
      );
      expect(paymentId, isNotNull);
      expect((await db.watchInstallments().first).single.paidCount, 1);
      expect((await db.allActiveTransactions()).length, 1);

      await db.deleteInstallmentPayment(paymentId!);
      expect((await db.watchInstallments().first).single.paidCount, 0);
      expect(await db.allActiveTransactions(), isEmpty);

      await db.restoreInstallmentPayment(paymentId);
      expect((await db.watchInstallments().first).single.paidCount, 1);
      expect((await db.allActiveTransactions()).length, 1);
    });

    test('addInstallment rejects invalid amount, tenor, and empty name', () async {
      await expectLater(
        () => db.addInstallment(
          name: '   ',
          kind: InstallmentKind.other,
          period: InstallmentPeriod.monthly,
          installmentAmount: 100000,
          tenor: 12,
          firstDueDate: DateTime(2026, 11, 1),
          categoryId: 'cat-exp-other',
        ),
        throwsArgumentError,
      );
      await expectLater(
        () => db.addInstallment(
          name: 'Motor',
          kind: InstallmentKind.vehicle,
          period: InstallmentPeriod.monthly,
          installmentAmount: 0,
          tenor: 12,
          firstDueDate: DateTime(2026, 11, 1),
          categoryId: 'cat-exp-transport',
        ),
        throwsArgumentError,
      );
      await expectLater(
        () => db.addInstallment(
          name: 'Motor',
          kind: InstallmentKind.vehicle,
          period: InstallmentPeriod.monthly,
          installmentAmount: 500000,
          tenor: 0,
          firstDueDate: DateTime(2026, 11, 1),
          categoryId: 'cat-exp-transport',
        ),
        throwsArgumentError,
      );
    });

    test('syncTables installments applyRemote rejects invalid bounds and accepts valid record', () async {
      final syncTable = db.syncTables.firstWhere((t) => t.name == 'installments');
      final now = DateTime.now().toIso8601String();
      final base = <String, dynamic>{
        'id': 'inst-sync-1',
        'createdAt': now,
        'updatedAt': now,
        'deletedAt': null,
        'name': 'Cicilan HP',
        'kind': 'electronics',
        'period': 'monthly',
        'installmentAmount': 500000,
        'tenor': 6,
        'paidCount': 2,
        'firstDueDate': now,
        'categoryId': 'cat-exp-shopping',
        'walletId': 'wallet-main',
        'reminderEnabled': true,
        'reminderDaysBefore': 1,
        'note': '',
      };

      expect(
        await syncTable.applyRemote({...base, 'paidCount': 7}),
        isFalse,
      );
      expect(
        await syncTable.applyRemote({...base, 'installmentAmount': -100}),
        isFalse,
      );
      expect(await syncTable.applyRemote(base), isTrue);
      final loaded = await db.watchInstallments().first;
      expect(loaded.single.id, 'inst-sync-1');
    });

    test('Migration v9 -> v10 creates installments and installment_payments while preserving transactions', () async {
      final tempDir = Directory.systemTemp.createTempSync('wallopay_v10_mig_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });
      final dbFile = File('${tempDir.path}/upgrade_v10.sqlite');

      final firstDb = AppDatabase(NativeDatabase(dbFile));
      await firstDb.addTransaction(
        amount: 99000,
        type: TxType.expense,
        categoryId: 'cat-exp-food',
        date: DateTime(2026, 11, 15),
        note: 'Data v9 aman',
      );
      await firstDb.close();

      final rawDb = AppDatabase(NativeDatabase(dbFile));
      await rawDb.customStatement('DROP TABLE IF EXISTS installment_payments');
      await rawDb.customStatement('DROP TABLE IF EXISTS installments');
      await rawDb.customStatement('PRAGMA user_version = 9');
      await rawDb.close();

      final upgradedDb = AppDatabase(NativeDatabase(dbFile));
      final instCols = await upgradedDb.customSelect("PRAGMA table_info('installments')").get();
      final payCols = await upgradedDb.customSelect("PRAGMA table_info('installment_payments')").get();
      expect(instCols.map((c) => c.read<String>('name')), containsAll(['id', 'kind', 'period', 'tenor', 'paid_count']));
      expect(payCols.map((c) => c.read<String>('name')), containsAll(['id', 'installment_id', 'sequence', 'transaction_id']));

      final preserved = await upgradedDb.allActiveTransactions();
      expect(preserved.length, 1);
      expect(preserved.first.note, 'Data v9 aman');
      await upgradedDb.close();
    });

    test('checkInstallmentDueReminders processes active due installments and prevents daily duplicate', () async {
      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);
      final tomorrow = todayDate.add(const Duration(days: 1));

      final activeId = await db.addInstallment(
        name: 'PayLater',
        kind: InstallmentKind.paylater,
        period: InstallmentPeriod.monthly,
        installmentAmount: 250000,
        tenor: 3,
        firstDueDate: tomorrow,
        categoryId: 'cat-exp-other',
        reminderEnabled: true,
        reminderDaysBefore: 1,
      );

      final paidOffId = await db.addInstallment(
        name: 'Kulkas',
        kind: InstallmentKind.electronics,
        period: InstallmentPeriod.monthly,
        installmentAmount: 400000,
        tenor: 1,
        paidCount: 1,
        firstDueDate: todayDate,
        categoryId: 'cat-exp-shopping',
        reminderEnabled: true,
        reminderDaysBefore: 1,
      );

      await checkInstallmentDueReminders(db);

      final prefs = await SharedPreferences.getInstance();
      final activeKey =
          'notified_installment_${activeId}_${todayDate.year}_${todayDate.month}_${todayDate.day}';
      final paidOffKey =
          'notified_installment_${paidOffId}_${todayDate.year}_${todayDate.month}_${todayDate.day}';

      expect(prefs.getBool(activeKey), isTrue);
      expect(prefs.getBool(paidOffKey), isNull);

      await checkInstallmentDueReminders(db);
      expect(prefs.getBool(activeKey), isTrue);
    });

    test('ModulePrefs enables installments by default', () {
      const prefs = ModulePrefs();
      expect(prefs.isEnabled('installments'), isTrue);
    });
  });
}
