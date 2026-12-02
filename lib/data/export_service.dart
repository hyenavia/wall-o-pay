/// Layanan ekspor riwayat transaksi ke format CSV (kompatibel Excel) serta ekspor/impor
/// berkas cadangan penuh berformat JSON melalui menu bagikan (Share) sistem.
library;

import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../core/l10n.dart';
import 'app_database.dart';
import 'tables.dart' show NeedWant, TxType;

/// Key SharedPreferences untuk mencatat waktu backup JSON manual terakhir.
const kLastJsonBackupMsKey = 'last_json_backup_ms';

/// Key SharedPreferences untuk menyembunyikan sementara banner pengingat backup Mode Tamu.
const kGuestBackupNudgeDismissedAtMsKey = 'guest_backup_nudge_dismissed_ms';

/// Ekspor transaksi ke CSV dan backup seluruh data ke JSON, lalu dibagikan
/// lewat menu share bawaan HP (simpan ke Drive, kirim ke WhatsApp, dll.).
class ExportService {
  ExportService(this._db);

  final AppDatabase _db;

  String _stamp() => DateFormat('yyyyMMdd_HHmm').format(DateTime.now());

  /// Menentukan apakah pengguna Mode Tamu perlu diingatkan untuk membuat backup JSON lokal.
  static bool shouldShowGuestBackupNudge({
    required bool isGuest,
    required int txCount,
    required int? lastBackupMs,
    int? dismissedAtMs,
    required DateTime now,
    int minTxCount = 10,
    int staleDays = 14,
  }) {
    if (!isGuest || txCount < minTxCount) return false;
    final cutoffMs =
        now.subtract(Duration(days: staleDays)).millisecondsSinceEpoch;
    if (dismissedAtMs != null && dismissedAtMs > cutoffMs) {
      return false;
    }
    if (lastBackupMs == null || lastBackupMs <= 0) return true;
    return lastBackupMs <= cutoffMs;
  }

