/// Pengelolaan aturan anggaran metode 50/30/20 ([BudgetBucket]: Needs, Wants, Savings)
/// maupun alokasi nominal kustom per periode, lengkap dengan sinkronisasi Cloud Firestore.
library;

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n.dart';
import '../core/theme.dart';
import 'app_database.dart';
import 'prefs.dart';
import 'providers.dart';
import 'tables.dart' show TxType;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Tiga pilar utama dalam metode penganggaran emas 50/30/20 (atau kustom nominal).
enum BudgetBucket {
  needs,
  wants,
  savings;

  String label(BuildContext context, [int? customPercentage]) {
    final pct = customPercentage ?? percentage;
    return switch (this) {
      BudgetBucket.needs => '${context.tr('Needs')} ($pct%)',
      BudgetBucket.wants => '${context.tr('Wants')} ($pct%)',
      BudgetBucket.savings => '${context.tr('Savings & Goals')} ($pct%)',
    };
  }

  String shortName(BuildContext context) {
    return switch (this) {
      BudgetBucket.needs => context.tr('Needs'),
      BudgetBucket.wants => context.tr('Wants'),
      BudgetBucket.savings => context.tr('Savings'),
    };
  }

  double get ratio => switch (this) {
        BudgetBucket.needs => 0.50,
        BudgetBucket.wants => 0.30,
        BudgetBucket.savings => 0.20,
      };

  int get percentage => (ratio * 100).round();

  IconData get icon => switch (this) {
        BudgetBucket.needs => Icons.home_work_outlined,
        BudgetBucket.wants => Icons.local_activity_outlined,
        BudgetBucket.savings => Icons.savings_outlined,
      };

  Color get color => switch (this) {
        BudgetBucket.needs => const Color(0xFF38B271), // Vibrant Emerald
        BudgetBucket.wants => const Color(0xFFE8A33D), // Warm Amber
        BudgetBucket.savings => const Color(0xFF5EEAD4), // Glowing Mint Teal
      };

  Color colorIn(BuildContext context) {
    final colors = context.themeColors;
    if (colors.isDark) return color;
    return switch (this) {
      BudgetBucket.needs => colors.income,
      BudgetBucket.wants => colors.warning,
      BudgetBucket.savings => colors.transfer,
    };
  }
}

/// Pemetaan pintar bawaan jika kategori belum pernah dipindahkan oleh pengguna.
BudgetBucket defaultBucketForCategory(String categoryId, String categoryName) {
  final id = categoryId.toLowerCase();
  final name = categoryName.toLowerCase();

  // Kebutuhan (Needs - 50%)
  if (id.contains('food') ||
      name.contains('food') ||
      name.contains('makan') ||
      name.contains('minum') ||
      id.contains('transport') ||
      name.contains('transport') ||
      id.contains('housing') ||
      name.contains('rent') ||
      name.contains('bill') ||
      name.contains('sewa') ||
      name.contains('tagihan') ||
      name.contains('listrik') ||
      name.contains('air') ||
      id.contains('study') ||
      name.contains('educat') ||
      name.contains('kuliah') ||
      name.contains('sekolah') ||
      name.contains('pendidikan') ||
      id.contains('health') ||
      name.contains('health') ||
      name.contains('sehat') ||
      name.contains('obat')) {
    return BudgetBucket.needs;
  }

  // Tabungan & Investasi (Savings - 20%)
  if (id.contains('saving') ||
      name.contains('saving') ||
      name.contains('tabung') ||
      id.contains('invest') ||
      name.contains('invest') ||
      name.contains('darurat') ||
      name.contains('goals') ||
      name.contains('target')) {
    return BudgetBucket.savings;
  }

  // Sisanya masuk ke Keinginan (Wants - 30%): Belanja, Hiburan, Top Up, Game, Hobi, Lainnya
  return BudgetBucket.wants;
}

class BudgetRuleState {
  const BudgetRuleState({
    required this.totalPools,
    required this.categoryBuckets,
    required this.customAllocations,
  });

  /// Map periodKey -> total nominal anggaran
  final Map<String, int> totalPools;

  /// Map categoryId -> kelompok kustom
  final Map<String, BudgetBucket> categoryBuckets;

  /// Map periodKey -> alokasi nominal kustom (needs, wants, savings)
  final Map<String, Map<String, int>> customAllocations;

