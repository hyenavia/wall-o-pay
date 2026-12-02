/// Pengelolaan preferensi modul fitur aplikasi yang dapat diaktifkan atau dinonaktifkan oleh pengguna.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'prefs.dart';

/// Preferensi modul aplikasi yang dapat diaktifkan atau dinonaktifkan oleh pengguna.
class ModulePrefs {
  const ModulePrefs({
    this.goals = true,
    this.debts = true,
    this.installments = true,
    this.recurring = true,
    this.transfer = true,
    this.budget = true,
  });

  final bool goals;
  final bool debts;
  final bool installments;
  final bool recurring;
  final bool transfer;
  final bool budget;

  bool isEnabled(String key) {
    switch (key) {
      case 'goals':
        return goals;
      case 'debts':
        return debts;
      case 'installments':
        return installments;
      case 'recurring':
        return recurring;
      case 'transfer':
        return transfer;
      case 'budget':
        return budget;
      default:
        return true;
    }
  }

  int get activeCount {
    var count = 0;
    if (goals) count++;
    if (debts) count++;
    if (installments) count++;
    if (recurring) count++;
    if (transfer) count++;
    if (budget) count++;
    return count;
  }

  ModulePrefs copyWith({
    bool? goals,
    bool? debts,
    bool? installments,
    bool? recurring,
    bool? transfer,
    bool? budget,
  }) {
    return ModulePrefs(
      goals: goals ?? this.goals,
      debts: debts ?? this.debts,
      installments: installments ?? this.installments,
      recurring: recurring ?? this.recurring,
      transfer: transfer ?? this.transfer,
      budget: budget ?? this.budget,
    );
  }
}

class ModulePrefsController extends Notifier<ModulePrefs> {
  static const _kGoals = 'pref_module_goals';
  static const _kDebts = 'pref_module_debts';
  static const _kInstallments = 'pref_module_installments';
  static const _kRecurring = 'pref_module_recurring';
  static const _kTransfer = 'pref_module_transfer';
  static const _kBudget = 'pref_module_budget';

  @override
  ModulePrefs build() {
    final p = ref.read(sharedPreferencesProvider);
    return ModulePrefs(
      goals: p.getBool(_kGoals) ?? true,
      debts: p.getBool(_kDebts) ?? true,
      installments: p.getBool(_kInstallments) ?? true,
      recurring: p.getBool(_kRecurring) ?? true,
      transfer: p.getBool(_kTransfer) ?? true,
      budget: p.getBool(_kBudget) ?? true,
    );
  }

  Future<void> setModule(String key, bool enabled) async {
    final p = ref.read(sharedPreferencesProvider);
    switch (key) {
      case 'goals':
        state = state.copyWith(goals: enabled);
        await p.setBool(_kGoals, enabled);
        break;
      case 'debts':
        state = state.copyWith(debts: enabled);
        await p.setBool(_kDebts, enabled);
        break;
      case 'installments':
        state = state.copyWith(installments: enabled);
        await p.setBool(_kInstallments, enabled);
        break;
      case 'recurring':
        state = state.copyWith(recurring: enabled);
        await p.setBool(_kRecurring, enabled);
        break;
      case 'transfer':
        state = state.copyWith(transfer: enabled);
        await p.setBool(_kTransfer, enabled);
        break;
      case 'budget':
        state = state.copyWith(budget: enabled);
        await p.setBool(_kBudget, enabled);
        break;
    }
  }

  Future<void> setAll({
    required bool goals,
    required bool debts,
    bool? installments,
    required bool recurring,
    required bool transfer,
    required bool budget,
  }) async {
    final nextInstallments = installments ?? state.installments;
    state = ModulePrefs(
      goals: goals,
      debts: debts,
      installments: nextInstallments,
      recurring: recurring,
      transfer: transfer,
      budget: budget,
    );
    final p = ref.read(sharedPreferencesProvider);
    await p.setBool(_kGoals, goals);
    await p.setBool(_kDebts, debts);
    if (installments != null) {
      await p.setBool(_kInstallments, installments);
    }
    await p.setBool(_kRecurring, recurring);
    await p.setBool(_kTransfer, transfer);
    await p.setBool(_kBudget, budget);
  }

  /// Reset preferensi modul lokal ke default saat logout / ganti akun.
  Future<void> clearLocal() async {
    final p = ref.read(sharedPreferencesProvider);
    await p.remove(_kGoals);
    await p.remove(_kDebts);
    await p.remove(_kInstallments);
    await p.remove(_kRecurring);
    await p.remove(_kTransfer);
    await p.remove(_kBudget);
    state = const ModulePrefs();
  }
}

final modulePrefsProvider =
    NotifierProvider<ModulePrefsController, ModulePrefs>(ModulePrefsController.new);

