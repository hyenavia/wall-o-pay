/// Definisi skema tabel database lokal Drift (SQLite) beserta tipe enum pendukung.
/// Seluruh tabel menggunakan [SyncColumns] agar siap disinkronkan dua arah dengan Cloud Firestore.
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

/// Jenis transaksi keuangan: pemasukan (`income`), pengeluaran (`expense`), atau pindah dana (`transfer`).
enum TxType { income, expense, transfer }

/// Frekuensi pengulangan untuk jadwal transaksi berulang (`RecurringRules`).
enum RecurFrequency { daily, weekly, monthly }

/// Klasifikasi sifat pengeluaran: kebutuhan pokok (`need`) atau keinginan (`want`).
enum NeedWant { need, want }

/// Peran dana pada dompet atau transaksi: arus kas harian (`cashflow`) atau tabungan/dana darurat (`savings`).
enum FundRole { cashflow, savings }

/// Arah pencatatan utang-piutang: dipinjamkan ke orang lain (`lent`/piutang) atau meminjam dari orang (`borrowed`/utang).
enum DebtDirection { lent, borrowed }

/// Jenis aset/tujuan cicilan pada tabel `Installments`.
enum InstallmentKind { house, vehicle, electronics, paylater, other }

/// Periode pembayaran cicilan pada tabel `Installments`.
enum InstallmentPeriod { weekly, monthly }

/// Menghitung tanggal jatuh tempo angsuran ke-[index] (0-based) dengan jangkar hari dari [first].
DateTime installmentDueDate(DateTime first, InstallmentPeriod period, int index) {
  if (period == InstallmentPeriod.weekly) {
    return DateTime(first.year, first.month, first.day + 7 * index);
  }
  final totalMonths = (first.year * 12 + (first.month - 1)) + index;
  final targetYear = totalMonths ~/ 12;
  final targetMonth = (totalMonths % 12) + 1;
  final maxDay = DateTime(targetYear, targetMonth + 1, 0).day;
  final clampedDay = first.day < maxDay ? first.day : maxDay;
  return DateTime(targetYear, targetMonth, clampedDay);
}

/// ID kategori pengeluaran default berdasarkan jenis cicilan.
String defaultCategoryIdForInstallmentKind(InstallmentKind kind) => switch (kind) {
  InstallmentKind.house => 'cat-exp-housing',
  InstallmentKind.vehicle => 'cat-exp-transport',
  InstallmentKind.electronics => 'cat-exp-shopping',
  InstallmentKind.paylater || InstallmentKind.other => 'cat-exp-other',
};

/// ID unik (UUID) supaya aman disinkronkan antar perangkat nanti.
String newId() => const Uuid().v4();