  BudgetBucket getBucketFor(Category c) {
    return categoryBuckets[c.id] ?? defaultBucketForCategory(c.id, c.name);
  }

  int getTotalBudget(String periodKey) => totalPools[periodKey] ?? 0;

  Map<String, int>? getCustomAllocation(String periodKey) => customAllocations[periodKey];

  bool hasPeriodConfig(String periodKey) =>
      (totalPools[periodKey] ?? 0) > 0 || customAllocations.containsKey(periodKey);

  BudgetRuleState copyWith({
    Map<String, int>? totalPools,
    Map<String, BudgetBucket>? categoryBuckets,
    Map<String, Map<String, int>>? customAllocations,
  }) {
    return BudgetRuleState(
      totalPools: totalPools ?? this.totalPools,
      categoryBuckets: categoryBuckets ?? this.categoryBuckets,
      customAllocations: customAllocations ?? this.customAllocations,
    );
  }
}

class BudgetRuleNotifier extends Notifier<BudgetRuleState> {
  static const _kTotalPools = 'pref_budget_total_pools';
  static const _kCategoryBuckets = 'pref_budget_category_buckets';
  static const _kCustomAllocations = 'pref_budget_custom_allocations';
  static const _kUpdated = 'pref_budget_updated_at';

  String? _uid() {
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  String _key(String base, [String? explicitUid]) {
    final u = explicitUid ?? _uid();
    return u != null ? '${base}_$u' : base;
  }

  @override
  BudgetRuleState build() {
    return _loadFromPrefs(_uid());
  }

  BudgetRuleState _loadFromPrefs(String? uid) {
    final prefs = ref.watch(sharedPreferencesProvider);

    // Muat data total budget pools (coba scoped key dulu, jika kosong coba fallback)
    final poolsRaw = prefs.getString(_key(_kTotalPools, uid)) ??
        (uid != null ? null : prefs.getString(_kTotalPools));
    final pools = <String, int>{};
    if (poolsRaw != null && poolsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(poolsRaw) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          if (entry.value is num) {
            pools[entry.key] = (entry.value as num).toInt();
          }
        }
      } catch (_) {}
    }

