/// Kumpulan aksi fungsional pada halaman Pengaturan ([SettingsActions]), mencakup
/// unggah/pulihkan cloud manual, keluar akun (logout), hapus data lokal, dan hapus akun permanen.
library;

import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../data/auth_service.dart';
import '../../data/budget_rule.dart';
import '../../data/cloud.dart';
import '../../data/cloud_sync.dart';
import '../../data/feature_prefs.dart';
import '../../data/lock.dart';
import '../../data/module_prefs.dart';
import '../../data/notifications.dart';
import '../../data/prefs.dart';
import '../../data/profile.dart';
import '../../data/providers.dart';

/// Handler aksi sinkronisasi cloud, autentikasi, dan penghapusan akun pada halaman Pengaturan.
class SettingsActions {
  SettingsActions._();

  /// Membersihkan seluruh state lokal akun secara terpusat (DB SQLite, profil, anggaran,
  /// preferensi unscoped, notifikasi, kursor sync, dan opsional rahasia PIN lokal).
  /// Fail-closed: error dari [AppDatabase.resetAllData] tidak ditelan agar data akun
  /// sebelumnya tidak pernah bocor ke akun berikutnya.
  static Future<void> clearAccountLocalState(
    WidgetRef ref, {
    String? userUid,
    bool clearPinSecrets = true,
  }) async {
    final db = ref.read(databaseProvider);
    await db.resetAllData();

    if (userUid != null) {
      await ref.read(profileProvider.notifier).clearLocal(userUid);
      await ref.read(budgetRuleProvider.notifier).clearLocal(userUid);
      await ref.read(appPrefsProvider.notifier).clearLocal(userUid);
    }
    await ref.read(profileProvider.notifier).clearLocal(ProfileController.guestId);
    await ref.read(budgetRuleProvider.notifier).clearLocal();
    await ref.read(appPrefsProvider.notifier).clearLocal();
    await ref.read(featurePrefsProvider.notifier).clearLocal();
    await ref.read(modulePrefsProvider.notifier).clearLocal();
    await ref.read(hideBalanceProvider.notifier).clearLocal();

    if (clearPinSecrets) {
      if (userUid != null) {
        await Lock.instance.clearLocal(userUid);
      }
      await Lock.instance.clearLocal('guest');
      await Lock.instance.loadForUser(null);
    }

    try {
      await NotificationService.instance.cancelDailyReminder();
      await NotificationService.instance.cancelAll();
    } catch (e) {
      debugPrint('[SettingsActions] Warning cancelling notifications: $e');
    }

    final prefs = ref.read(sharedPreferencesProvider);
    await NotificationService.clearLocalNotificationState(prefs);
    await prefs.remove('security.privacy_shield');
    final prevSyncUid = prefs.getString('current_sync_user_id');
    if (prevSyncUid != null) {
      await AutoSyncService.clearPullCursor(prefs, prevSyncUid);
    }
    if (userUid != null) {
      await AutoSyncService.clearPullCursor(prefs, userUid);
    }
    await prefs.remove('current_sync_user_id');
    await prefs.remove('onboarding_done_local');
    await prefs.remove(AutoSyncService.pendingDiscardGuestKey);
    await ref.read(skipAuthProvider.notifier).reset();
  }

