/// Pengelolaan preferensi tampilan dan siklus periode pengguna (tema, bahasa,
/// tipe periode bulanan/mingguan, hari awal minggu, dan tanggal gajian) beserta sinkronisasi cloud.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/format.dart';
import '../core/l10n.dart';
import '../core/period.dart';
import 'feature_prefs.dart';
import 'notifications.dart';
import 'providers.dart';

/// Diisi di main.dart dengan instance SharedPreferences yang sudah dimuat.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider belum di-override'),
);

class AppPrefs {
  const AppPrefs({
    required this.themeMode,
    required this.localeCode,
    this.currencyCode = 'IDR',
    required this.periodType,
    this.firstDayOfWeek = DateTime.monday,
    this.firstDayOfMonth = 1,
  });

  final ThemeMode themeMode;
  final String localeCode; // 'en' (default) atau 'id'
  final String currencyCode; // 'IDR' (default) atau mata uang global
  final PeriodType periodType;
  final int firstDayOfWeek; // 1 (Monday) sampai 7 (Sunday)
  final int firstDayOfMonth; // 1 s.d. 28 (Hari/tanggal gajian)

  AppPrefs copyWith({
    ThemeMode? themeMode,
    String? localeCode,
    String? currencyCode,
    PeriodType? periodType,
    int? firstDayOfWeek,
    int? firstDayOfMonth,
  }) {
    return AppPrefs(
      themeMode: themeMode ?? this.themeMode,
      localeCode: localeCode ?? this.localeCode,
      currencyCode: currencyCode ?? this.currencyCode,
      periodType: periodType ?? this.periodType,
      firstDayOfWeek: firstDayOfWeek ?? this.firstDayOfWeek,
      firstDayOfMonth: firstDayOfMonth ?? this.firstDayOfMonth,
    );
  }
}

/// Pengaturan tampilan dan personalisasi, disimpan di perangkat per-akun dan otomatis tersinkron ke cloud.
class AppPrefsController extends Notifier<AppPrefs> {
  static const _kTheme = 'pref_theme';
  static const _kLocale = 'pref_locale';
  static const _kCurrency = 'pref_currency';
  static const _kPeriod = 'pref_period';
  static const _kFirstDayOfWeek = 'pref_first_day_of_week';
  static const _kFirstDayOfMonth = 'pref_first_day_of_month';
  static const _kUpdated = 'pref_prefs_updated';

  static int sanitizeFirstDayOfWeek(int? value) {
    if (value == null || value < DateTime.monday || value > DateTime.sunday) {
      return DateTime.monday;
    }
    return value;
  }

  static int sanitizeFirstDayOfMonth(int? value) {
    if (value == null || value < 1 || value > 31) {
      return 1;
    }
    return value;
  }

  static int sanitizeReminderHour(int? value, {int fallback = 20}) {
    if (value == null || value < 0 || value > 23) return fallback;
    return value;
  }

  static int sanitizeReminderMinute(int? value, {int fallback = 0}) {
    if (value == null || value < 0 || value > 59) return fallback;
    return value;
  }

  String? _uid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  String _k(String key, [String? uid]) {
    final u = uid ?? _uid();
    return u != null ? '${key}_$u' : key;
  }

  DocumentReference<Map<String, dynamic>>? _doc(String uid) {
    try {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('meta')
          .doc('preferences');
    } catch (_) {
      return null;
    }
  }

  @override
  AppPrefs build() {
    final uid = _uid();
    final p = ref.read(sharedPreferencesProvider);

    final themeStr = p.getString(_k(_kTheme, uid)) ?? p.getString(_kTheme);
    final theme = switch (themeStr) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    final locale = (p.getString(_k(_kLocale, uid)) ?? p.getString(_kLocale)) == 'id' ? 'id' : 'en';
    final currency = AppCurrency.normalize(
      p.getString(_k(_kCurrency, uid)) ?? p.getString(_kCurrency),
    );
    final periodStr = p.getString(_k(_kPeriod, uid)) ?? p.getString(_kPeriod);
    final period = periodStr == 'weekly' ? PeriodType.weekly : PeriodType.monthly;
    final firstDay = sanitizeFirstDayOfWeek(
      p.getInt(_k(_kFirstDayOfWeek, uid)) ?? p.getInt(_kFirstDayOfWeek),
    );
    final firstDayMonth = sanitizeFirstDayOfMonth(
      p.getInt(_k(_kFirstDayOfMonth, uid)) ?? p.getInt(_kFirstDayOfMonth),
    );

    AppLocale.code = locale;
    AppCurrency.code = currency;
    return AppPrefs(
      themeMode: theme,
      localeCode: locale,
      currencyCode: currency,
      periodType: period,
      firstDayOfWeek: firstDay,
      firstDayOfMonth: firstDayMonth,
    );
  }