    // Muat data kategori kelompok
    final bucketsRaw = prefs.getString(_key(_kCategoryBuckets, uid)) ??
        (uid != null ? null : prefs.getString(_kCategoryBuckets));
    final buckets = <String, BudgetBucket>{};
    if (bucketsRaw != null && bucketsRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(bucketsRaw) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          final bucket = BudgetBucket.values.firstWhere(
            (b) => b.name == entry.value,
            orElse: () => BudgetBucket.wants,
          );
          buckets[entry.key] = bucket;
        }
      } catch (_) {}
    }

    // Muat data alokasi nominal kustom
    final customRaw = prefs.getString(_key(_kCustomAllocations, uid)) ??
        (uid != null ? null : prefs.getString(_kCustomAllocations));
    final customAlloc = <String, Map<String, int>>{};
    if (customRaw != null && customRaw.isNotEmpty) {
      try {
        final decoded = jsonDecode(customRaw) as Map<String, dynamic>;
        for (final entry in decoded.entries) {
          if (entry.value is Map) {
            final inner = <String, int>{};
            for (final sub in (entry.value as Map).entries) {
              if (sub.value is num) {
                inner[sub.key.toString()] = (sub.value as num).toInt();
              }
            }
            customAlloc[entry.key] = inner;
          }
        }
      } catch (_) {}
    }

    return BudgetRuleState(
      totalPools: pools,
      categoryBuckets: buckets,
      customAllocations: customAlloc,
    );
  }

  /// Muat ulang konfigurasi anggaran untuk pengguna tertentu (dipanggil saat ganti akun).
  void loadForUser(String? uid) {
    state = _loadFromPrefs(uid);
  }

  /// Migrasikan konfigurasi anggaran lokal (mode tamu) ke akun pengguna baru.
  Future<void> migrateGuestToUser(String uid) async {
    final prefs = ref.read(sharedPreferencesProvider);
    for (final base in [_kTotalPools, _kCategoryBuckets, _kCustomAllocations]) {
      final guestVal = prefs.getString(base);
      final userKey = '${base}_$uid';
      if (guestVal != null && prefs.getString(userKey) == null) {
        await prefs.setString(userKey, guestVal);
      }
      await prefs.remove(base);
    }
    final guestUpdated = prefs.getInt(_kUpdated);
    final userUpdatedKey = '${_kUpdated}_$uid';
    if (guestUpdated != null && prefs.getInt(userUpdatedKey) == null) {
      await prefs.setInt(userUpdatedKey, guestUpdated);
    }
    await prefs.remove(_kUpdated);
    state = _loadFromPrefs(uid);
  }

  /// Bersihkan data anggaran lokal saat logout (termasuk kunci unscoped agar tidak bocor ke akun lain).
  Future<void> clearLocal([String? uid]) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final effectiveUid = uid ?? _uid();
    if (effectiveUid != null) {
      await prefs.remove('${_kTotalPools}_$effectiveUid');
      await prefs.remove('${_kCategoryBuckets}_$effectiveUid');
      await prefs.remove('${_kCustomAllocations}_$effectiveUid');
      await prefs.remove('${_kUpdated}_$effectiveUid');
    }
    await prefs.remove(_kTotalPools);
    await prefs.remove(_kCategoryBuckets);
    await prefs.remove(_kCustomAllocations);
    await prefs.remove(_kUpdated);
    state = const BudgetRuleState(
      totalPools: {},
      categoryBuckets: {},
      customAllocations: {},
    );
  }

  /// Terapkan data konfigurasi anggaran dari cloud secara langsung (baik dari get maupun snapshot).
  void applyRemoteData(Map<String, dynamic> data, [String? uid]) {
    final effectiveUid = uid ?? _uid();
    final prefs = ref.read(sharedPreferencesProvider);
    final remoteAt = (data['updatedAt'] as num?)?.toInt() ?? 0;
    final localAt = prefs.getInt(_key(_kUpdated, effectiveUid)) ?? 0;

    // Jika data lokal lebih baru daripada remote, jangan timpa perubahan pengguna!
    if (remoteAt < localAt) {
      debugPrint('[BudgetRule] Local data is newer ($localAt > $remoteAt). Skipping remote apply.');
      return;
    }

    final pools = <String, int>{};
    if (data['totalPools'] is Map) {
      for (final e in (data['totalPools'] as Map).entries) {
        if (e.value is num) pools[e.key.toString()] = (e.value as num).toInt();
      }
    }

    final buckets = <String, BudgetBucket>{};
    if (data['categoryBuckets'] is Map) {
      for (final e in (data['categoryBuckets'] as Map).entries) {
        final bucket = BudgetBucket.values.firstWhere(
          (b) => b.name == e.value,
          orElse: () => BudgetBucket.wants,
        );
        buckets[e.key.toString()] = bucket;
      }
    }

    final customAlloc = <String, Map<String, int>>{};
    if (data['customAllocations'] is Map) {
      for (final e in (data['customAllocations'] as Map).entries) {
        if (e.value is Map) {
          final inner = <String, int>{};
          for (final sub in (e.value as Map).entries) {
            if (sub.value is num) inner[sub.key.toString()] = (sub.value as num).toInt();
          }
          customAlloc[e.key.toString()] = inner;
        }
      }
    }

    state = BudgetRuleState(
      totalPools: pools,
      categoryBuckets: buckets,
      customAllocations: customAlloc,
    );

    prefs.setString(_key(_kTotalPools, effectiveUid), jsonEncode(pools));
    prefs.setString(_key(_kCategoryBuckets, effectiveUid), jsonEncode(buckets.map((k, v) => MapEntry(k, v.name))));
    prefs.setString(_key(_kCustomAllocations, effectiveUid), jsonEncode(customAlloc));
    prefs.setInt(_key(_kUpdated, effectiveUid), remoteAt);
  }

  /// Sinkronkan dan pulihkan data anggaran dari Cloud Firestore.
  Future<void> restoreFromCloud(String uid) async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('meta')
          .doc('budgetConfig')
          .get()
          .timeout(const Duration(seconds: 15));

      if (!doc.exists) return;
      final data = doc.data();
      if (data == null) return;

      applyRemoteData(data, uid);
    } catch (e) {
      debugPrint('[BudgetRule] Error restoring from cloud: $e');
    }
  }

  /// Unggah konfigurasi anggaran saat ini ke Cloud Firestore.
  Future<void> uploadToCloud(String uid) async {
    try {
      final now = DateTime.now().millisecondsSinceEpoch;
      final encodableBuckets = state.categoryBuckets.map((k, v) => MapEntry(k, v.name));
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('meta')
          .doc('budgetConfig')
          .set({
        'totalPools': state.totalPools,
        'categoryBuckets': encodableBuckets,
        'customAllocations': state.customAllocations,
        'updatedAt': now,
      });

      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setInt(_key(_kUpdated, uid), now);
    } catch (e) {
      debugPrint('[BudgetRule] Error uploading to cloud: $e');
    }
  }

  /// Ekspor konfigurasi aturan anggaran ke dalam Map untuk backup JSON.
  Map<String, dynamic> exportConfig() {
    return {
      'totalPools': state.totalPools,
      'categoryBuckets': state.categoryBuckets.map((k, v) => MapEntry(k, v.name)),
      'customAllocations': state.customAllocations,
    };
  }

  static const int _maxSafeBudgetAmount = 999999999999;

  /// Impor konfigurasi aturan anggaran dari file backup JSON secara non-destruktif (merge).
  /// Tidak menimpa atau menghapus konfigurasi lokal/cloud yang sudah ada ketika entri backup kosong.
  Future<void> importConfig(Map<String, dynamic> data) async {
    final effectiveUid = _uid();
    final prefs = ref.read(sharedPreferencesProvider);

    final pools = Map<String, int>.from(state.totalPools);
    var mergedAny = false;
    if (data['totalPools'] is Map) {
      for (final e in (data['totalPools'] as Map).entries) {
        if (e.value is num) {
          final val = (e.value as num).toInt();
          if (val >= 0 && val <= _maxSafeBudgetAmount) {
            pools[e.key.toString()] = val;
            mergedAny = true;
          }
        }
      }
    }

    final buckets = Map<String, BudgetBucket>.from(state.categoryBuckets);
    if (data['categoryBuckets'] is Map) {
      for (final e in (data['categoryBuckets'] as Map).entries) {
        if (e.value is! String) continue;
        final matched = BudgetBucket.values.where((b) => b.name == e.value);
        if (matched.isNotEmpty) {
          buckets[e.key.toString()] = matched.first;
          mergedAny = true;
        }
      }
    }

    final customAlloc = <String, Map<String, int>>{
      for (final entry in state.customAllocations.entries)
        entry.key: Map<String, int>.from(entry.value),
    };
    if (data['customAllocations'] is Map) {
      for (final e in (data['customAllocations'] as Map).entries) {
        if (e.value is Map) {
          final inner = Map<String, int>.from(
            customAlloc[e.key.toString()] ?? const {},
          );
          var innerMerged = false;
          for (final sub in (e.value as Map).entries) {
            if (sub.value is num) {
              final val = (sub.value as num).toInt();
              if (val >= 0 && val <= _maxSafeBudgetAmount) {
                inner[sub.key.toString()] = val;
                innerMerged = true;
              }
            }
          }
          if (innerMerged) {
            customAlloc[e.key.toString()] = inner;
            mergedAny = true;
          }
        }
      }
    }

    if (!mergedAny) return;

    state = BudgetRuleState(
      totalPools: pools,
      categoryBuckets: buckets,
      customAllocations: customAlloc,
    );

    final now = DateTime.now().millisecondsSinceEpoch;
    final poolsJson = jsonEncode(pools);
    final bucketsJson = jsonEncode(buckets.map((k, v) => MapEntry(k, v.name)));
    final allocJson = jsonEncode(customAlloc);

    if (effectiveUid != null) {
      await prefs.setString(_key(_kTotalPools, effectiveUid), poolsJson);
      await prefs.setString(_key(_kCategoryBuckets, effectiveUid), bucketsJson);
      await prefs.setString(_key(_kCustomAllocations, effectiveUid), allocJson);
      await prefs.setInt(_key(_kUpdated, effectiveUid), now);
      uploadToCloud(effectiveUid);
    } else {
      await prefs.setString(_kTotalPools, poolsJson);
      await prefs.setString(_kCategoryBuckets, bucketsJson);
      await prefs.setString(_kCustomAllocations, allocJson);
      await prefs.setInt(_kUpdated, now);
    }
  }

  /// Salin total pool dan alokasi kustom dari [sourcePeriodKey] ke [targetPeriodKey].
  Future<bool> copyFromPeriod(
    String sourcePeriodKey,
    String targetPeriodKey,
  ) async {
    final sourceTotal = state.totalPools[sourcePeriodKey] ?? 0;
    final sourceCustom = state.customAllocations[sourcePeriodKey];
    if (sourceTotal <= 0 && sourceCustom == null) {
      return false;
    }

    final updated = Map<String, int>.from(state.totalPools);
    final updatedCustom = Map<String, Map<String, int>>.from(state.customAllocations);

    updated[targetPeriodKey] = sourceTotal;
    if (sourceCustom != null) {
      updatedCustom[targetPeriodKey] = Map<String, int>.from(sourceCustom);
    } else {
      updatedCustom.remove(targetPeriodKey);
    }

    state = state.copyWith(totalPools: updated, customAllocations: updatedCustom);

    final prefs = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    final now = DateTime.now().millisecondsSinceEpoch;
    await prefs.setString(_key(_kTotalPools, uid), jsonEncode(updated));
    await prefs.setString(_key(_kCustomAllocations, uid), jsonEncode(updatedCustom));
    await prefs.setInt(_key(_kUpdated, uid), now);

    if (uid != null) {
      uploadToCloud(uid);
    }
    return true;
  }

  Future<void> setTotalBudget(String periodKey, int amount) async {
    final updated = Map<String, int>.from(state.totalPools);
    final updatedCustom = Map<String, Map<String, int>>.from(state.customAllocations);

    if (amount <= 0) {
      updated[periodKey] = 0;
      updatedCustom.remove(periodKey);
    } else {
      updated[periodKey] = amount;
      updatedCustom.remove(periodKey);
    }
    state = state.copyWith(totalPools: updated, customAllocations: updatedCustom);

    final prefs = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    final now = DateTime.now().millisecondsSinceEpoch;
    await prefs.setString(_key(_kTotalPools, uid), jsonEncode(updated));
    await prefs.setString(_key(_kCustomAllocations, uid), jsonEncode(updatedCustom));
    await prefs.setInt(_key(_kUpdated, uid), now);

    if (uid != null) {
      uploadToCloud(uid);
    }
  }

  Future<void> setCustomAllocations(
    String periodKey, {
    required int total,
    required int needs,
    required int wants,
    required int savings,
  }) async {
    final updated = Map<String, int>.from(state.totalPools);
    final updatedCustom = Map<String, Map<String, int>>.from(state.customAllocations);

    updated[periodKey] = total;
    updatedCustom[periodKey] = {
      'needs': needs,
      'wants': wants,
      'savings': savings,
    };

    state = state.copyWith(totalPools: updated, customAllocations: updatedCustom);

    final prefs = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    final now = DateTime.now().millisecondsSinceEpoch;
    await prefs.setString(_key(_kTotalPools, uid), jsonEncode(updated));
    await prefs.setString(_key(_kCustomAllocations, uid), jsonEncode(updatedCustom));
    await prefs.setInt(_key(_kUpdated, uid), now);

    if (uid != null) {
      uploadToCloud(uid);
    }
  }

  Future<void> setCategoryBucket(String categoryId, BudgetBucket bucket) async {
    final updated = Map<String, BudgetBucket>.from(state.categoryBuckets);
    updated[categoryId] = bucket;
    state = state.copyWith(categoryBuckets: updated);

    final prefs = ref.read(sharedPreferencesProvider);
    final uid = _uid();
    final now = DateTime.now().millisecondsSinceEpoch;
    final encodable = updated.map((k, v) => MapEntry(k, v.name));
    await prefs.setString(_key(_kCategoryBuckets, uid), jsonEncode(encodable));
    await prefs.setInt(_key(_kUpdated, uid), now);

    if (uid != null) {
      uploadToCloud(uid);
    }
  }
}

