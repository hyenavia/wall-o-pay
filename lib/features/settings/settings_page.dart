/// Halaman Pengaturan utama ([SettingsPage]) yang memuat kartu profil, preferensi periode & bahasa,
/// pengingat notifikasi, keamanan PIN, sinkronisasi cloud, ekspor/impor berkas, dan informasi aplikasi.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_glyphs/phosphor_glyphs.dart';

import '../../core/format.dart';
import '../../core/icons.dart';
import '../../core/l10n.dart';
import '../../core/period.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/budget_rule.dart';
import '../../data/cloud.dart';
import '../../data/cloud_backup.dart';
import '../../data/cloud_sync.dart';
import '../../data/feature_prefs.dart';
import '../../data/module_prefs.dart';
import '../../data/notifications.dart';
import 'app_changelog.dart';
import 'about_sheet.dart';
import 'guest_backup_nudge_banner.dart';
import 'report_dialog.dart';
import '../../data/export_service.dart';
import '../../data/prefs.dart';
import '../../data/profile.dart';
import '../../data/providers.dart';
import '../../data/update_checker.dart';
import '../auth/auth_page.dart';
import '../categories/categories_page.dart';
import '../profile/profile_page.dart';
import '../../data/lock.dart';
import '../security/security_page.dart';
import 'settings_actions.dart';