  /// Menyaring transaksi berdasarkan rentang tanggal inklusif ([range]) dan/atau [walletId].
  static List<TransactionEntry> filterTransactionsForExport({
    required List<TransactionEntry> rows,
    DateTimeRange? range,
    String? walletId,
  }) {
    final DateTime? start = range == null
        ? null
        : DateTime(range.start.year, range.start.month, range.start.day);
    final DateTime? endExclusive = range == null
        ? null
        : DateTime(range.end.year, range.end.month, range.end.day + 1);

    return rows.where((t) {
      if (start != null && t.date.isBefore(start)) return false;
      if (endExclusive != null && !t.date.isBefore(endExclusive)) return false;
      if (walletId != null &&
          t.walletId != walletId &&
          t.toWalletId != walletId) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Membentuk konten string CSV ber-BOM UTF-8 dengan kolom lengkap dan filter opsional.
  static String buildCsvContent({
    required List<TransactionEntry> rows,
    required Map<String, Category> categories,
    required Map<String, Wallet> wallets,
    DateTimeRange? range,
    String? walletId,
  }) {
    final filtered = filterTransactionsForExport(
      rows: rows,
      range: range,
      walletId: walletId,
    );
    final df = DateFormat('yyyy-MM-dd');
    final buf = StringBuffer('\uFEFF'); // BOM agar Excel membaca UTF-8
    buf.writeln('Date,Type,Category,Wallet,ToWallet,NeedWant,Amount,Note');

    for (final t in filtered) {
      final typeLabel = switch (t.type) {
        TxType.income => 'Income',
        TxType.transfer => 'Transfer',
        TxType.expense => 'Expense',
      };
      final catName = categories[t.categoryId]?.name ?? '';
      final walletName = wallets[t.walletId ?? 'wallet-main']?.name ?? '';
      final toWalletName =
          t.toWalletId != null ? (wallets[t.toWalletId!]?.name ?? '') : '';
      final needWantLabel = switch (t.needWant) {
        NeedWant.need => 'Need',
        NeedWant.want => 'Want',
        null => '',
      };

      buf.writeln([
        df.format(t.date),
        typeLabel,
        _csvEscape(catName),
        _csvEscape(walletName),
        _csvEscape(toWalletName),
        needWantLabel,
        t.amount,
        _csvEscape(t.note),
      ].join(','));
    }
    return buf.toString();
  }

  /// Mengekspor transaksi ke file CSV dan mengembalikan jumlah baris transaksi yang diekspor.
  Future<int> shareCsv({
    DateTimeRange? range,
    String? walletId,
  }) async {
    final catMap = {for (final c in await _db.allCategories()) c.id: c};
    final walletMap = {for (final w in await _db.watchWallets().first) w.id: w};
    final allRows = await _db.allActiveTransactions();
    final filtered = filterTransactionsForExport(
      rows: allRows,
      range: range,
      walletId: walletId,
    );
    final content = buildCsvContent(
      rows: filtered,
      categories: catMap,
      wallets: walletMap,
    );
    await _share('wall_o_pay_transactions_${_stamp()}.csv', content);
    return filtered.length;
  }

  Future<void> shareBackup({
    Map<String, dynamic>? preferences,
    Map<String, dynamic>? budgetConfig,
  }) async {
    final data = await _db.exportBackup(
      preferences: preferences,
      budgetConfig: budgetConfig,
    );
    final json = const JsonEncoder.withIndent('  ').convert(data);
    await _share('wall_o_pay_backup_${_stamp()}.json', json);
  }

  /// Batas ukuran berkas backup JSON (20 MB) untuk mencegah exhaustion memori.
  static const int maxBackupFileBytes = 20 * 1024 * 1024;
  static const int _maxSafeBudgetAmount = 999999999999;

  static const Set<String> _knownTableKeys = {
    'categories',
    'wallets',
    'transactions',
    'budgets',
    'savingsGoals',
    'recurringRules',
    'debts',
    'debtPayments',
    'pendingTransactions',
    'txTemplates',
    'installments',
    'installmentPayments',
  };

  /// Memvalidasi struktur & batas nilai payload backup JSON SEBELUM menulis ke SQLite
  /// atau SharedPreferences agar impor bersifat atomik (tidak ada commit parsial saat gagal).
  static void validateBackupData(Map<String, dynamic> data) {
    if (data['app'] != 'wall_o_pay') {
      throw const FormatException("This is not a Wall o' Pay backup file.");
    }

    for (final key in _knownTableKeys) {
      if (data.containsKey(key) && data[key] != null && data[key] is! List) {
        throw const FormatException("This is not a Wall o' Pay backup file.");
      }
    }

    if (data.containsKey('preferences') && data['preferences'] != null) {
      final rawPrefs = data['preferences'];
      if (rawPrefs is! Map<String, dynamic>) {
        throw const FormatException('Backup file contains invalid preferences.');
      }
      for (final strKey in const ['themeMode', 'localeCode', 'currencyCode', 'periodType']) {
        final v = rawPrefs[strKey];
        if (v != null && v is! String) {
          throw const FormatException('Backup file contains invalid preferences.');
        }
      }
      for (final boolKey in const [
        'rollover',
        'budgetAlerts',
        'dailyReminder',
        'recapAlerts',
        'hideBalance',
      ]) {
        final v = rawPrefs[boolKey];
        if (v != null && v is! bool) {
          throw const FormatException('Backup file contains invalid preferences.');
        }
      }
      final firstDayOfWeek = rawPrefs['firstDayOfWeek'];
      if (firstDayOfWeek != null &&
          (firstDayOfWeek is! int ||
              firstDayOfWeek < DateTime.monday ||
              firstDayOfWeek > DateTime.sunday)) {
        throw const FormatException('Backup file contains invalid preferences.');
      }
      final firstDayOfMonth = rawPrefs['firstDayOfMonth'];
      if (firstDayOfMonth != null &&
          (firstDayOfMonth is! int ||
              firstDayOfMonth < 1 ||
              firstDayOfMonth > 31)) {
        throw const FormatException('Backup file contains invalid preferences.');
      }
      final reminderHour = rawPrefs['reminderHour'];
      if (reminderHour != null &&
          (reminderHour is! int || reminderHour < 0 || reminderHour > 23)) {
        throw const FormatException('Backup file contains invalid preferences.');
      }
      final reminderMinute = rawPrefs['reminderMinute'];
      if (reminderMinute != null &&
          (reminderMinute is! int || reminderMinute < 0 || reminderMinute > 59)) {
        throw const FormatException('Backup file contains invalid preferences.');
      }
    }

    if (data.containsKey('budgetConfig') && data['budgetConfig'] != null) {
      final rawBudget = data['budgetConfig'];
      if (rawBudget is! Map<String, dynamic>) {
        throw const FormatException(
          'Backup file contains invalid budget configuration.',
        );
      }
      final totalPools = rawBudget['totalPools'];
      if (totalPools != null) {
        if (totalPools is! Map) {
          throw const FormatException(
            'Backup file contains invalid budget configuration.',
          );
        }
        for (final v in totalPools.values) {
          if (v is! num || v < 0 || v > _maxSafeBudgetAmount) {
            throw const FormatException(
              'Backup file contains invalid budget configuration.',
            );
          }
        }
      }
      final categoryBuckets = rawBudget['categoryBuckets'];
      if (categoryBuckets != null) {
        if (categoryBuckets is! Map) {
          throw const FormatException(
            'Backup file contains invalid budget configuration.',
          );
        }
        for (final v in categoryBuckets.values) {
          if (v is! String) {
            throw const FormatException(
              'Backup file contains invalid budget configuration.',
            );
          }
        }
      }
      final customAlloc = rawBudget['customAllocations'];
      if (customAlloc != null) {
        if (customAlloc is! Map) {
          throw const FormatException(
            'Backup file contains invalid budget configuration.',
          );
        }
        for (final entry in customAlloc.values) {
          if (entry is! Map) {
            throw const FormatException(
              'Backup file contains invalid budget configuration.',
            );
          }
          for (final v in entry.values) {
            if (v is! num || v < 0 || v > _maxSafeBudgetAmount) {
              throw const FormatException(
                'Backup file contains invalid budget configuration.',
              );
            }
          }
        }
      }
    }
  }

  /// Memvalidasi dan mengimpor payload backup JSON secara atomik (validasi seluruh bagian
  /// terlebih dahulu sebelum menulis ke SQLite maupun SharedPreferences).
  @visibleForTesting
  Future<String> importBackupMap(
    Map<String, dynamic> data, {
    Future<void> Function(Map<String, dynamic> preferences)? onImportPreferences,
    Future<void> Function(Map<String, dynamic> budgetConfig)? onImportBudgetConfig,
  }) async {
    try {
      validateBackupData(data);
      final n = await _db.importBackup(data);
      var configImported = false;
      if (data['preferences'] is Map<String, dynamic>) {
        await onImportPreferences?.call(
          data['preferences'] as Map<String, dynamic>,
        );
        configImported = true;
      }
      if (data['budgetConfig'] is Map<String, dynamic>) {
        await onImportBudgetConfig?.call(
          data['budgetConfig'] as Map<String, dynamic>,
        );
        configImported = true;
      }
      if (n == 0 && !configImported) {
        return trG('Backup file read. Nothing new to add.');
      }
      if (n == 0 && configImported) {
        return trG('Settings and budget configuration imported.');
      }
      return n == 1
          ? trG('Imported 1 item from the backup file.')
          : trG('Imported {n} items from the backup file.', {'n': n});
    } on FormatException catch (e) {
      return trG('Import failed: {error}', {'error': trG(e.message)});
    } catch (_) {
      return trG('Import failed: {error}', {
        'error': trG("This is not a Wall o' Pay backup file."),
      });
    }
  }

  /// Pilih file backup JSON dari penyimpanan, lalu gabungkan ke data lokal.
  /// Mengembalikan pesan hasil untuk ditampilkan ke pengguna.
  Future<String> importBackupFile({
    Future<void> Function(Map<String, dynamic> preferences)? onImportPreferences,
    Future<void> Function(Map<String, dynamic> budgetConfig)? onImportBudgetConfig,
  }) async {
    final file = await openFile();
    if (file == null) return trG('Import cancelled.');
    try {
      final length = await file.length();
      if (length > maxBackupFileBytes) {
        return trG('Import failed: {error}', {
          'error': trG('Backup file is too large.'),
        });
      }
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! Map<String, dynamic>) {
        return trG('Import failed: {error}', {
          'error': trG("This is not a Wall o' Pay backup file."),
        });
      }
      return await importBackupMap(
        decoded,
        onImportPreferences: onImportPreferences,
        onImportBudgetConfig: onImportBudgetConfig,
      );
    } on FormatException catch (e) {
      return trG('Import failed: {error}', {'error': trG(e.message)});
    } catch (_) {
      return trG('Import failed: {error}', {
        'error': trG("This is not a Wall o' Pay backup file."),
      });
    }
  }

  static final RegExp _csvFormulaTriggerRe = RegExp(r'^[\=\+\-\@\t\r]');
  static final RegExp _csvLeadingControlRe =
      RegExp(r'^[\x00-\x08\x0B\x0C\x0E-\x1F]+');

  static String _csvEscape(String s) {
    final stripped = s.replaceFirst(_csvLeadingControlRe, '');
    final dangerous = _csvFormulaTriggerRe.hasMatch(s) ||
        _csvFormulaTriggerRe.hasMatch(s.trimLeft()) ||
        _csvFormulaTriggerRe.hasMatch(stripped) ||
        _csvFormulaTriggerRe.hasMatch(stripped.trimLeft());
    final sanitized = dangerous ? "'$stripped" : stripped;
    return '"${sanitized.replaceAll('"', '""')}"';
  }

  Future<void> _share(String fileName, String content) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(content);
    try {
      await SharePlus.instance.share(
        ShareParams(files: [XFile(file.path)], subject: fileName),
      );
    } finally {
      try {
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
  }
}
