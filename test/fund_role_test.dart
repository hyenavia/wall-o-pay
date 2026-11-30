import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wall_o_pay/core/l10n.dart';
import 'package:wall_o_pay/data/app_database.dart';
import 'package:wall_o_pay/data/tables.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FundRole (Cashflow vs Savings / Emergency)', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('persists wallet fundRole and updates it cleanly', () async {
      await db.addWallet(
        name: 'Emergency Fund',
        type: 'digital',
        initialBalance: 5000000,
        fundRole: FundRole.savings,
      );

      final wallets = await db.getAllWallets();
      final emergency = wallets.firstWhere((w) => w.name == 'Emergency Fund');
      expect(emergency.fundRole, FundRole.savings);

      final mainWallet = wallets.firstWhere((w) => w.id == 'wallet-main');
      expect(mainWallet.fundRole, FundRole.cashflow);

      await db.updateWallet(emergency.id, fundRole: FundRole.cashflow);
      final updated = (await db.getAllWallets()).firstWhere((w) => w.id == emergency.id);
      expect(updated.fundRole, FundRole.cashflow);
    });

    test('persists transaction fundRole independently from wallet', () async {
      final now = DateTime.now();
      final txId = await db.addTransaction(
        amount: 300000,
        type: TxType.expense,
        categoryId: 'cat-exp-housing',
        date: now,
        note: 'WiFi bill from emergency fund',
        walletId: 'wallet-main',
        fundRole: FundRole.savings,
      );

      final txs = await db.watchAllTransactions().first;
      final tx = txs.firstWhere((t) => t.id == txId);
      expect(tx.fundRole, FundRole.savings);

      await db.updateTransaction(
        txId,
        amount: 300000,
        type: TxType.expense,
        categoryId: 'cat-exp-housing',
        date: now,
        note: 'WiFi bill from emergency fund',
        walletId: 'wallet-main',
        fundRole: FundRole.cashflow,
      );

      final updatedTxs = await db.watchAllTransactions().first;
      expect(updatedTxs.firstWhere((t) => t.id == txId).fundRole, FundRole.cashflow);
    });

    test('syncTables applyRemote defaults missing fundRole to cashflow and preserves savings', () async {
      final walletSync = db.syncTables.firstWhere((t) => t.name == 'wallets');
      final txSync = db.syncTables.firstWhere((t) => t.name == 'transactions');

      final nowIso = DateTime.now().toIso8601String();

      final legacyWalletApplied = await walletSync.applyRemote({
        'id': 'wallet-legacy',
        'createdAt': nowIso,
        'updatedAt': nowIso,
        'deletedAt': null,
        'name': 'Legacy Bank',
        'type': 'bank',
        'initialBalance': 100000,
        'icon': 'account_balance',
        'colorValue': 0xFF1E4238,
      });
      expect(legacyWalletApplied, isTrue);

      final savingsWalletApplied = await walletSync.applyRemote({
        'id': 'wallet-sav',
        'createdAt': nowIso,
        'updatedAt': nowIso,
        'deletedAt': null,
        'name': 'Emergency Vault',
        'type': 'digital',
        'initialBalance': 2000000,
        'icon': 'smartphone',
        'colorValue': 0xFF00897B,
        'fundRole': 'savings',
      });
      expect(savingsWalletApplied, isTrue);

      final wallets = await db.getAllWallets();
      expect(wallets.firstWhere((w) => w.id == 'wallet-legacy').fundRole, FundRole.cashflow);
      expect(wallets.firstWhere((w) => w.id == 'wallet-sav').fundRole, FundRole.savings);

      final legacyTxApplied = await txSync.applyRemote({
        'id': 'tx-legacy',
        'createdAt': nowIso,
        'updatedAt': nowIso,
        'deletedAt': null,
        'amount': 50000,
        'type': 'expense',
        'categoryId': 'cat-exp-food',
        'note': 'Lunch',
        'date': nowIso,
        'walletId': 'wallet-legacy',
        'toWalletId': null,
        'receiptPath': null,
        'needWant': null,
      });
      expect(legacyTxApplied, isTrue);

      final txs = await db.watchAllTransactions().first;
      expect(txs.firstWhere((t) => t.id == 'tx-legacy').fundRole, FundRole.cashflow);
    });

    test('localization keys exist for en and id', () {
      AppLocale.code = 'en';
      expect(trG('Account Role'), 'Account Role');
      expect(trG('Savings / Emergency'), 'Savings / Emergency');
      expect(trG('Fund Mark'), 'Fund Mark');

      AppLocale.code = 'id';
      expect(trG('Account Role'), 'Peran Akun');
      expect(trG('Savings / Emergency'), 'Tabungan / Dana Darurat');
      expect(trG('Fund Mark'), 'Pos Dana');
    });
  });
}