  /// Muat personalisasi akun tertentu saat login / ganti akun.
  /// Preferensi finansial (mata uang, periode, hari mulai) tidak jatuh balik ke kunci
  /// unscoped milik akun lain agar tidak bocor antar akun pada perangkat yang sama.
  void loadForUser(String? uid) {
    if (uid == null) return;
    final p = ref.read(sharedPreferencesProvider);
    final themeStr = p.getString(_k(_kTheme, uid)) ?? p.getString(_kTheme);
    final theme = switch (themeStr) {
      'light' => ThemeMode.light,
      'system' => ThemeMode.system,
      _ => ThemeMode.dark,
    };
    final locale = (p.getString(_k(_kLocale, uid)) ?? p.getString(_kLocale)) == 'id' ? 'id' : 'en';
    final currency = AppCurrency.normalize(p.getString(_k(_kCurrency, uid)));
    final periodStr = p.getString(_k(_kPeriod, uid));
    final period = periodStr == 'weekly' ? PeriodType.weekly : PeriodType.monthly;
    final firstDay = sanitizeFirstDayOfWeek(p.getInt(_k(_kFirstDayOfWeek, uid)));
    final firstDayMonth = sanitizeFirstDayOfMonth(p.getInt(_k(_kFirstDayOfMonth, uid)));

    AppLocale.code = locale;
    AppCurrency.code = currency;
    state = AppPrefs(
      themeMode: theme,
      localeCode: locale,
      currencyCode: currency,
      periodType: period,
      firstDayOfWeek: firstDay,
      firstDayOfMonth: firstDayMonth,
    );
  }

  /// Bersihkan preferensi finansial/akun lokal saat logout atau wipe data
  /// (tetap mempertahankan tema & bahasa tampilan layar login).
  Future<void> clearLocal([String? uid]) async {
    final p = ref.read(sharedPreferencesProvider);
    final targetUid = uid ?? _uid();
    if (targetUid != null) {
      await p.remove(_k(_kCurrency, targetUid));
      await p.remove(_k(_kPeriod, targetUid));
      await p.remove(_k(_kFirstDayOfWeek, targetUid));
      await p.remove(_k(_kFirstDayOfMonth, targetUid));
      await p.remove(_k(_kUpdated, targetUid));
    }
    await p.remove(_kCurrency);
    await p.remove(_kPeriod);
    await p.remove(_kFirstDayOfWeek);
    await p.remove(_kFirstDayOfMonth);
    await p.remove(_kUpdated);
    final defaultCurrency = AppCurrency.normalize(null);
    AppCurrency.code = defaultCurrency;
    state = state.copyWith(
      currencyCode: defaultCurrency,
      periodType: PeriodType.monthly,
      firstDayOfWeek: DateTime.monday,
      firstDayOfMonth: 1,
    );
  }

  /// Sinkronkan dan pulihkan personalisasi dari Cloud Firestore
  Future<void> restoreFromCloud(String uid) async {
    try {
      final doc = _doc(uid);
      if (doc == null) return;
      final snap = await doc.get().timeout(const Duration(seconds: 15));
      final data = snap.data();
      if (data == null) return;

      await applyRemoteData(data, uid);
    } catch (e) {
      debugPrint('[AppPrefs] Error restoring preferences: $e');
    }
  }

