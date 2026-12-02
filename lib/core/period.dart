/// Model dan perhitungan rentang periode keuangan ([PeriodType.monthly] atau [PeriodType.weekly]),
/// termasuk dukungan tanggal gajian kustom (`firstDayOfMonth`) dan hari awal minggu (`firstDayOfWeek`).
library;

import 'package:intl/intl.dart';

import 'l10n.dart';

/// Jenis siklus periode pengelolaan keuangan: bulanan atau mingguan.
enum PeriodType { monthly, weekly }

int _daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day)
    .difference(DateTime.utc(a.year, a.month, a.day))
    .inDays;

String _two(int n) => n.toString().padLeft(2, '0');

/// Satu periode pengelolaan keuangan: satu bulan kalender atau satu minggu
/// (bisa dimulai dari Senin, Rabu, dll sesuai preferensi pengguna).
class Period {
  const Period(this.type, this.start);

  final PeriodType type;
  final DateTime start;

  factory Period.containing(
    PeriodType type,
    DateTime d, {
    int firstDayOfWeek = DateTime.monday,
    int firstDayOfMonth = 1,
  }) {
    final safeFirstDayOfMonth = firstDayOfMonth.clamp(1, 31).toInt();
    final safeFirstDayOfWeek = firstDayOfWeek.clamp(1, 7).toInt();
    if (type == PeriodType.monthly) {
      if (safeFirstDayOfMonth <= 1) {
        return Period(type, DateTime(d.year, d.month, 1));
      }
      if (d.day >= safeFirstDayOfMonth) {
        return Period(type, DateTime(d.year, d.month, safeFirstDayOfMonth));
      } else {
        return Period(type, DateTime(d.year, d.month - 1, safeFirstDayOfMonth));
      }
    }
    final diff = ((d.weekday - safeFirstDayOfWeek) % 7 + 7) % 7;
    return Period(type, DateTime(d.year, d.month, d.day - diff));
  }

  /// Batas akhir (tidak termasuk).
  DateTime get end => type == PeriodType.monthly
      ? DateTime(start.year, start.month + 1, start.day)
      : DateTime(start.year, start.month, start.day + 7);

  /// Menggeser periode maju atau mundur sebanyak [n] bulan/minggu.
  Period shift(int n) => type == PeriodType.monthly
      ? Period(type, DateTime(start.year, start.month + n, start.day))
      : Period(type, DateTime(start.year, start.month, start.day + 7 * n));

  /// Memeriksa apakah tanggal [d] berada di dalam rentang periode ini.
  bool contains(DateTime d) => !d.isBefore(start) && d.isBefore(end);

  /// Bernilai `true` jika hari ini berada di dalam periode ini.
  bool get isCurrent => contains(DateTime.now());

  /// Sisa hari termasuk hari ini (bermakna untuk periode yang sedang berjalan).
  int get daysLeft => _daysBetween(DateTime.now(), end);

  /// Kunci untuk menyimpan anggaran: 2026-10 (bulanan standar) atau 2026-10-25 (gajian kustom) atau W2026-10-26 (mingguan).
  String get key => type == PeriodType.monthly
      ? (start.day == 1
          ? '${start.year}-${_two(start.month)}'
          : '${start.year}-${_two(start.month)}-${_two(start.day)}')
      : 'W${start.year}-${_two(start.month)}-${_two(start.day)}';

  String label() {
    final loc = AppLocale.code;
    if (type == PeriodType.monthly) {
      if (start.day == 1) {
        return DateFormat('MMMM yyyy', loc).format(start);
      }
      final last = DateTime(end.year, end.month, end.day - 1);
      final from = start.year == last.year
          ? DateFormat('d MMM', loc).format(start)
          : DateFormat('d MMM yyyy', loc).format(start);
      return '$from – ${DateFormat('d MMM yyyy', loc).format(last)}';
    }
    final last = DateTime(end.year, end.month, end.day - 1);
    final from = start.year == last.year
        ? DateFormat('d MMM', loc).format(start)
        : DateFormat('d MMM yyyy', loc).format(start);
    return '$from – ${DateFormat('d MMM yyyy', loc).format(last)}';
  }

  String shortLabel() => type == PeriodType.monthly
      ? (start.day == 1
          ? DateFormat('MMM', AppLocale.code).format(start)
          : DateFormat('d MMM', AppLocale.code).format(start))
      : DateFormat('d MMM', AppLocale.code).format(start);
}