/// Widget halaman Pengaturan aplikasi.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final muted = colors.textMuted;
    final ready = ref.watch(firebaseReadyProvider);
    final user = ref.watch(currentUserProvider);
    final backup = ref.watch(cloudBackupProvider);
    final sync = ref.watch(syncStateProvider);
    final isSyncing = backup.working || sync.status == SyncStatus.syncing;
    final prefs = ref.watch(appPrefsProvider);
    final prefsCtl = ref.read(appPrefsProvider.notifier);
    final features = ref.watch(featurePrefsProvider);
    final featuresCtl = ref.read(featurePrefsProvider.notifier);
    final modules = ref.watch(modulePrefsProvider);
    final name = ref.watch(displayNameProvider);
    final username = ref.watch(usernameProvider);
    final canUseCloud = ready && user != null && !isSyncing;
    final updateInfo = ref.watch(availableUpdateProvider);

    final lastSyncTime = sync.lastSynced ?? backup.lastBackup;
    final lastText = lastSyncTime == null
        ? context.tr('No cloud backup yet.')
        : context.tr('Last backup {date}', {'date': dateTimeLabel(lastSyncTime)});

    Widget iconBadge(IconData icon, Color color, {PhosphorDuotoneIconData? duotoneIcon}) {
      final resolved = duotoneIcon ?? phosphorForIcon(icon);
      return Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: 0.35),
            width: 0.8,
          ),
        ),
        child: Center(
          child: resolved != null
              ? AppDuotoneIcon(resolved, color: color, size: 21)
              : Icon(icon, color: color, size: 20),
        ),
      );
    }

    return Scaffold(
      appBar: secondaryAppBar(context, title: Text(context.tr('Settings'))),
      body: AmbientGlassCanvas(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 48),
          children: [
            StaggeredFadeSlide(
              child: _GlasshouseProfileCard(
                name: name,
                username: username,
                email: user?.email,
                isGuest: user == null,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
                ),
              ),
            ),
          SectionHeader(title: context.tr('Preferences')),
          StaggeredFadeSlide(
            delay: const Duration(milliseconds: 70),
            child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Budget period'),
                    style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  context.tr('Choose how you manage money: by month or by week.'),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                const SizedBox(height: 10),
                const SizedBox(width: double.infinity, child: PeriodTypeToggle()),
                if (prefs.periodType == PeriodType.monthly) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.tr('Monthly Start Day'), style: theme.textTheme.labelMedium),
                            Text(
                              context.tr('Day of the month to start monthly period (e.g. Payday on 25th)'),
                              style: theme.textTheme.bodySmall?.copyWith(color: muted),
                            ),
                          ],
                        ),
                      ),
                      DropdownButton<int>(
                        value: prefs.firstDayOfMonth,
                        underline: const SizedBox(),
                        borderRadius: BorderRadius.circular(12),
                        items: [
                          for (int d = 1; d <= 28; d++)
                            DropdownMenuItem(
                              value: d,
                              child: Text(
                                d == 25
                                    ? context.tr('Day {day} (Payday)', {'day': d})
                                    : context.tr('Day {day}', {'day': d}),
                              ),
                            ),
                        ],
                        onChanged: (val) {
                          if (val != null) prefsCtl.setFirstDayOfMonth(val);
                        },
                      ),
                    ],
                  ),
                ] else if (prefs.periodType == PeriodType.weekly) ...[
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.tr('Weekly Start Day'), style: theme.textTheme.labelMedium),
                            Text(
                              context.tr('Week starts on {day}', {
                                'day': _getDayName(context, prefs.firstDayOfWeek),
                              }),
                              style: theme.textTheme.bodySmall?.copyWith(color: muted),
                            ),
                          ],
                        ),
                      ),
                      DropdownButton<int>(
                        value: prefs.firstDayOfWeek,
                        underline: const SizedBox(),
                        borderRadius: BorderRadius.circular(12),
                        items: [
                          DropdownMenuItem(value: DateTime.monday, child: Text(context.tr('Monday'))),
                          DropdownMenuItem(value: DateTime.tuesday, child: Text(context.tr('Tuesday'))),
                          DropdownMenuItem(value: DateTime.wednesday, child: Text(context.tr('Wednesday'))),
                          DropdownMenuItem(value: DateTime.thursday, child: Text(context.tr('Thursday'))),
                          DropdownMenuItem(value: DateTime.friday, child: Text(context.tr('Friday'))),
                          DropdownMenuItem(value: DateTime.saturday, child: Text(context.tr('Saturday'))),
                          DropdownMenuItem(value: DateTime.sunday, child: Text(context.tr('Sunday'))),
                        ],
                        onChanged: (val) {
                          if (val != null) prefsCtl.setFirstDayOfWeek(val);
                        },
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                Text(context.tr('Appearance'), style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  context.tr('Choose between Vice City Sunset (Dark) and Vice City Daylight (Light).'),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: const Icon(Icons.nights_stay_outlined, size: 18),
                        label: Text(context.tr('Sunset')),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: const Icon(Icons.wb_sunny_outlined, size: 18),
                        label: Text(context.tr('Daylight')),
                      ),
                    ],
                    selected: {
                      prefs.themeMode == ThemeMode.light
                          ? ThemeMode.light
                          : ThemeMode.dark,
                    },
                    onSelectionChanged: (s) => prefsCtl.setThemeMode(s.first),
                  ),
                ),
                const SizedBox(height: 20),
                Text(context.tr('Language'), style: theme.textTheme.labelLarge),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('English')),
                      ButtonSegment(value: 'id', label: Text('Bahasa Indonesia')),
                    ],
                    selected: {prefs.localeCode},
                    onSelectionChanged: (s) => prefsCtl.setLocale(s.first),
                  ),
                ),
                const SizedBox(height: 20),
                Text(context.tr('Currency'), style: theme.textTheme.labelLarge),
                const SizedBox(height: 4),
                Text(
                  context.tr('Display symbol and number format across the app (no automatic exchange rate conversion).'),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: AppCurrency.normalize(prefs.currencyCode),
                  isExpanded: true,
                  decoration: appInput(context),
                  items: [
                    for (final c in AppCurrency.supported)
                      DropdownMenuItem(
                        value: c.code,
                        child: Text(
                          '${c.code} (${c.symbol.trim()}) — ${c.labelForLocale(prefs.localeCode)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (val) {
                    if (val != null) prefsCtl.setCurrency(val);
                  },
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: iconBadge(Icons.tune_rounded, colors.accentSecondary),
                  title: Text(
                    context.tr('Active Modules & Features'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('{count} of {total} modules active', {
                      'count': modules.activeCount,
                      'total': 5,
                    }),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => _showModulePrefsSheet(context),
                ),
              ],
            ),
          ),
          ),

          SectionHeader(title: context.tr('Budget & reminders')),
          StaggeredFadeSlide(
            delay: const Duration(milliseconds: 140),
            child: AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                SwitchListTile(
                  secondary: iconBadge(Icons.redo_rounded, colors.income),
                  title: Text(
                    context.tr('Carry over unused budget'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('Leftover budget from the previous period is added to the next one.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  value: features.rollover,
                  onChanged: featuresCtl.setRollover,
                ),
                const Divider(height: 1, indent: 68),
                SwitchListTile(
                  secondary: iconBadge(Icons.notifications_active_outlined, colors.warning),
                  title: Text(
                    context.tr('Budget alerts'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('Get notified when a category reaches 80% and 100% of its budget.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  value: features.budgetAlerts,
                  onChanged: (v) async {
                    if (v && !await NotificationService.instance.requestPermission()) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.tr('Notification permission was not granted.'))),
                        );
                      }
                      return;
                    }
                    featuresCtl.setBudgetAlerts(v);
                  },
                ),
                const Divider(height: 1, indent: 68),
                SwitchListTile(
                  secondary: iconBadge(
                    Icons.alarm_rounded,
                    colors.isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8),
                  ),
                  title: Text(
                    context.tr('Daily reminder'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('A gentle nudge to log your spending.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  value: features.dailyReminder,
                  onChanged: (v) async {
                    if (v && !await NotificationService.instance.requestPermission()) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.tr('Notification permission was not granted.'))),
                        );
                      }
                      return;
                    }
                    await featuresCtl.setDailyReminder(v);
                    await NotificationService.instance.syncReminder(
                      enabled: v,
                      time: features.reminderTime,
                    );
                  },
                ),
                if (features.dailyReminder) ...[
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    leading: iconBadge(Icons.schedule_rounded, colors.primary),
                    title: Text(
                      context.tr('Reminder time'),
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    trailing: Text(
                      features.reminderTime.format(context),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colors.primary,
                      ),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: features.reminderTime,
                      );
                      if (picked != null) {
                        await featuresCtl.setReminderTime(picked);
                        await NotificationService.instance.syncReminder(
                          enabled: true,
                          time: picked,
                        );
                      }
                    },
                  ),
                ],
                const Divider(height: 1, indent: 68),
                SwitchListTile(
                  secondary: iconBadge(Icons.auto_stories_outlined, colors.highlightGold),
                  title: Text(
                    context.tr('Financial recap notifications'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('Notify once when a weekly or monthly recap is ready to review.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  value: features.recapAlerts,
                  onChanged: (v) async {
                    if (v && !await NotificationService.instance.requestPermission()) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(context.tr('Notification permission was not granted.'))),
                        );
                      }
                      return;
                    }
                    await featuresCtl.setRecapAlerts(v);
                  },
                ),
              ],
            ),
          ),
          ),

          SectionHeader(title: context.tr('Security')),
          ValueListenableBuilder<AppLockState>(
            valueListenable: Lock.instance.state,
            builder: (context, lockState, _) {
              final timeoutLabel = switch (lockState.delayMin) {
                0 => context.tr('Immediately'),
                5 => context.tr('5 minutes'),
                _ => context.tr('1 minute'),
              };
              return AppCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(
                    Icons.lock_outline_rounded,
                    lockState.enabled
                        ? colors.income
                        : colors.primary,
                  ),
                  title: Text(
                    context.tr('App PIN Lock'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    lockState.enabled
                        ? (lockState.biometricEnabled
                            ? context.tr('Active (PIN + Biometric) • Timeout: {time}', {'time': timeoutLabel})
                            : context.tr('Active • Timeout: {time}', {'time': timeoutLabel}))
                        : context.tr('Protect your financial data with a 6-digit PIN.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const SecurityPage()),
                  ),
                ),
              );
            },
          ),
          SectionHeader(title: context.tr('Cloud Sync & Storage')),
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isSyncing) ...[
                  const LinearProgressIndicator(minHeight: 3),
                  const SizedBox(height: 12),
                ],
                if (!ready)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: AppDuotoneIcon(
                      PhosphorIconsDuotone.arrowsClockwise,
                      size: 24,
                      color: muted,
                    ),
                    title: Text(context.tr('Firebase is not connected')),
                    subtitle: Text(context.tr(
                      'Run "flutterfire configure" in the project, then restart the app to enable login and cloud backup.',
                    )),
                  )
                else if (user == null) ...[
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: colors.primary.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.accentSecondary.withValues(alpha: 0.35),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colors.accentSecondary.withValues(alpha: 0.15),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.asset(
                          'assets/new_asset/poses/pose_04.png',
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('Guest Mode (Offline)'),
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.tr(
                                'Your records are stored locally on this device. Sign in or create an account to back up and sync across devices.',
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: AppDuotoneIcon(
                        PhosphorIconsDuotone.userPlus,
                        size: 18,
                        color: colors.onPrimary,
                      ),
                      label: Text(context.tr('Sign In / Create Account')),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(builder: (_) => const AuthPage()),
                      ),
                    ),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: (sync.status == SyncStatus.error
                                  ? colors.expense
                                  : colors.income)
                              .withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          sync.status == SyncStatus.syncing
                              ? Icons.sync_rounded
                              : (sync.status == SyncStatus.error
                                  ? Icons.sync_problem_rounded
                                  : Icons.cloud_done_rounded),
                          color: sync.status == SyncStatus.error
                              ? colors.expense
                              : colors.income,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  context.tr('Real-Time Cloud Sync'),
                                  style: theme.textTheme.titleSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: (sync.status == SyncStatus.error
                                            ? colors.expense
                                            : colors.income)
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    sync.status == SyncStatus.syncing
                                        ? context.tr('Syncing in progress...')
                                        : (sync.status == SyncStatus.error
                                            ? 'Error'
                                            : context.tr('Active')),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: sync.status == SyncStatus.error
                                          ? colors.expense
                                          : colors.income,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              context.tr(
                                'Automatic background sync keeps your data safe across devices.',
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(color: muted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    lastText,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: AppDuotoneIcon(
                            PhosphorIconsDuotone.cloudArrowUp,
                            size: 17,
                            color: canUseCloud ? colors.primary : muted,
                          ),
                          label: Text(context.tr('Send to Cloud')),
                          onPressed: canUseCloud ? () => SettingsActions.handleManualUpload(context, ref) : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          icon: AppDuotoneIcon(
                            PhosphorIconsDuotone.cloudArrowDown,
                            size: 17,
                            color: canUseCloud ? colors.primary : muted,
                          ),
                          label: Text(context.tr('Fetch from Cloud')),
                          onPressed: canUseCloud ? () => SettingsActions.handleManualRestore(context, ref) : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: AppDuotoneIcon(
                        PhosphorIconsDuotone.arrowsClockwise,
                        size: 17,
                        color: canUseCloud ? colors.onPrimary : muted,
                      ),
                      label: Text(context.tr('Sync Now (Two-Way)')),
                      onPressed: canUseCloud ? () => SettingsActions.handleTwoWaySync(context, ref) : null,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (user == null)
            GuestBackupNudgeBanner(
              onBackupNow: () => triggerGuestJsonBackup(context, ref),
            ),
          SectionHeader(title: context.tr('Manual Backup & Export')),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(Icons.file_upload_outlined, colors.income),
                  title: Text(
                    context.tr('Export backup file (JSON)'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('Save or share a copy of all your data.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => SettingsActions.runAction(context, () async {
                    final prefs = ref.read(appPrefsProvider.notifier).exportPreferences();
                    final budget = ref.read(budgetRuleProvider.notifier).exportConfig();
                    await ExportService(ref.read(databaseProvider)).shareBackup(
                      preferences: prefs,
                      budgetConfig: budget,
                    );
                    await ref.read(sharedPreferencesProvider).setInt(
                          kLastJsonBackupMsKey,
                          DateTime.now().millisecondsSinceEpoch,
                        );
                    return trG('Backup file ready to share.');
                  }),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(
                    Icons.file_download_outlined,
                    colors.isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8),
                  ),
                  title: Text(
                    context.tr('Import backup file (JSON)'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('Merges a backup file into this device.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () async {
                    final ok = await SettingsActions.confirm(
                      context,
                      title: context.tr('Import backup file?'),
                      message: context.tr(
                        'Data from the file will be merged into this device. Items changed more recently on this device are kept.',
                      ),
                      action: context.tr('Choose file'),
                    );
                    if (ok && context.mounted) {
                      await SettingsActions.runAction(
                        context,
                        () => ExportService(ref.read(databaseProvider)).importBackupFile(
                          onImportPreferences: (p) =>
                              ref.read(appPrefsProvider.notifier).importPreferences(p),
                          onImportBudgetConfig: (b) =>
                              ref.read(budgetRuleProvider.notifier).importConfig(b),
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          SectionHeader(title: context.tr('Data')),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(
                    Icons.category_outlined,
                    colors.isDark ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9),
                  ),
                  title: Text(
                    context.tr('Manage categories'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => const CategoriesPage()),
                  ),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(Icons.table_view_outlined, colors.primary),
                  title: Text(
                    context.tr('Export transactions (CSV)'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('Open in Excel or Google Sheets.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => showCsvExportDialog(context, ref),
                ),
              ],
            ),
          ),
          if (ready && user != null) ...[
            SectionHeader(title: context.tr('Account')),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: iconBadge(Icons.logout_rounded, colors.warning),
                    title: Text(
                      context.tr('Log out'),
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    subtitle: Text(
                      user.email ?? '',
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    onTap: () => SettingsActions.signOut(context, ref),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: iconBadge(Icons.person_remove_outlined, colors.expense),
                    title: Text(
                      context.tr('Delete Account & Data'),
                      style: TextStyle(color: colors.expense, fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    subtitle: Text(
                      context.tr('Permanently delete your account and all data.'),
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    onTap: () => SettingsActions.deleteAccount(context, ref),
                  ),
                ],
              ),
            ),
          ] else if (user == null) ...[
            SectionHeader(title: context.tr('Account')),
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  if (ready) ...[
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      leading: iconBadge(Icons.logout_rounded, colors.warning),
                      title: Text(
                        context.tr('Exit Guest Mode'),
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                      ),
                      subtitle: Text(
                        context.tr('Return to the login screen.'),
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      onTap: () => SettingsActions.exitGuestMode(context, ref),
                    ),
                    const Divider(height: 1, indent: 68),
                  ],
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: iconBadge(Icons.delete_forever_outlined, colors.expense),
                    title: Text(
                      context.tr('Erase Local Guest Data'),
                      style: TextStyle(
                        color: colors.expense,
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      context.tr('Permanently delete all local data on this device.'),
                      style: TextStyle(fontSize: 12, color: muted),
                    ),
                    onTap: () => SettingsActions.eraseGuestData(context, ref),
                  ),
                ],
              ),
            ),
          ],
          SectionHeader(title: context.tr('About & Support')),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(Icons.info_outline_rounded, colors.primary),
                  title: Text(
                    context.tr('About Wall o\' Pay'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('Philosophy, brand lore & app details'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => showAboutWallOPaySheet(context),
                ),
                const Divider(height: 1, indent: 68),
                _UpdateTile(
                  updateInfo: updateInfo,
                  muted: muted,
                  iconBadge: iconBadge,
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(
                    Icons.history_edu_rounded,
                    colors.isDark ? const Color(0xFF60A5FA) : const Color(0xFF1D4ED8),
                  ),
                  title: Text(
                    context.tr('Version Changelog'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr(
                      'See what\'s new in v{version} and past releases',
                      {'version': UpdateCheckerService.currentVersion},
                    ),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: const Icon(Icons.chevron_right, size: 20),
                  onTap: () => showAppChangelogSheet(context),
                ),
                const Divider(height: 1, indent: 68),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  leading: iconBadge(
                    Icons.feedback_outlined,
                    colors.isDark ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9),
                  ),
                  title: Text(
                    context.tr('Send Feedback'),
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle: Text(
                    context.tr('Help us improve with your suggestions & bug reports.'),
                    style: TextStyle(fontSize: 12, color: muted),
                  ),
                  trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                  onTap: () {
                    final isIndonesian = prefs.localeCode == 'id';
                    final url = isIndonesian
                        ? 'https://forms.gle/jzhTG5HmxA96xCsX8'
                        : 'https://forms.gle/W5MNr8eeZcmiiPbp9';
                    UpdateCheckerService.openExternalLink(url);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  String _getDayName(BuildContext context, int day) {
    return switch (day) {
      DateTime.monday => context.tr('Monday'),
      DateTime.tuesday => context.tr('Tuesday'),
      DateTime.wednesday => context.tr('Wednesday'),
      DateTime.thursday => context.tr('Thursday'),
      DateTime.friday => context.tr('Friday'),
      DateTime.saturday => context.tr('Saturday'),
      DateTime.sunday => context.tr('Sunday'),
      _ => context.tr('Monday'),
    };
  }

  Future<void> _showModulePrefsSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const GlassSheetContainer(
        showDragHandle: true,
        child: _ModulePrefsSheet(),
      ),
    );
  }
}

class _UpdateTile extends StatelessWidget {
  const _UpdateTile({
    required this.updateInfo,
    required this.muted,
    required this.iconBadge,
  });

  final dynamic updateInfo;
  final Color muted;
  final Widget Function(IconData, Color) iconBadge;

  void _handleTap(BuildContext context, WidgetRef ref) {
    if (updateInfo != null) {
      UpdateCheckerService.showUpdateDialog(context, updateInfo);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('Checking for updates...')),
          duration: const Duration(seconds: 1),
        ),
      );
      UpdateCheckerService.checkAndPromptUpdate(context, ref: ref, silentIfUpToDate: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Consumer(
      builder: (context, ref, _) {
        return ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: iconBadge(
            Icons.system_update_alt_rounded,
            updateInfo != null
                ? colors.warning
                : colors.income,
          ),
          title: Row(
            children: [
              Text(
                context.tr('Check for Updates'),
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              if (updateInfo != null) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: colors.warning,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    context.tr('NEW'),
                    style: TextStyle(
                      color: colors.isDark ? AppColors.mossShadow : Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ],
          ),
          subtitle: Text(
            updateInfo != null
                ? 'v${UpdateCheckerService.currentVersion} ➔ v${updateInfo.latestVersion} (${context.tr('Update Available!')})'
                : 'Wall o\' Pay v${UpdateCheckerService.currentVersion} • ${context.tr('Latest Release')}',
            style: TextStyle(
              fontSize: 12,
              color: updateInfo != null ? colors.warning : muted,
              fontWeight: updateInfo != null ? FontWeight.w700 : null,
            ),
          ),
          trailing: const Icon(Icons.chevron_right, size: 20),
          onTap: () => _handleTap(context, ref),
        );
      },
    );
  }
}

/// Kartu profil pengguna bergaya premium botanical glassmorphism untuk halaman Pengaturan.
class _GlasshouseProfileCard extends StatelessWidget {
  const _GlasshouseProfileCard({
    required this.name,
    required this.username,
    required this.email,
    required this.isGuest,
    required this.onTap,
  });

  final String? name;
  final String? username;
  final String? email;
  final bool isGuest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Semantics(
      button: true,
      label: '${name ?? (isGuest ? context.tr('Guest') : context.tr('Profile'))}, ${context.tr('Profile')}',
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors.isDark
                ? const [
                    AppColors.sunsetMagenta,
                    AppColors.neonCyan,
                  ]
                : const [
                    Color(0xFF00A6FF),
                    Color(0xFFFF4D8D),
                  ],
          ),
          boxShadow: colors.isDark
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.42),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: AppColors.sunsetMagenta.withValues(alpha: 0.18),
                    blurRadius: 16,
                  ),
                ]
              : [
                  BoxShadow(
                    color: const Color(0xFF0A4DA6).withValues(alpha: 0.22),
                    blurRadius: 18,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
        padding: const EdgeInsets.all(1.5),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22.5),
          child: Material(
            color: colors.isDark ? AppColors.deepNavy : colors.heroBackground,
            child: InkWell(
              onTap: onTap,
              splashColor: AppColors.sunsetMagenta.withValues(alpha: 0.12),
              highlightColor: AppColors.neonCyan.withValues(alpha: 0.06),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: Image.asset(
                        colors.coastalBgAsset,
                        fit: BoxFit.cover,
                        alignment: const Alignment(0, -0.25),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: colors.isDark
                                ? [
                                    AppColors.midnightNavy.withValues(alpha: 0.90),
                                    AppColors.midnightNavy.withValues(alpha: 0.72),
                                    AppColors.midnightNavy.withValues(alpha: 0.62),
                                  ]
                                : [
                                    const Color(0xFF0B3568).withValues(alpha: 0.86),
                                    const Color(0xFF0B3568).withValues(alpha: 0.70),
                                    const Color(0xFF0B3568).withValues(alpha: 0.56),
                                  ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 18,
                    ),
                    child: Row(
                      children: [
                        const UserAvatar(size: 56, withGlassFrame: true),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                name ??
                                    (isGuest
                                        ? context.tr('Guest')
                                        : context.tr('Profile')),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.outfit(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                  color: AppColors.softWhite,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 1),
                              Text(
                                username != null
                                    ? '@$username'
                                    : (email ??
                                        (isGuest
                                            ? context.tr('Offline local storage')
                                            : 'user@wallopay.local')),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.neonCyan
                                      .withValues(alpha: 0.90),
                                ),
                              ),
                              const SizedBox(height: 6),
                              ExcludeSemantics(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: AppColors.softWhite
                                            .withValues(alpha: 0.16),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                      ),
                                      child: Icon(
                                        Icons.wb_twilight_rounded,
                                        size: 13,
                                        color: AppColors.sunsetMagenta
                                            .withValues(alpha: 0.9),
                                      ),
                                    ),
                                    Expanded(
                                      child: Container(
                                        height: 1,
                                        color: AppColors.softWhite
                                            .withValues(alpha: 0.16),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                context.tr('Your money, under your control.'),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.inter(
                                  fontSize: 10.5,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.softWhite
                                      .withValues(alpha: 0.85),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    isGuest
                                        ? Icons.smartphone_rounded
                                        : Icons.verified_user_outlined,
                                    size: 12,
                                    color: AppColors.mutedBlueGray,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      isGuest
                                          ? context.tr('Guest Mode')
                                          : context.tr('Personal Account'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.inter(
                                        fontSize: 11,
                                        color: AppColors.mutedBlueGray,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ExcludeSemantics(
                          child: Container(
                            width: 1,
                            height: 64,
                            color: AppColors.softWhite.withValues(alpha: 0.16),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 34,
                                height: 34,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "WALL O' PAY",
                              style: GoogleFonts.outfit(
                                fontSize: 8.5,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.1,
                                color: AppColors.softWhite
                                    .withValues(alpha: 0.90),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.midnightNavy
                                    .withValues(alpha: 0.85),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: (isGuest
                                          ? AppColors.goldenYellow
                                          : AppColors.incomeOnDark)
                                      .withValues(alpha: 0.55),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isGuest
                                          ? AppColors.goldenYellow
                                          : AppColors.incomeOnDark,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    isGuest
                                        ? context.tr('Guest')
                                        : context.tr('Active'),
                                    style: GoogleFonts.inter(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.softWhite,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModulePrefsSheet extends ConsumerWidget {
  const _ModulePrefsSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final modules = ref.watch(modulePrefsProvider);
    final ctl = ref.read(modulePrefsProvider.notifier);
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final muted = colors.textMuted;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr('Choose your features'),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.tr(
                  'Pick the modules you want to use. You can change them anytime in Settings.',
                ),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => ctl.setAll(
                        goals: true,
                        debts: true,
                        installments: true,
                        recurring: true,
                        transfer: true,
                        budget: true,
                      ),
                      child: Text(context.tr('All Features')),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => ctl.setAll(
                        goals: false,
                        debts: false,
                        installments: false,
                        recurring: false,
                        transfer: false,
                        budget: false,
                      ),
                      child: Text(context.tr('Minimalist')),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: AppDuotoneIcon(
                      PhosphorIconsDuotone.target,
                      size: 18,
                      color: colors.primary,
                    ),
                  ),
                ),
                title: Text(context.tr('Savings Goals')),
                subtitle: Text(
                  context.tr('Set targets for emergency funds, gadgets, or vacations.'),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                value: modules.goals,
                onChanged: (v) => ctl.setModule('goals', v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colors.warning.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: AppDuotoneIcon(
                      PhosphorIconsDuotone.handshake,
                      size: 18,
                      color: colors.warning,
                    ),
                  ),
                ),
                title: Text(context.tr('Debts & Split Bills')),
                subtitle: Text(
                  context.tr('Track who owes whom and split group dining bills.'),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                value: modules.debts,
                onChanged: (v) => ctl.setModule('debts', v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colors.expense.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: AppDuotoneIcon(
                      PhosphorIconsDuotone.creditCard,
                      size: 18,
                      color: colors.expense,
                    ),
                  ),
                ),
                title: Text(context.tr('Installments')),
                subtitle: Text(
                  context.tr('Track loans, mortgages, and paylater with due-date reminders.'),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                value: modules.installments,
                onChanged: (v) => ctl.setModule('installments', v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: (colors.isDark
                            ? const Color(0xFF60A5FA)
                            : const Color(0xFF1D4ED8))
                        .withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: AppDuotoneIcon(
                      PhosphorIconsDuotone.repeat,
                      size: 18,
                      color: colors.isDark
                          ? const Color(0xFF60A5FA)
                          : const Color(0xFF1D4ED8),
                    ),
                  ),
                ),
                title: Text(context.tr('Recurring Schedules')),
                subtitle: Text(
                  context.tr('Automate allowance, subscriptions, and rent reminders.'),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                value: modules.recurring,
                onChanged: (v) => ctl.setModule('recurring', v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colors.income.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: AppDuotoneIcon(
                      PhosphorIconsDuotone.arrowsLeftRight,
                      size: 18,
                      color: colors.income,
                    ),
                  ),
                ),
                title: Text(context.tr('Account Transfers')),
                subtitle: Text(
                  context.tr('Move funds between cash, bank, and digital wallets.'),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                value: modules.transfer,
                onChanged: (v) => ctl.setModule('transfer', v),
              ),
              const Divider(height: 1),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colors.highlightGold.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: AppDuotoneIcon(
                      PhosphorIconsDuotone.chartPieSlice,
                      size: 18,
                      color: colors.highlightGold,
                    ),
                  ),
                ),
                title: Text(context.tr('Category Budgets')),
                subtitle: Text(
                  context.tr('Set monthly or weekly spending limits per category.'),
                  style: TextStyle(fontSize: 12, color: muted),
                ),
                value: modules.budget,
                onChanged: (v) => ctl.setModule('budget', v),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