  static Future<void> handleManualUpload(BuildContext context, WidgetRef ref) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('Sending data to cloud...')),
        duration: const Duration(seconds: 2),
      ),
    );
    try {
      final count = await ref.read(autoSyncServiceProvider).pushAllLocalToCloud();
      if (context.mounted) {
        final colors = context.themeColors;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.cloud_done_rounded,
                  color: colors.isDark ? AppColors.incomeOnDark : Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr(
                      'Successfully sent {count} items to the cloud.',
                      {'count': count},
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: colors.isDark
                ? AppColors.glasshouseGreen
                : colors.income,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Failed to send data: {error}', {'error': e.toString()}),
            ),
            backgroundColor: context.themeColors.expense,
          ),
        );
      }
    }
  }

  static Future<void> handleManualRestore(BuildContext context, WidgetRef ref) async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('Fetching data from cloud...')),
        duration: const Duration(seconds: 2),
      ),
    );
    try {
      final count = await ref.read(autoSyncServiceProvider).pullAllRemoteToLocal();
      if (context.mounted) {
        final colors = context.themeColors;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(
                  Icons.cloud_done_rounded,
                  color: colors.isDark ? AppColors.incomeOnDark : Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.tr(
                      'Successfully restored {count} items from the cloud.',
                      {'count': count},
                    ),
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),
            backgroundColor: colors.isDark
                ? AppColors.glasshouseGreen
                : colors.income,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Failed to fetch data: {error}', {'error': e.toString()}),
            ),
            backgroundColor: context.themeColors.expense,
          ),
        );
      }
    }
  }

  static Future<void> handleTwoWaySync(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(autoSyncServiceProvider).triggerTwoWaySync();
      if (context.mounted) {
        final colors = context.themeColors;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Synced with cloud.'),
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: colors.isDark
                ? AppColors.glasshouseGreen
                : colors.income,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Sync failed: {error}', {'error': e.toString()})),
            backgroundColor: context.themeColors.expense,
          ),
        );
      }
    }
  }

  static Future<void> runAction(
    BuildContext context,
    Future<String> Function() action,
  ) async {
    String message;
    try {
      message = await action();
    } catch (e) {
      message = trG('Failed: {error}', {'error': e});
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String message,
    required String action,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return ok == true;
  }

  static Future<void> signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Log out?')),
        content: Text(context.tr(
          'Your financial data is safely stored in the cloud. You can log back in on this or another device anytime.',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Log out')),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(context.tr('Logging out...')),
                ],
              ),
            ),
          ),
        ),
      );
    }

    try {
      final userUid = ref.read(currentUserProvider)?.uid;
      await ref.read(autoSyncServiceProvider).stopSync();

      // Fail-closed: bersihkan seluruh database, preferensi unscoped, notifikasi, dan PIN lokal
      // sebelum mengakhiri sesi Firebase agar tidak ada data Akun A yang bocor ke Akun B.
      await clearAccountLocalState(ref, userUid: userUid);

      await FirebaseAuth.instance.signOut();

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
      }
    } catch (e) {
      debugPrint('[SettingsPage] Sign out failed: $e');
      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).pop(); // dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: context.themeColors.expense,
            content: Text(context.tr('Log out failed: {error}', {'error': e})),
          ),
        );
      }
    }
  }

  static Future<void> deleteAccount(BuildContext context, WidgetRef ref) async {
    final passwordController = TextEditingController();
    var hasPasswordAuth = false;
    final user = ref.read(currentUserProvider);
    if (user != null) {
      for (final info in user.providerData) {
        if (info.providerId == 'password') hasPasswordAuth = true;
      }
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          context.tr('Delete Account Permanently?'),
          style: TextStyle(color: ctx.themeColors.expense, fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr(
                'Warning: This action is permanent and cannot be undone. Your user account, all transactions, budgets, wallets, and settings will be permanently erased from the cloud and this device.',
              )),
              if (hasPasswordAuth) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: context.tr('Enter Password to Confirm'),
                    hintText: context.tr('Password'),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    prefixIcon: const Icon(Icons.lock_outline),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ctx.themeColors.expense),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Delete Permanently')),
          ),
        ],
      ),
    );

    if (confirmed != true) {
      passwordController.dispose();
      return;
    }

    final password = passwordController.text.trim();
    passwordController.dispose();

    if (hasPasswordAuth && password.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: context.themeColors.expense,
            content: Text(context.tr('Password is required to delete account.')),
          ),
        );
      }
      return;
    }

    final userUid = user?.uid;
    final username = ref.read(usernameProvider);

    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Center(
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(context.tr('Deleting account and wiping data...')),
                ],
              ),
            ),
          ),
        ),
      );
    }

    try {
      await ref.read(autoSyncServiceProvider).stopSync();
      await AuthService().deleteAccount(
        password: password.isNotEmpty ? password : null,
        username: username,
      );

      await clearAccountLocalState(ref, userUid: userUid);
      if (userUid != null) {
        await ref
            .read(sharedPreferencesProvider)
            .remove('onboarding_done_$userUid');
      }

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: context.themeColors.income,
            content: Text(context.tr('Account and all data successfully deleted.')),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      if (userUid != null && FirebaseAuth.instance.currentUser?.uid == userUid) {
        unawaited(ref.read(autoSyncServiceProvider).startSync(userUid));
      }
      if (context.mounted) {
        Navigator.of(context).pop(); // dismiss loading
        final errorMsg = e.code == 'wrong-password' || e.code == 'invalid-credential'
            ? context.tr('Incorrect password. Account was not deleted.')
            : e.message ?? e.code;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: context.themeColors.expense, content: Text(errorMsg)),
        );
      }
    } on AuthFailure catch (e) {
      if (userUid != null && FirebaseAuth.instance.currentUser?.uid == userUid) {
        unawaited(ref.read(autoSyncServiceProvider).startSync(userUid));
      }
      if (context.mounted) {
        Navigator.of(context).pop(); // dismiss loading
        final errorMsg = switch (e.code) {
          'cloud-wipe-failed' => context.tr(
              'Failed to erase cloud data. Your account was not deleted. Please try again.',
            ),
          'requires-recent-login' => context.tr(
              'Password is required to delete account.',
            ),
          _ => context.tr('Failed ({code}).', {'code': e.code}),
        };
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(backgroundColor: context.themeColors.expense, content: Text(errorMsg)),
        );
      }
    } catch (e) {
      if (userUid != null && FirebaseAuth.instance.currentUser?.uid == userUid) {
        unawaited(ref.read(autoSyncServiceProvider).startSync(userUid));
      }
      if (context.mounted) {
        Navigator.of(context).pop(); // dismiss loading
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: context.themeColors.expense,
            content: Text(context.tr('Error: {error}', {'error': e})),
          ),
        );
      }
    }
  }

  static Future<void> exitGuestMode(BuildContext context, WidgetRef ref) async {
    final ok = await confirm(
      context,
      title: context.tr('Exit Guest Mode?'),
      message: context.tr(
        'You will return to the login screen. Your local data stays on this device unless erased.',
      ),
      action: context.tr('Exit Guest Mode'),
    );
    if (!ok) return;
    await ref.read(skipAuthProvider.notifier).reset();
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
    }
  }

  static Future<void> eraseGuestData(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          ctx.tr('Erase Local Guest Data?'),
          style: TextStyle(
            color: ctx.themeColors.expense,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/new_asset/poses/pose_09.png',
              height: 72,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 12),
            Text(ctx.tr(
              'Warning: All local transactions, budgets, wallets, and settings recorded in Guest mode on this device will be permanently erased.',
            )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(ctx.tr('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ctx.themeColors.expense),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(ctx.tr('Erase All Data')),
          ),
        ],
      ),
    );
    if (ok != true) return;

    try {
      await clearAccountLocalState(ref);

      if (context.mounted) {
        Navigator.of(context, rootNavigator: true).popUntil((r) => r.isFirst);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: context.themeColors.income,
            content: Text(context.tr('Local guest data erased.')),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: context.themeColors.expense,
            content: Text(context.tr('Error: {error}', {'error': e})),
          ),
        );
      }
    }
  }
}