  /// Terapkan data personalisasi dari cloud secara instan (dari get maupun snapshot)
  Future<void> applyRemoteData(Map<String, dynamic> data, String uid) async {
    final p = ref.read(sharedPreferencesProvider);
    final remoteAt = (data['updatedAt'] as num?)?.toInt() ?? 0;
    final localAt = p.getInt(_k(_kUpdated, uid)) ?? 0;

    if (remoteAt >= localAt) {
      final themeStr = data['themeMode'] as String?;
      final theme = switch (themeStr) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
      final locale = (data['localeCode'] as String?) == 'id' ? 'id' : 'en';
      final currency = AppCurrency.normalize(data['currencyCode'] as String?);
      final periodStr = data['periodType'] as String?;
      final period = periodStr == 'weekly' ? PeriodType.weekly : PeriodType.monthly;
      final firstDay = sanitizeFirstDayOfWeek((data['firstDayOfWeek'] as num?)?.toInt());
      final firstDayMonth = sanitizeFirstDayOfMonth((data['firstDayOfMonth'] as num?)?.toInt());

      AppLocale.code = locale;
      AppCurrency.code = currency;
      state = AppPrefs(
        themeMode: theme,
        localeCode: locale,
        currencyCode: currency,
        periodType: period,
        firstDayOfWeek: firstDay,
        firstDayOfMonth: firstDayMonth,
      );

      await p.setString(_k(_kTheme, uid), theme.name);
      await p.setString(_k(_kLocale, uid), locale);
      await p.setString(_k(_kCurrency, uid), currency);
      await p.setString(_k(_kPeriod, uid), period.name);
      await p.setInt(_k(_kFirstDayOfWeek, uid), firstDay);
      await p.setInt(_k(_kFirstDayOfMonth, uid), firstDayMonth);
      await p.setInt(_k(_kUpdated, uid), remoteAt);

      // Terapkan pengaturan fitur & pengingat (FeaturePrefs)
      final rollover = data['rollover'] is bool ? data['rollover'] as bool : null;
      final budgetAlerts = data['budgetAlerts'] is bool ? data['budgetAlerts'] as bool : null;
      final dailyReminder = data['dailyReminder'] is bool ? data['dailyReminder'] as bool : null;
      final recapAlerts = data['recapAlerts'] is bool ? data['recapAlerts'] as bool : null;
      final rawReminderHour = data['reminderHour'] is num ? (data['reminderHour'] as num).toInt() : null;
      final rawReminderMinute = data['reminderMinute'] is num ? (data['reminderMinute'] as num).toInt() : null;
      final reminderHour = rawReminderHour != null ? sanitizeReminderHour(rawReminderHour) : null;
      final reminderMinute = rawReminderMinute != null ? sanitizeReminderMinute(rawReminderMinute) : null;

      ref.read(featurePrefsProvider.notifier).applyRemote(
        rollover: rollover,
        budgetAlerts: budgetAlerts,
        dailyReminder: dailyReminder,
        recapAlerts: recapAlerts,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
      );

      // Jadwalkan notifikasi lokal di perangkat ini jika pengingat harian aktif di cloud
      if (dailyReminder != null) {
        final hour = sanitizeReminderHour(
          reminderHour ?? ref.read(featurePrefsProvider).reminderHour,
        );
        final min = sanitizeReminderMinute(
          reminderMinute ?? ref.read(featurePrefsProvider).reminderMinute,
        );
        await NotificationService.instance.syncReminder(
          enabled: dailyReminder,
          time: TimeOfDay(hour: hour, minute: min),
        );
      }

      // Terapkan sensor privasi saldo
      final hide = data['hideBalance'] is bool ? data['hideBalance'] as bool : null;
      if (hide != null) {
        await ref.read(hideBalanceProvider.notifier).set(hide);
      }

      // Terapkan status onboarding jika sudah pernah diselesaikan
      final onboardingDone = data['onboardingDone'] as bool?;
      if (onboardingDone == true) {
        await p.setBool('onboarding_done_$uid', true);
      }
    }
  }

