/// Halaman pencatatan dan pelacakan cicilan berkala ([InstallmentsPage]),
/// lengkap dengan progres tenor, pembayaran angsuran 1-ketuk ke transaksi dompet,
/// riwayat pembayaran, dan pengingat jatuh tempo offline.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_glyphs/phosphor_glyphs.dart';

import '../../core/format.dart';
import '../../core/icons.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_database.dart';
import '../../data/feature_providers.dart';
import '../../data/notifications.dart';
import '../../data/providers.dart';
import '../../data/tables.dart'
    show
        InstallmentKind,
        InstallmentPeriod,
        defaultCategoryIdForInstallmentKind,
        installmentDueDate;

PhosphorDuotoneIconData _kindIcon(InstallmentKind kind) => switch (kind) {
  InstallmentKind.house => PhosphorIconsDuotone.house,
  InstallmentKind.vehicle => PhosphorIconsDuotone.car,
  InstallmentKind.electronics => PhosphorIconsDuotone.deviceMobile,
  InstallmentKind.paylater => PhosphorIconsDuotone.creditCard,
  InstallmentKind.other => PhosphorIconsDuotone.receipt,
};

String _kindLabelKey(InstallmentKind kind) => switch (kind) {
  InstallmentKind.house => 'Mortgage / House',
  InstallmentKind.vehicle => 'Vehicle',
  InstallmentKind.electronics => 'Electronics',
  InstallmentKind.paylater => 'PayLater / Loan',
  InstallmentKind.other => 'Other',
};

Color _kindColor(InstallmentKind kind, AppThemeColors colors) => switch (kind) {
  InstallmentKind.house => colors.primary,
  InstallmentKind.vehicle => colors.accentSecondary,
  InstallmentKind.electronics => colors.warning,
  InstallmentKind.paylater => colors.expense,
  InstallmentKind.other => colors.textMuted,
};