final budgetRuleProvider =
    NotifierProvider<BudgetRuleNotifier, BudgetRuleState>(BudgetRuleNotifier.new);

/// Nominal total pool anggaran untuk periode yang sedang dipilih.
final currentTotalBudgetPoolProvider = Provider<int>((ref) {
  final period = ref.watch(selectedPeriodProvider);
  final rule = ref.watch(budgetRuleProvider);
  return rule.getTotalBudget(period.key);
});

/// Data kalkulasi lengkap 50/30/20 (atau alokasi nominal kustom) untuk periode aktif.
class Budget503020Breakdown {
  const Budget503020Breakdown({
    required this.totalBudget,
    required this.needsBudget,
    required this.wantsBudget,
    required this.savingsBudget,
    required this.needsSpent,
    required this.wantsSpent,
    required this.savingsSpent,
    required this.totalSpent,
    required this.needsCategories,
    required this.wantsCategories,
    required this.savingsCategories,
    required this.isCustom,
  });

  final int totalBudget;

  final int needsBudget;
  final int wantsBudget;
  final int savingsBudget;

  final int needsSpent;
  final int wantsSpent;
  final int savingsSpent;
  final int totalSpent;

  final List<Category> needsCategories;
  final List<Category> wantsCategories;
  final List<Category> savingsCategories;

