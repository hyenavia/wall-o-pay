/// Kumpulan provider Riverpod utama untuk mengakses database lokal, periode aktif,
/// status sensor saldo, kategori, transaksi, serta perhitungan saldo dompet secara reaktif.
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/period.dart';
import 'app_database.dart';
import 'prefs.dart';
import 'recurring_service.dart';
import 'tables.dart';

/// Provider singleton untuk koneksi database SQLite lokal ([AppDatabase]).
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Tanggal acuan periode yang sedang dilihat. Kembali ke hari ini saat
/// pengguna mengganti mode bulanan/mingguan.
class SelectedAnchor extends Notifier<DateTime> {
  @override
  DateTime build() {
    ref.watch(appPrefsProvider.select((p) => p.periodType));
    return DateTime.now();
  }

  void step(int n) {
    final prefs = ref.read(appPrefsProvider);
    state = Period.containing(
      prefs.periodType,
      state,
      firstDayOfWeek: prefs.firstDayOfWeek,
      firstDayOfMonth: prefs.firstDayOfMonth,
    ).shift(n).start;
  }
}

final selectedAnchorProvider = NotifierProvider<SelectedAnchor, DateTime>(
  SelectedAnchor.new,
);

/// Periode yang sedang dilihat (satu bulan atau satu minggu).
final selectedPeriodProvider = Provider<Period>((ref) {
  final type = ref.watch(appPrefsProvider.select((p) => p.periodType));
  final firstDay = ref.watch(appPrefsProvider.select((p) => p.firstDayOfWeek));
  final firstDayMonth = ref.watch(
    appPrefsProvider.select((p) => p.firstDayOfMonth),
  );
  final anchor = ref.watch(selectedAnchorProvider);
  return Period.containing(
    type,
    anchor,
    firstDayOfWeek: firstDay,
    firstDayOfMonth: firstDayMonth,
  );
});

/// Status sensor saldo (sembunyikan/tampilkan nominal di seluruh aplikasi).
class HideBalanceNotifier extends Notifier<bool> {
  static const _kKey = 'pref_hide_balance';

  void _syncToCloud() {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        ref.read(appPrefsProvider.notifier).uploadToCloud(uid);
      }
    } catch (_) {}
  }

  @override
  bool build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return prefs.getBool(_kKey) ?? false;
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kKey, next);
    _syncToCloud();
  }

  Future<void> set(bool value) async {
    state = value;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kKey, value);
    _syncToCloud();
  }

  /// Reset status sensor saldo lokal saat logout / ganti akun tanpa memicu unggah ke cloud.
  Future<void> clearLocal() async {
    state = false;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_kKey);
  }
}

final hideBalanceProvider = NotifierProvider<HideBalanceNotifier, bool>(
  HideBalanceNotifier.new,
);

/// Tab aktif di navigasi bawah (0 Home, 1 Transactions, 2 Budget, 3 Goals).
class TabIndex extends Notifier<int> {
  @override
  int build() => 0;

  void set(int index) => state = index;
}

final tabIndexProvider = NotifierProvider<TabIndex, int>(TabIndex.new);

/// Kategori aktif (untuk pilihan di form dan daftar kategori).
final categoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(databaseProvider).watchCategories();
});

final allCategoriesProvider = StreamProvider<List<Category>>((ref) {
  return ref.watch(databaseProvider).watchAllCategories();
});

final transactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  final period = ref.watch(selectedPeriodProvider);
  return ref
      .watch(databaseProvider)
      .watchTransactionsBetween(period.start, period.end);
});

/// Transaksi periode sebelumnya (untuk perbandingan periode di tab Insight).
final previousPeriodTransactionsProvider =
    StreamProvider<List<TransactionEntry>>((ref) {
      final period = ref.watch(selectedPeriodProvider).shift(-1);
      return ref
          .watch(databaseProvider)
          .watchTransactionsBetween(period.start, period.end);
    });

/// Transaksi 6 periode terakhir (berakhir di periode terpilih), untuk grafik tren.
final trendTransactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  final period = ref.watch(selectedPeriodProvider);
  return ref
      .watch(databaseProvider)
      .watchTransactionsBetween(period.shift(-5).start, period.end);
});

final budgetsProvider = StreamProvider<List<Budget>>((ref) {
  final period = ref.watch(selectedPeriodProvider);
  return ref.watch(databaseProvider).watchBudgets(period.key);
});

final savingsGoalsProvider = StreamProvider<List<SavingsGoal>>((ref) {
  return ref.watch(databaseProvider).watchSavingsGoals();
});