/// Halaman utama daftar cicilan beserta ringkasan sisa kewajiban.
class InstallmentsPage extends ConsumerWidget {
  const InstallmentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final installmentsAsync = ref.watch(installmentsProvider);
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);

    return Scaffold(
      appBar: secondaryAppBar(
        context,
        title: Text(context.tr('Installments')),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showInstallmentForm(context),
        icon: const Icon(Icons.add),
        label: Text(context.tr('Add installment')),
      ),
      body: AmbientGlassCanvas(
        child: installmentsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(context.tr('Could not load data: {error}', {'error': e})),
          ),
          data: (all) {
            final active = all.where((i) => i.paidCount < i.tenor).toList();
            final remainingTotal = active.fold<int>(
              0,
              (sum, i) => sum + ((i.tenor - i.paidCount) * i.installmentAmount),
            );

            final sorted = [...all]..sort((a, b) {
              final aDone = a.paidCount >= a.tenor ? 1 : 0;
              final bDone = b.paidCount >= b.tenor ? 1 : 0;
              if (aDone != bDone) return aDone.compareTo(bDone);
              if (aDone == 1) return b.updatedAt.compareTo(a.updatedAt);
              final aDue = installmentDueDate(a.firstDueDate, a.period, a.paidCount);
              final bDue = installmentDueDate(b.firstDueDate, b.period, b.paidCount);
              return aDue.compareTo(bDue);
            });

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              children: [
                StaggeredFadeSlide(
                  child: HeroCard(
                    child: Row(
                      children: [
                        Expanded(
                          child: _HeroStat(
                            label: context.tr('Remaining balance'),
                            amount: remainingTotal,
                          ),
                        ),
                        Container(width: 1, height: 44, color: Colors.white24),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _HeroStat(
                            label: context.tr('Active installments'),
                            value: '${active.length}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (sorted.isEmpty)
                  StaggeredFadeSlide(
                    delay: const Duration(milliseconds: 70),
                    child: EmptyStateCard(
                      icon: Icons.credit_card_outlined,
                      title: context.tr('No installments yet'),
                      subtitle: context.tr(
                        'Add your mortgage, vehicle, gadget, or paylater installments to track progress and get reminders.',
                      ),
                      actionLabel: context.tr('Add installment'),
                      onAction: () => showInstallmentForm(context),
                    ),
                  )
                else
                  for (int idx = 0; idx < sorted.length; idx++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: StaggeredFadeSlide(
                        delay: Duration(milliseconds: 70 + idx.clamp(0, 4) * 50),
                        child: _InstallmentCard(
                          installment: sorted[idx],
                          todayDate: todayDate,
                        ),
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, this.value, this.amount});

  final String label;
  final String? value;
  final int? amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final valStyle = context.moneyStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: Colors.white,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
        ),
        const SizedBox(height: 2),
        if (amount != null)
          AnimatedMoneyCounter(
            amount: amount!,
            duration: const Duration(milliseconds: 680),
            style: valStyle,
          )
        else
          Text(
            value ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: valStyle,
          ),
      ],
    );
  }
}

class _InstallmentCard extends ConsumerWidget {
  const _InstallmentCard({
    required this.installment,
    required this.todayDate,
  });

  final Installment installment;
  final DateTime todayDate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.themeColors;
    final done = installment.paidCount >= installment.tenor;
    final ratio = installment.tenor <= 0
        ? 0.0
        : (installment.paidCount / installment.tenor).clamp(0.0, 1.0);
    final nextDue = installmentDueDate(
      installment.firstDueDate,
      installment.period,
      installment.paidCount,
    );
    final nextDueDay = DateTime(nextDue.year, nextDue.month, nextDue.day);
    final overdue = !done && nextDueDay.isBefore(todayDate);
    final remaining =
        ((installment.tenor - installment.paidCount) * installment.installmentAmount)
            .clamp(0, installment.tenor * installment.installmentAmount);
    final badgeColor = done ? colors.income : _kindColor(installment.kind, colors);
    final perPeriodKey = installment.period == InstallmentPeriod.monthly
        ? '{amount} / month'
        : '{amount} / week';

    return AppCard(
      onTap: () => showInstallmentDetail(context, installment),
      child: Opacity(
        opacity: done ? 0.65 : 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: badgeColor.withValues(alpha: 0.35),
                      width: 0.8,
                    ),
                  ),
                  child: Center(
                    child: AppDuotoneIcon(
                      _kindIcon(installment.kind),
                      color: badgeColor,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        installment.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: colors.textPrimary,
                        ),
                      ),
                      Text(
                        context.tr(perPeriodKey, {
                          'amount': rupiah(installment.installmentAmount),
                        }),
                        style: TextStyle(
                          fontSize: 12,
                          color: colors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (done)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: colors.income.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      context.tr('Paid off'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: colors.income,
                      ),
                    ),
                  )
                else
                  Text(
                    rupiah(remaining),
                    style: context.moneyStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            AppProgressBar(
              value: ratio,
              color: done ? colors.income : badgeColor,
              backgroundColor: colors.isDark
                  ? AppColors.mistyCanopyTop.withValues(alpha: 0.6)
                  : colors.surfaceContainer,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr('{paid}/{tenor} paid', {
                      'paid': installment.paidCount,
                      'tenor': installment.tenor,
                    }),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: colors.textMuted,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (!done)
                  Text(
                    overdue
                        ? '${context.tr('Next due: {date}', {'date': shortDate(nextDueDay)})} · ${context.tr('Overdue')}'
                        : context.tr('Next due: {date}', {
                            'date': shortDate(nextDueDay),
                          }),
                    style: TextStyle(
                      fontSize: 11.5,
                      color: overdue ? colors.expense : colors.textMuted,
                      fontWeight: overdue ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
              ],
            ),
            if (!done) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () =>
                      showPayInstallmentSheet(context, installment),
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: Text(context.tr('Pay installment')),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Detail cicilan & riwayat pembayaran
// ---------------------------------------------------------------------------

Future<void> showInstallmentDetail(BuildContext context, Installment inst) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => GlassSheetContainer(
      showDragHandle: true,
      child: _InstallmentDetail(installment: inst),
    ),
  );
}

class _InstallmentDetail extends ConsumerWidget {
  const _InstallmentDetail({required this.installment});

  final Installment installment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final live = (ref.watch(installmentsProvider).value ?? const <Installment>[])
        .firstWhere((i) => i.id == installment.id, orElse: () => installment);
    final payments =
        ref.watch(installmentPaymentsProvider(live.id)).value ??
        const <InstallmentPayment>[];
    final wallets = ref.watch(walletMapProvider);
    final total = live.installmentAmount * live.tenor;
    final remaining = ((live.tenor - live.paidCount) * live.installmentAmount)
        .clamp(0, total);
    final done = live.paidCount >= live.tenor;
    final nextDue = installmentDueDate(
      live.firstDueDate,
      live.period,
      live.paidCount,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.80,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      live.name,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.tr('Edit'),
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () {
                      Navigator.pop(context);
                      showInstallmentForm(context, existing: live);
                    },
                  ),
                ],
              ),
              Text(
                context.tr(_kindLabelKey(live.kind)),
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              const SizedBox(height: 16),
              Text(
                rupiah(remaining),
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${context.tr('Total: {amount}', {'amount': rupiah(total)})} · ${context.tr('{paid}/{tenor} paid', {'paid': live.paidCount, 'tenor': live.tenor})}',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
              if (!done) ...[
                const SizedBox(height: 4),
                Text(
                  context.tr('Next due: {date}', {'date': shortDate(nextDue)}),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
              if (live.note.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(live.note),
              ],
              const SizedBox(height: 18),
              if (!done)
                FilledButton.icon(
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(context.tr('Pay installment')),
                  onPressed: () async {
                    Navigator.pop(context);
                    await showPayInstallmentSheet(context, live);
                  },
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.income.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.income.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: colors.income),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('Installment paid off!'),
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: colors.income,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (payments.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(
                  context.tr('Payment History'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.isDark ? AppColors.mistyDockActive : colors.primary,
                  ),
                ),
                const SizedBox(height: 8),
                for (final p in payments)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer.withValues(
                        alpha: colors.isDark ? 0.72 : 0.85,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: colors.isDark
                            ? AppColors.mistyDockActive.withValues(alpha: 0.14)
                            : colors.borderOutline,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '#${p.sequence} · ${shortDate(p.date)}',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12.5,
                                  color: colors.textPrimary,
                                ),
                              ),
                              if (p.walletId != null &&
                                  wallets[p.walletId!] != null)
                                Text(
                                  context.tr(wallets[p.walletId!]!.name),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colors.textMuted,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          rupiah(p.amount),
                          style: context.moneyStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: colors.expense,
                          ),
                        ),
                        IconButton(
                          tooltip: context.tr('Delete payment'),
                          visualDensity: VisualDensity.compact,
                          icon: Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: colors.textMuted,
                          ),
                          onPressed: () async {
                            final db = ref.read(databaseProvider);
                            await db.deleteInstallmentPayment(p.id);
                            showUndoSnackBar(
                              message: trG('Payment record deleted'),
                              onUndo: () => db.restoreInstallmentPayment(p.id),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: Text(context.tr('Delete')),
                onPressed: () async {
                  final id = live.id;
                  final db = ref.read(databaseProvider);
                  await db.deleteInstallment(id);
                  if (context.mounted) Navigator.pop(context);
                  showUndoSnackBar(
                    message: trG('Installment deleted'),
                    onUndo: () => db.restoreInstallment(id),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sheet pembayaran angsuran
// ---------------------------------------------------------------------------

Future<void> showPayInstallmentSheet(
  BuildContext context,
  Installment installment,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => GlassSheetContainer(
      showDragHandle: true,
      child: _PayInstallmentSheet(installment: installment),
    ),
  );
}

class _PayInstallmentSheet extends ConsumerStatefulWidget {
  const _PayInstallmentSheet({required this.installment});

  final Installment installment;

  @override
  ConsumerState<_PayInstallmentSheet> createState() =>
      _PayInstallmentSheetState();
}

class _PayInstallmentSheetState extends ConsumerState<_PayInstallmentSheet> {
  late final TextEditingController _amount = TextEditingController(
    text: formatThousands(widget.installment.installmentAmount),
  );
  String? _walletId;
  DateTime _date = DateTime.now();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 1),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _submit(List<Wallet> wallets) async {
    final amount = parseAmount(_amount.text);
    if (amount <= 0) {
      setState(() => _error = context.tr('Amount must be greater than 0.'));
      return;
    }
    if (wallets.isEmpty || _walletId == null) return;
    setState(() {
      _error = null;
      _saving = true;
    });
    final db = ref.read(databaseProvider);
    final nextSeq = widget.installment.paidCount + 1;
    final txNote = trG('Installment {name} ({seq}/{tenor})', {
      'name': widget.installment.name,
      'seq': nextSeq,
      'tenor': widget.installment.tenor,
    });
    final paymentId = await db.payInstallment(
      installmentId: widget.installment.id,
      amount: amount,
      walletId: _walletId!,
      transactionNote: txNote,
      date: _date,
    );
    await checkInstallmentDueReminders(db);
    if (!mounted) return;
    Navigator.pop(context);
    if (paymentId != null) {
      final paidOff = nextSeq >= widget.installment.tenor;
      showUndoSnackBar(
        message: trG(paidOff ? 'Installment paid off!' : 'Installment paid'),
        onUndo: () => db.deleteInstallmentPayment(paymentId),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    if (_walletId == null && wallets.isNotEmpty) {
      final preferred = widget.installment.walletId;
      if (preferred != null && wallets.any((w) => w.id == preferred)) {
        _walletId = preferred;
      } else if (wallets.any((w) => w.id == 'wallet-main')) {
        _walletId = 'wallet-main';
      } else {
        _walletId = wallets.first.id;
      }
    }

    final seq = widget.installment.paidCount + 1;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr('Pay installment'),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.installment.name} · #$seq/${widget.installment.tenor}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: amountFormatters(),
              decoration: appInput(
                context,
                label: context.tr('Amount'),
                prefixText: currencyInputPrefix,
              ),
            ),
            if (wallets.isNotEmpty) ...[
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _walletId,
                decoration: appInput(
                  context,
                  label: context.tr('Pay from'),
                ),
                items: [
                  for (final w in wallets)
                    DropdownMenuItem(
                      value: w.id,
                      child: Text(context.tr(w.name)),
                    ),
                ],
                onChanged: (v) => setState(() => _walletId = v),
              ),
            ],
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: Text(context.tr('Date')),
              trailing: Text(shortDate(_date)),
              onTap: _pickDate,
            ),
            if (_error != null) ...[
              const SizedBox(height: 6),
              Text(_error!, style: TextStyle(color: colors.expense)),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving ? null : () => _submit(wallets),
              child: Text(context.tr('Pay installment')),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Form tambah / ubah cicilan
// ---------------------------------------------------------------------------

Future<void> showInstallmentForm(
  BuildContext context, {
  Installment? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => GlassSheetContainer(
      showDragHandle: true,
      child: _InstallmentForm(existing: existing),
    ),
  );
}

class _InstallmentForm extends ConsumerStatefulWidget {
  const _InstallmentForm({this.existing});

  final Installment? existing;

  @override
  ConsumerState<_InstallmentForm> createState() => _InstallmentFormState();
}

class _InstallmentFormState extends ConsumerState<_InstallmentForm> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _tenor = TextEditingController(text: '12');
  final _paidCount = TextEditingController(text: '0');
  final _note = TextEditingController();

  InstallmentKind _kind = InstallmentKind.electronics;
  InstallmentPeriod _period = InstallmentPeriod.monthly;
  DateTime _firstDue = DateTime.now();
  String? _walletId;
  bool _reminderEnabled = true;
  int _reminderDaysBefore = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _name.text = e.name;
      _amount.text = formatThousands(e.installmentAmount);
      _tenor.text = '${e.tenor}';
      _paidCount.text = '${e.paidCount}';
      _note.text = e.note;
      _kind = e.kind;
      _period = e.period;
      _firstDue = e.firstDueDate;
      _walletId = e.walletId;
      _reminderEnabled = e.reminderEnabled;
      _reminderDaysBefore = e.reminderDaysBefore;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _tenor.dispose();
    _paidCount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _pickFirstDue() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _firstDue,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 30),
    );
    if (picked != null) setState(() => _firstDue = picked);
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    final amount = parseAmount(_amount.text);
    final tenor = int.tryParse(_tenor.text.trim()) ?? 0;
    final paid = int.tryParse(_paidCount.text.trim()) ?? -1;
    final isEdit = widget.existing != null;
    final maxPaid = isEdit ? tenor : (tenor - 1);

    if (name.isEmpty) {
      setState(() => _error = context.tr('Enter a name.'));
      return;
    }
    if (amount <= 0) {
      setState(() => _error = context.tr('Amount must be greater than 0.'));
      return;
    }
    if (tenor < 1 || tenor > 600) {
      setState(() => _error = context.tr('Tenor must be between 1 and 600.'));
      return;
    }
    if (paid < 0 || paid > maxPaid) {
      setState(
        () => _error = context.tr('Paid count must be between 0 and {max}.', {
          'max': maxPaid < 0 ? 0 : maxPaid,
        }),
      );
      return;
    }

    final db = ref.read(databaseProvider);
    final existing = widget.existing;
    if (existing == null) {
      await db.addInstallment(
        name: name,
        kind: _kind,
        period: _period,
        installmentAmount: amount,
        tenor: tenor,
        firstDueDate: _firstDue,
        categoryId: defaultCategoryIdForInstallmentKind(_kind),
        walletId: _walletId,
        paidCount: paid,
        reminderEnabled: _reminderEnabled,
        reminderDaysBefore: _reminderDaysBefore,
        note: _note.text.trim(),
      );
    } else {
      await db.updateInstallment(
        existing.id,
        name: name,
        kind: _kind,
        period: _period,
        installmentAmount: amount,
        tenor: tenor,
        firstDueDate: _firstDue,
        categoryId: existing.categoryId,
        walletId: _walletId,
        paidCount: paid,
        reminderEnabled: _reminderEnabled,
        reminderDaysBefore: _reminderDaysBefore,
        note: _note.text.trim(),
      );
    }
    await checkInstallmentDueReminders(db);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final wallets = ref.watch(walletsProvider).value ?? const <Wallet>[];
    if (_walletId == null && wallets.isNotEmpty) {
      _walletId = wallets.any((w) => w.id == 'wallet-main')
          ? 'wallet-main'
          : wallets.first.id;
    }

    final liveAmount = parseAmount(_amount.text);
    final liveTenor = int.tryParse(_tenor.text.trim()) ?? 0;
    final liveTotal = (liveAmount > 0 && liveTenor > 0) ? liveAmount * liveTenor : 0;
    final isEdit = widget.existing != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                context.tr(isEdit ? 'Edit installment' : 'Add installment'),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                decoration: appInput(context, label: context.tr('Name')),
              ),
              const SizedBox(height: 12),
              Text(
                context.tr('Installment type'),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.textMuted,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final k in InstallmentKind.values)
                    ChoiceChip(
                      label: Text(context.tr(_kindLabelKey(k))),
                      selected: _kind == k,
                      onSelected: (_) => setState(() => _kind = k),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              SegmentedButton<InstallmentPeriod>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: InstallmentPeriod.monthly,
                    label: Text(context.tr('Monthly')),
                  ),
                  ButtonSegment(
                    value: InstallmentPeriod.weekly,
                    label: Text(context.tr('Weekly')),
                  ),
                ],
                selected: {_period},
                onSelectionChanged: (s) => setState(() => _period = s.first),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _amount,
                      keyboardType: TextInputType.number,
                      inputFormatters: amountFormatters(),
                      onChanged: (_) => setState(() {}),
                      decoration: appInput(
                        context,
                        label: context.tr('Amount per period'),
                        prefixText: currencyInputPrefix,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextField(
                      controller: _tenor,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (_) => setState(() {}),
                      decoration: appInput(
                        context,
                        label: context.tr('Tenor'),
                      ),
                    ),
                  ),
                ],
              ),
              if (liveTotal > 0) ...[
                const SizedBox(height: 6),
                Text(
                  context.tr('Total: {amount}', {'amount': rupiah(liveTotal)}),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _paidCount,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: appInput(
                        context,
                        label: context.tr('Installments already paid'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.event_outlined),
                title: Text(context.tr('First due date')),
                trailing: Text(shortDate(_firstDue)),
                onTap: _pickFirstDue,
              ),
              if (wallets.isNotEmpty) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _walletId,
                  decoration: appInput(
                    context,
                    label: context.tr('Pay from'),
                  ),
                  items: [
                    for (final w in wallets)
                      DropdownMenuItem(
                        value: w.id,
                        child: Text(context.tr(w.name)),
                      ),
                  ],
                  onChanged: (v) => setState(() => _walletId = v),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _reminderEnabled,
                onChanged: (v) => setState(() => _reminderEnabled = v),
                title: Text(context.tr('Due date reminder')),
              ),
              if (_reminderEnabled) ...[
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(context.tr('On due date')),
                      selected: _reminderDaysBefore == 0,
                      onSelected: (_) => setState(() => _reminderDaysBefore = 0),
                    ),
                    ChoiceChip(
                      label: Text(context.tr('1 day before')),
                      selected: _reminderDaysBefore == 1,
                      onSelected: (_) => setState(() => _reminderDaysBefore = 1),
                    ),
                    ChoiceChip(
                      label: Text(context.tr('3 days before')),
                      selected: _reminderDaysBefore == 3,
                      onSelected: (_) => setState(() => _reminderDaysBefore = 3),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              TextField(
                controller: _note,
                decoration: appInput(
                  context,
                  label: context.tr('Note (optional)'),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: TextStyle(color: colors.expense)),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _save,
                child: Text(context.tr('Save')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