  final bool isCustom;

  double get overallRatio => totalBudget == 0 ? 0.0 : totalSpent / totalBudget;
  double get needsRatio => needsBudget == 0 ? 0.0 : needsSpent / needsBudget;
  double get wantsRatio => wantsBudget == 0 ? 0.0 : wantsSpent / wantsBudget;
  double get savingsRatio => savingsBudget == 0 ? 0.0 : savingsSpent / savingsBudget;

  int get needsPercentage =>
      totalBudget > 0 ? (needsBudget / totalBudget * 100).round() : 50;
  int get wantsPercentage =>
      totalBudget > 0 ? (wantsBudget / totalBudget * 100).round() : 30;
  int get savingsPercentage =>
      totalBudget > 0 ? (savingsBudget / totalBudget * 100).round() : 20;
}

final budget503020BreakdownProvider = Provider<Budget503020Breakdown>((ref) {
  final period = ref.watch(selectedPeriodProvider);
  final rule = ref.watch(budgetRuleProvider);
  final catsAsync = ref.watch(categoriesProvider);
  final spent = ref.watch(spentByCategoryProvider);

  final totalPool = rule.getTotalBudget(period.key);
  final custom = rule.getCustomAllocation(period.key);

  final needsCats = <Category>[];
  final wantsCats = <Category>[];
  final savingsCats = <Category>[];

  var needsSpent = 0;
  var wantsSpent = 0;
  var savingsSpent = 0;

  final allCats = catsAsync.maybeWhen(
    data: (list) => list.where((c) => c.type == TxType.expense).toList(),
    orElse: () => const <Category>[],
  );

  for (final c in allCats) {
    final bucket = rule.getBucketFor(c);
    final catSpent = spent[c.id] ?? 0;
    switch (bucket) {
      case BudgetBucket.needs:
        needsCats.add(c);
        needsSpent += catSpent;
        break;
      case BudgetBucket.wants:
        wantsCats.add(c);
        wantsSpent += catSpent;
        break;
      case BudgetBucket.savings:
        savingsCats.add(c);
        savingsSpent += catSpent;
        break;
    }
  }

  // Hitung alokasi (apakah kustom atau standar 50/30/20)
  int needsBudget;
  int wantsBudget;
  int savingsBudget;
  final bool isCustom = custom != null;

  if (custom != null) {
    needsBudget = custom['needs'] ?? (totalPool * 0.50).round();
    wantsBudget = custom['wants'] ?? (totalPool * 0.30).round();
    savingsBudget = custom['savings'] ?? (totalPool * 0.20).round();
  } else {
    needsBudget = (totalPool * 0.50).round();
    wantsBudget = (totalPool * 0.30).round();
    savingsBudget = totalPool > 0 ? (totalPool - needsBudget - wantsBudget) : 0;
  }

  final effectiveTotal = needsBudget + wantsBudget + savingsBudget;
  final totalSpent = needsSpent + wantsSpent + savingsSpent;

  return Budget503020Breakdown(
    totalBudget: effectiveTotal > 0 ? effectiveTotal : totalPool,
    needsBudget: needsBudget,
    wantsBudget: wantsBudget,
    savingsBudget: savingsBudget,
    needsSpent: needsSpent,
    wantsSpent: wantsSpent,
    savingsSpent: savingsSpent,
    totalSpent: totalSpent,
    needsCategories: needsCats,
    wantsCategories: wantsCats,
    savingsCategories: savingsCats,
    isCustom: isCustom,
  );
});