  /// Unggah personalisasi saat ini ke Cloud Firestore
  Future<void> uploadToCloud(String uid) async {
    try {
      final doc = _doc(uid);
      if (doc == null) return;
      final now = DateTime.now().millisecondsSinceEpoch;
      final p = ref.read(sharedPreferencesProvider);
      final feat = ref.read(featurePrefsProvider);
      final hide = ref.read(hideBalanceProvider);
      final onboardingDone = p.getBool('onboarding_done_$uid') ?? false;

      await doc.set({
        'themeMode': state.themeMode.name,
        'localeCode': state.localeCode,
        'currencyCode': state.currencyCode,
        'periodType': state.periodType.name,
        'firstDayOfWeek': state.firstDayOfWeek,
        'firstDayOfMonth': state.firstDayOfMonth,
        'rollover': feat.rollover,
        'budgetAlerts': feat.budgetAlerts,
        'dailyReminder': feat.dailyReminder,
        'recapAlerts': feat.recapAlerts,
        'reminderHour': feat.reminderHour,
        'reminderMinute': feat.reminderMinute,
        'hideBalance': hide,
        'onboardingDone': onboardingDone,
        'updatedAt': now,
      }, SetOptions(merge: true));

      await p.setInt(_k(_kUpdated, uid), now);
    } catch (e) {
      debugPrint('[AppPrefs] Error uploading preferences: $e');
    }
  }

  /// Ekspor pengaturan fungsional ke dalam Map untuk backup JSON.
  Map<String, dynamic> exportPreferences() {
    final feat = ref.read(featurePrefsProvider);
    final hide = ref.read(hideBalanceProvider);
    return {
      'themeMode': state.themeMode.name,
      'localeCode': state.localeCode,
      'currencyCode': state.currencyCode,
      'periodType': state.periodType.name,
      'firstDayOfWeek': state.firstDayOfWeek,
      'firstDayOfMonth': state.firstDayOfMonth,
      'rollover': feat.rollover,
      'budgetAlerts': feat.budgetAlerts,
      'dailyReminder': feat.dailyReminder,
      'reminderHour': feat.reminderHour,
      'reminderMinute': feat.reminderMinute,
      'hideBalance': hide,
    };
  }

