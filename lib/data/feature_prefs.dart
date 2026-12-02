/// Pengelolaan preferensi fitur anggaran & pengingat (rollover sisa anggaran,
/// peringatan anggaran 80%/100%, serta jadwal pengingat harian).
library;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

/// Pengaturan fitur tambahan: rollover anggaran, peringatan, dan pengingat harian.
class FeaturePrefs {
  const FeaturePrefs({
    required this.rollover,
    required this.budgetAlerts,
    required this.dailyReminder,
    this.recapAlerts = false,
    required this.reminderHour,
    required this.reminderMinute,
  });

  final bool rollover;
  final bool budgetAlerts;
  final bool dailyReminder;
  final bool recapAlerts;
  final int reminderHour;
  final int reminderMinute;

  TimeOfDay get reminderTime => TimeOfDay(hour: reminderHour, minute: reminderMinute);

  FeaturePrefs copyWith({
    bool? rollover,
    bool? budgetAlerts,
    bool? dailyReminder,
    bool? recapAlerts,
    int? reminderHour,
    int? reminderMinute,
  }) {
    return FeaturePrefs(
      rollover: rollover ?? this.rollover,
      budgetAlerts: budgetAlerts ?? this.budgetAlerts,
      dailyReminder: dailyReminder ?? this.dailyReminder,
      recapAlerts: recapAlerts ?? this.recapAlerts,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
    );
  }
}

class FeaturePrefsController extends Notifier<FeaturePrefs> {
  static const _kRollover = 'pref_rollover';
  static const _kAlerts = 'pref_budget_alerts';
  static const _kReminder = 'pref_daily_reminder';
  static const _kRecapAlerts = 'pref_recap_alerts';
  static const _kHour = 'pref_reminder_hour';
  static const _kMinute = 'pref_reminder_minute';

  @override
  FeaturePrefs build() {
    final p = ref.read(sharedPreferencesProvider);
    return FeaturePrefs(
      rollover: p.getBool(_kRollover) ?? false,
      budgetAlerts: p.getBool(_kAlerts) ?? false,
      dailyReminder: p.getBool(_kReminder) ?? false,
      recapAlerts: p.getBool(_kRecapAlerts) ?? false,
      reminderHour: AppPrefsController.sanitizeReminderHour(p.getInt(_kHour)),
      reminderMinute: AppPrefsController.sanitizeReminderMinute(p.getInt(_kMinute)),
    );
  }

  void _syncToCloud() {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        ref.read(appPrefsProvider.notifier).uploadToCloud(uid);
      }
    } catch (_) {}
  }

  void applyRemote({
    bool? rollover,
    bool? budgetAlerts,
    bool? dailyReminder,
    bool? recapAlerts,
    int? reminderHour,
    int? reminderMinute,
  }) {
    final safeHour = reminderHour != null
        ? AppPrefsController.sanitizeReminderHour(reminderHour)
        : null;
    final safeMinute = reminderMinute != null
        ? AppPrefsController.sanitizeReminderMinute(reminderMinute)
        : null;
    state = state.copyWith(
      rollover: rollover,
      budgetAlerts: budgetAlerts,
      dailyReminder: dailyReminder,
      recapAlerts: recapAlerts,
      reminderHour: safeHour,
      reminderMinute: safeMinute,
    );
    final p = ref.read(sharedPreferencesProvider);
    if (rollover != null) p.setBool(_kRollover, rollover);
    if (budgetAlerts != null) p.setBool(_kAlerts, budgetAlerts);
    if (dailyReminder != null) p.setBool(_kReminder, dailyReminder);
    if (recapAlerts != null) p.setBool(_kRecapAlerts, recapAlerts);
    if (safeHour != null) p.setInt(_kHour, safeHour);
    if (safeMinute != null) p.setInt(_kMinute, safeMinute);
  }

  Future<void> setRollover(bool v) async {
    state = state.copyWith(rollover: v);
    await ref.read(sharedPreferencesProvider).setBool(_kRollover, v);
    _syncToCloud();
  }

  Future<void> setBudgetAlerts(bool v) async {
    state = state.copyWith(budgetAlerts: v);
    await ref.read(sharedPreferencesProvider).setBool(_kAlerts, v);
    _syncToCloud();
  }

  Future<void> setDailyReminder(bool v) async {
    state = state.copyWith(dailyReminder: v);
    await ref.read(sharedPreferencesProvider).setBool(_kReminder, v);
    _syncToCloud();
  }

  Future<void> setRecapAlerts(bool v) async {
    state = state.copyWith(recapAlerts: v);
    await ref.read(sharedPreferencesProvider).setBool(_kRecapAlerts, v);
    _syncToCloud();
  }

  Future<void> setReminderTime(TimeOfDay t) async {
    state = state.copyWith(reminderHour: t.hour, reminderMinute: t.minute);
    final p = ref.read(sharedPreferencesProvider);
    await p.setInt(_kHour, t.hour);
    await p.setInt(_kMinute, t.minute);
    _syncToCloud();
  }

  /// Reset preferensi fitur lokal saat logout / ganti akun agar tidak bocor antar akun.
  Future<void> clearLocal() async {
    final p = ref.read(sharedPreferencesProvider);
    await p.remove(_kRollover);
    await p.remove(_kAlerts);
    await p.remove(_kReminder);
    await p.remove(_kRecapAlerts);
    await p.remove(_kHour);
    await p.remove(_kMinute);
    state = const FeaturePrefs(
      rollover: false,
      budgetAlerts: false,
      dailyReminder: false,
      recapAlerts: false,
      reminderHour: 20,
      reminderMinute: 0,
    );
  }
}

final featurePrefsProvider =
    NotifierProvider<FeaturePrefsController, FeaturePrefs>(FeaturePrefsController.new);