/// id kategori -> kategori (termasuk yang sudah dihapus, untuk nama dan ikon).
final categoryMapProvider = Provider<Map<String, Category>>((ref) {
  return ref
      .watch(allCategoriesProvider)
      .maybeWhen(
        data: (list) => {for (final c in list) c.id: c},
        orElse: () => const <String, Category>{},
      );
});

/// id kategori -> nominal anggaran periode ini (hanya kategori yang masih aktif).
final budgetByCategoryProvider = Provider<Map<String, int>>((ref) {
  final cats = ref.watch(categoryMapProvider);
  return ref
      .watch(budgetsProvider)
      .maybeWhen(
        data: (list) => {
          for (final b in list)
            if (cats[b.categoryId] != null &&
                cats[b.categoryId]!.deletedAt == null)
              b.categoryId: b.amount,
        },
        orElse: () => const <String, int>{},
      );
});

/// id kategori -> total pengeluaran periode ini.
final spentByCategoryProvider = Provider<Map<String, int>>((ref) {
  return ref
      .watch(transactionsProvider)
      .maybeWhen(
        data: (list) {
          final result = <String, int>{};
          for (final t in list) {
            if (t.type == TxType.expense && t.fundRole == FundRole.cashflow) {
              result[t.categoryId] = (result[t.categoryId] ?? 0) + t.amount;
            }
          }
          return result;
        },
        orElse: () => const <String, int>{},
      );
});

/// Urutan prioritas kategori akun: Commercial Bank -> Digital Bank -> E-Wallet -> Cash.
const _kAccountCategoryOrder = {
  'bank': 0,
  'digital': 1,
  'ewallet': 2,
  'cash': 3,
};

/// Daftar dompet/rekening aktif yang terkelompok secara terstruktur berdasarkan kategori akun.
final walletsProvider = StreamProvider<List<Wallet>>((ref) {
  return ref.watch(databaseProvider).watchWallets().map((list) {
    final sorted = List<Wallet>.from(list);
    sorted.sort((a, b) {
      final orderA = _kAccountCategoryOrder[a.type.toLowerCase()] ?? 99;
      final orderB = _kAccountCategoryOrder[b.type.toLowerCase()] ?? 99;
      if (orderA != orderB) return orderA.compareTo(orderB);
      return a.createdAt.compareTo(b.createdAt);
    });
    return sorted;
  });
});

/// Map id dompet -> Wallet.
final walletMapProvider = Provider<Map<String, Wallet>>((ref) {
  return ref
      .watch(walletsProvider)
      .maybeWhen(
        data: (list) => {for (final w in list) w.id: w},
        orElse: () => const <String, Wallet>{},
      );
});

/// Seluruh transaksi aktif (sepanjang waktu).
final allTransactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  return ref.watch(databaseProvider).watchAllTransactions();
});

/// Selisih arus kas bersih per dompet hasil agregasi langsung di SQLite.
final walletNetFlowsProvider = StreamProvider<Map<String, int>>((ref) {
  return ref.watch(databaseProvider).watchWalletNetFlows();
});

/// Map id dompet -> saldo saat ini (initialBalance + income - expense + transfer_in - transfer_out).
final walletBalancesProvider = Provider<Map<String, int>>((ref) {
  final wallets = ref.watch(walletsProvider).value ?? const [];
  final netFlows =
      ref.watch(walletNetFlowsProvider).value ?? const <String, int>{};

  return <String, int>{
    for (final w in wallets) w.id: w.initialBalance + (netFlows[w.id] ?? 0),
  };
});

/// Total saldo dari seluruh dompet/rekening aktif yang terdaftar di Your Accounts.
final totalCurrentBalanceProvider = Provider<int>((ref) {
  final wallets = ref.watch(walletsProvider).value ?? const [];
  final balances = ref.watch(walletBalancesProvider);
  return wallets.fold<int>(0, (sum, w) => sum + (balances[w.id] ?? 0));
});

/// Total tagihan berulang (expense) aktif + antrean tertunda yang masih jatuh tempo di sisa periode berjalan.
final upcomingRecurringExpenseProvider = Provider<int>((ref) {
  final rules =
      ref.watch(recurringRulesProvider).value ?? const <RecurringRule>[];
  final pendingList =
      ref.watch(_upcomingPendingProvider).value ?? const <PendingTransaction>[];
  final period = ref.watch(selectedPeriodProvider);
  return RecurringService.calculateUpcomingExpense(
    rules,
    period,
    pending: pendingList,
  );
});

final _upcomingPendingProvider = StreamProvider<List<PendingTransaction>>((
  ref,
) {
  return ref.watch(databaseProvider).watchPendingTransactions();
});