/// Kolom bersama untuk semua tabel (siap sinkronisasi cloud).
mixin SyncColumns on Table {
  TextColumn get id => text().clientDefault(() => newId())();
  DateTimeColumn get createdAt => dateTime().clientDefault(() => DateTime.now())();
  DateTimeColumn get updatedAt => dateTime().clientDefault(() => DateTime.now())();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

/// Tabel kategori transaksi (Makanan, Transportasi, Gaji, Transfer, dll.).
class Categories extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get type => textEnum<TxType>()();
  TextColumn get icon => text().withDefault(const Constant('more'))();
  IntColumn get colorValue => integer().withDefault(const Constant(0xFF607D8B))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tabel akun/dompet penyimpanan uang (Bank Konvensional, Bank Digital, E-Wallet, atau Tunai).
@DataClassName('Wallet')
class Wallets extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get type => text().withDefault(const Constant('bank'))(); // 'bank', 'digital', 'ewallet', 'cash'
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();
  TextColumn get icon => text().withDefault(const Constant('account_balance'))();
  IntColumn get colorValue => integer().withDefault(const Constant(0xFF1E4238))();
  TextColumn get fundRole => textEnum<FundRole>().withDefault(const Constant('cashflow'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tabel catatan transaksi utama (pemasukan, pengeluaran, maupun transfer antar dompet).
@TableIndex(name: 'tx_date_idx', columns: {#date, #deletedAt})
@TableIndex(name: 'tx_category_idx', columns: {#categoryId, #deletedAt})
@TableIndex(name: 'tx_wallet_idx', columns: {#walletId, #deletedAt})
@TableIndex(name: 'tx_to_wallet_idx', columns: {#toWalletId, #deletedAt})
@DataClassName('TransactionEntry')
class Transactions extends Table with SyncColumns {
  IntColumn get amount => integer()();
  TextColumn get type => textEnum<TxType>()();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime()();
  @ReferenceName('walletTransactions')
  TextColumn get walletId => text().nullable().references(Wallets, #id)();
  @ReferenceName('incomingTransfers')
  TextColumn get toWalletId => text().nullable().references(Wallets, #id)();
  TextColumn get receiptPath => text().nullable()();
  TextColumn get needWant => textEnum<NeedWant>().nullable()();
  TextColumn get fundRole => textEnum<FundRole>().withDefault(const Constant('cashflow'))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tabel batas anggaran spesifik per kategori pada satu periode (`monthKey`).
@TableIndex(name: 'budgets_month_idx', columns: {#monthKey, #deletedAt})
class Budgets extends Table with SyncColumns {
  TextColumn get categoryId => text().references(Categories, #id)();
  IntColumn get amount => integer()();

  /// Format yyyy-MM, contoh: 2026-10.
  TextColumn get monthKey => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tabel target tabungan impian (`SavingsGoals`) beserta progres dana yang sudah terkumpul.
class SavingsGoals extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 80)();
  IntColumn get targetAmount => integer()();
  IntColumn get currentAmount => integer().withDefault(const Constant(0))();
  DateTimeColumn get targetDate => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Tabel jadwal transaksi berulang otomatis (uang saku rutin, sewa kos, langganan bulanan).
@DataClassName('RecurringRule')
class RecurringRules extends Table with SyncColumns {
  TextColumn get title => text().withLength(min: 1, max: 100)();
  IntColumn get amount => integer()();
  TextColumn get type => textEnum<TxType>()();
  TextColumn get categoryId => text().references(Categories, #id)();
  @ReferenceName('recurringSourceWallets')
  TextColumn get walletId => text().nullable().references(Wallets, #id)();
  @ReferenceName('recurringDestWallets')
  TextColumn get toWalletId => text().nullable().references(Wallets, #id)();
  TextColumn get frequency => textEnum<RecurFrequency>()();
  IntColumn get dayOfWeek => integer().nullable()();
  IntColumn get dayOfMonth => integer().nullable()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get nextDueDate => dateTime()();
  DateTimeColumn get lastGeneratedDate => dateTime().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}


/// Utang-piutang dan patungan.
class Debts extends Table with SyncColumns {
  TextColumn get person => text().withLength(min: 1, max: 60)();
  TextColumn get direction => textEnum<DebtDirection>()();
  IntColumn get amount => integer()();
  IntColumn get paidAmount => integer().withDefault(const Constant(0))();
  TextColumn get note => text().withDefault(const Constant(''))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get date => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Riwayat cicilan / pembayaran utang-piutang secara terperinci per transaksi.
@TableIndex(name: 'debt_payments_debt_idx', columns: {#debtId, #deletedAt})
@DataClassName('DebtPayment')
class DebtPayments extends Table with SyncColumns {
  TextColumn get debtId => text()();
  IntColumn get amount => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get walletId => text().nullable()();
  TextColumn get transactionId => text().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Antrean transaksi berulang yang menunggu konfirmasi pengguna sebelum dicatat resmi.
@TableIndex(name: 'pending_tx_rule_idx', columns: {#recurringRuleId, #deletedAt})
@DataClassName('PendingTransaction')
class PendingTransactions extends Table with SyncColumns {
  TextColumn get recurringRuleId => text().nullable()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  IntColumn get amount => integer()();
  TextColumn get type => textEnum<TxType>()();
  TextColumn get categoryId => text()();
  TextColumn get walletId => text().nullable()();
  TextColumn get toWalletId => text().nullable()();
  DateTimeColumn get dueDate => dateTime()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Template transaksi favorit untuk input sekali ketuk.
@DataClassName('TxTemplate')
class TxTemplates extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 40)();
  TextColumn get type => textEnum<TxType>()();
  IntColumn get amount => integer()();
  TextColumn get categoryId => text()();
  TextColumn get walletId => text().nullable()();
  TextColumn get needWant => textEnum<NeedWant>().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Jadwal dan progres cicilan berkala (KPR, kendaraan, elektronik, PayLater, dll.).
@DataClassName('Installment')
class Installments extends Table with SyncColumns {
  TextColumn get name => text().withLength(min: 1, max: 80)();
  TextColumn get kind => textEnum<InstallmentKind>()();
  TextColumn get period => textEnum<InstallmentPeriod>()();
  IntColumn get installmentAmount => integer()();
  IntColumn get tenor => integer()();
  IntColumn get paidCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get firstDueDate => dateTime()();
  TextColumn get categoryId => text()();
  TextColumn get walletId => text().nullable()();
  BoolColumn get reminderEnabled => boolean().withDefault(const Constant(true))();
  IntColumn get reminderDaysBefore => integer().withDefault(const Constant(1))();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Riwayat pembayaran angsuran cicilan tertaut dengan transaksi dompet.
@TableIndex(name: 'installment_payments_inst_idx', columns: {#installmentId, #deletedAt})
@DataClassName('InstallmentPayment')
class InstallmentPayments extends Table with SyncColumns {
  TextColumn get installmentId => text()();
  IntColumn get amount => integer()();
  IntColumn get sequence => integer()();
  DateTimeColumn get date => dateTime()();
  TextColumn get walletId => text().nullable()();
  TextColumn get transactionId => text().nullable()();
  TextColumn get note => text().withDefault(const Constant(''))();

  @override
  Set<Column> get primaryKey => {id};
}