  /// Impor pengaturan fungsional dari file backup JSON (merge aman + validasi rentang nilai).
  Future<void> importPreferences(Map<String, dynamic> data) async {
    final uid = _uid();
    final p = ref.read(sharedPreferencesProvider);

    final theme = data['themeMode'] is String
        ? switch (data['themeMode'] as String) {
            'light' => ThemeMode.light,
            'system' => ThemeMode.system,
            'dark' => ThemeMode.dark,
            _ => state.themeMode,
          }
        : state.themeMode;
    final locale = data['localeCode'] is String
        ? ((data['localeCode'] as String) == 'id' ? 'id' : 'en')
        : state.localeCode;
    final currency = data['currencyCode'] is String
        ? AppCurrency.normalize(data['currencyCode'] as String)
        : state.currencyCode;
    final period = data['periodType'] is String
        ? ((data['periodType'] as String) == 'weekly'
            ? PeriodType.weekly
            : PeriodType.monthly)
        : state.periodType;
    final firstDay = data['firstDayOfWeek'] is num
        ? sanitizeFirstDayOfWeek((data['firstDayOfWeek'] as num).toInt())
        : state.firstDayOfWeek;
    final firstDayMonth = data['firstDayOfMonth'] is num
        ? sanitizeFirstDayOfMonth((data['firstDayOfMonth'] as num).toInt())
        : state.firstDayOfMonth;

    AppLocale.code = locale;
    AppCurrency.code = currency;
    state = AppPrefs(
      themeMode: theme,
      localeCode: locale,
      currencyCode: currency,
      periodType: period,
      firstDayOfWeek: firstDay,
      firstDayOfMonth: firstDayMonth,
    );

    await p.setString(_kTheme, theme.name);
    await p.setString(_kLocale, locale);
    if (uid != null) {
      await p.setString(_k(_kTheme, uid), theme.name);
      await p.setString(_k(_kLocale, uid), locale);
      await p.setString(_k(_kCurrency, uid), currency);
      await p.setString(_k(_kPeriod, uid), period.name);
      await p.setInt(_k(_kFirstDayOfWeek, uid), firstDay);
      await p.setInt(_k(_kFirstDayOfMonth, uid), firstDayMonth);
      final now = DateTime.now().millisecondsSinceEpoch;
      await p.setInt(_k(_kUpdated, uid), now);
    } else {
      await p.setString(_kCurrency, currency);
      await p.setString(_kPeriod, period.name);
      await p.setInt(_kFirstDayOfWeek, firstDay);
      await p.setInt(_kFirstDayOfMonth, firstDayMonth);
    }

    final rollover = data['rollover'] is bool ? data['rollover'] as bool : null;
    final budgetAlerts = data['budgetAlerts'] is bool ? data['budgetAlerts'] as bool : null;
    final dailyReminder = data['dailyReminder'] is bool ? data['dailyReminder'] as bool : null;
    final recapAlerts = data['recapAlerts'] is bool ? data['recapAlerts'] as bool : null;
    final rawHour = data['reminderHour'] is num ? (data['reminderHour'] as num).toInt() : null;
    final rawMinute = data['reminderMinute'] is num ? (data['reminderMinute'] as num).toInt() : null;
    final reminderHour = rawHour != null ? sanitizeReminderHour(rawHour) : null;
    final reminderMinute = rawMinute != null ? sanitizeReminderMinute(rawMinute) : null;

    ref.read(featurePrefsProvider.notifier).applyRemote(
      rollover: rollover,
      budgetAlerts: budgetAlerts,
      dailyReminder: dailyReminder,
      recapAlerts: recapAlerts,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );

    if (dailyReminder != null) {
      final hour = sanitizeReminderHour(
        reminderHour ?? ref.read(featurePrefsProvider).reminderHour,
      );
      final min = sanitizeReminderMinute(
        reminderMinute ?? ref.read(featurePrefsProvider).reminderMinute,
      );
      await NotificationService.instance.syncReminder(
        enabled: dailyReminder,
        time: TimeOfDay(hour: hour, minute: min),
      );
    }

    final hide = data['hideBalance'] is bool ? data['hideBalance'] as bool : null;
    if (hide != null) {
      await ref.read(hideBalanceProvider.notifier).set(hide);
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    final p = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    await p.setString(_kTheme, mode.name);
    if (uid != null) {
      await p.setString(_k(_kTheme, uid), mode.name);
      uploadToCloud(uid);
    }
  }

  Future<void> setLocale(String code) async {
    final value = code == 'id' ? 'id' : 'en';
    AppLocale.code = value;
    state = state.copyWith(localeCode: value);
    final p = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    await p.setString(_kLocale, value);
    if (uid != null) {
      await p.setString(_k(_kLocale, uid), value);
      uploadToCloud(uid);
    }
  }

  Future<void> setCurrency(String code) async {
    final value = AppCurrency.normalize(code);
    AppCurrency.code = value;
    state = state.copyWith(currencyCode: value);
    final p = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    if (uid != null) {
      await p.setString(_k(_kCurrency, uid), value);
      uploadToCloud(uid);
    } else {
      await p.setString(_kCurrency, value);
    }
  }

  Future<void> setPeriodType(PeriodType type) async {
    state = state.copyWith(periodType: type);
    final p = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    if (uid != null) {
      await p.setString(_k(_kPeriod, uid), type.name);
      uploadToCloud(uid);
    } else {
      await p.setString(_kPeriod, type.name);
    }
  }

  Future<void> setFirstDayOfWeek(int day) async {
    final safeDay = sanitizeFirstDayOfWeek(day);
    state = state.copyWith(firstDayOfWeek: safeDay);
    final p = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    if (uid != null) {
      await p.setInt(_k(_kFirstDayOfWeek, uid), safeDay);
      uploadToCloud(uid);
    } else {
      await p.setInt(_kFirstDayOfWeek, safeDay);
    }
  }

  Future<void> setFirstDayOfMonth(int day) async {
    final safeDay = sanitizeFirstDayOfMonth(day);
    state = state.copyWith(firstDayOfMonth: safeDay);
    final p = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    if (uid != null) {
      await p.setInt(_k(_kFirstDayOfMonth, uid), safeDay);
      uploadToCloud(uid);
    } else {
      await p.setInt(_kFirstDayOfMonth, safeDay);
    }
  }
}

final appPrefsProvider =
    NotifierProvider<AppPrefsController, AppPrefs>(AppPrefsController.new);
