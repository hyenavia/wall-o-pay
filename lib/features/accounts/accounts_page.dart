/// Modul pengelolaan akun & dompet (Bank Konvensional, Bank Digital, E-Wallet, dan Tunai),
/// termasuk kartu ringkasan di Beranda ([AccountsSummaryCard]), halaman daftar akun ([AccountsPage]),
/// serta form tambah/edit dan transfer antar akun.
library;

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_glyphs/phosphor_glyphs.dart';

import '../../core/format.dart';
import '../../core/icons.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_database.dart';
import '../../data/providers.dart';
import '../../data/tables.dart' show FundRole, TxType;
import '../transactions/transaction_form.dart';

IconData accountIcon(String type) {
  switch (type.toLowerCase()) {
    case 'cash':
      return Icons.payments_outlined;
    case 'bank':
      return Icons.account_balance_outlined;
    case 'digital':
      return Icons.smartphone_outlined;
    case 'ewallet':
      return Icons.account_balance_wallet_outlined;
    default:
      return Icons.account_balance_wallet_outlined;
  }
}

String accountKindLabel(BuildContext context, String type) {
  switch (type.toLowerCase()) {
    case 'cash':
      return context.tr('Cash');
    case 'bank':
      return context.tr('Commercial Bank');
    case 'digital':
      return context.tr('Digital Bank');
    case 'ewallet':
      return context.tr('E-Wallet');
    default:
      return context.tr('Commercial Bank');
  }
}

/// Ringkasan akun di Home: total saldo dan beberapa akun teratas.
class AccountsSummaryCard extends ConsumerWidget {
  const AccountsSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurface.withValues(alpha: 0.6);
    final accounts = ref.watch(walletsProvider).maybeWhen(
          data: (l) => l,
          orElse: () => const <Wallet>[],
        );
    final balances = ref.watch(walletBalancesProvider);
    final total = ref.watch(totalCurrentBalanceProvider);
    final hide = ref.watch(hideBalanceProvider);

    if (accounts.isEmpty) return const SizedBox.shrink();

    Widget blurred(Widget child) => hide
        ? ClipRect(child: ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), child: child))
        : child;

    return AppCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const AccountsPage()),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryBadge(
                icon: Icons.account_balance_wallet_outlined,
                color: theme.colorScheme.primary,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('Wallets & Accounts'),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    blurred(
                      Text(
                        context.tr('{count} active accounts • {total}', {
                          'count': accounts.length,
                          'total': rupiah(total),
                        }),
                        style: theme.textTheme.bodySmall?.copyWith(color: muted),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
          if (accounts.length > 1) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final a in accounts.take(4))
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Color(a.colorValue).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: blurred(
                      Text(
                        '${context.tr(a.name)}: ${rupiah(balances[a.id] ?? 0)}',
                        style: theme.textTheme.labelSmall,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _AccountCategoryHeader extends StatelessWidget {
  const _AccountCategoryHeader({
    required this.title,
    required this.icon,
    required this.count,
    required this.subtotalFormatted,
    this.hide = false,
  });

  final String title;
  final IconData icon;
  final int count;
  final String subtotalFormatted;
  final bool hide;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final headerAccent = colors.primary;
    final subtotalWidget = Text(
      subtotalFormatted,
      style: context.moneyStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: colors.textMuted,
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(top: 22, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: headerAccent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(
                color: headerAccent.withValues(alpha: 0.35),
                width: 1,
              ),
            ),
            child: Center(
              child: AppDuotoneIcon(
                (icon == Icons.account_balance_outlined ||
                        icon == Icons.credit_card_outlined)
                    ? PhosphorIconsDuotone.bank
                    : (icon == Icons.payments_outlined
                        ? PhosphorIconsDuotone.money
                        : (phosphorForIcon(icon) ?? PhosphorIconsDuotone.wallet)),
                size: 18,
                color: headerAccent,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: colors.textPrimary,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: colors.isDark
                  ? colors.featuredSurface
                  : colors.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: headerAccent.withValues(alpha: 0.25),
                width: 0.8,
              ),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: headerAccent,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          const Spacer(),
          hide
              ? ClipRect(child: ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), child: subtotalWidget))
              : subtotalWidget,
        ],
      ),
    );
  }
}

class AccountsPage extends ConsumerWidget {
  const AccountsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final accountsAsync = ref.watch(walletsProvider);
    final balances = ref.watch(walletBalancesProvider);
    final walletMap = ref.watch(walletMapProvider);
    final total = ref.watch(totalCurrentBalanceProvider);
    final hide = ref.watch(hideBalanceProvider);

    final transfersAsync = ref.watch(transactionsProvider);
    final transfers = transfersAsync.maybeWhen(
      data: (list) => list.where((t) => t.type == TxType.transfer).toList(),
      orElse: () => const <TransactionEntry>[],
    );

    String money(int val) => rupiah(val);

    Widget blurred(Widget child) => hide
        ? ClipRect(child: ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8), child: child))
        : child;

    return Scaffold(
      appBar: secondaryAppBar(
        context,
        title: Text(context.tr('Accounts')),
        actions: [
          IconButton(
            tooltip: context.tr('Transfer'),
            icon: const Icon(Icons.swap_horiz),
            onPressed: () => showTransactionForm(context, initialType: TxType.transfer),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showAccountForm(context),
        icon: const Icon(Icons.add),
        label: Text(context.tr('Add account')),
      ),
      body: AmbientGlassCanvas(
        child: accountsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(context.tr('Could not load data: {error}', {'error': e})),
          ),
          data: (accounts) {
          const categoryOrder = ['bank', 'digital', 'ewallet', 'cash'];
          final grouped = <String, List<Wallet>>{
            for (final cat in categoryOrder) cat: <Wallet>[],
          };
          for (final a in accounts) {
            final type = a.type.toLowerCase();
            if (grouped.containsKey(type)) {
              grouped[type]!.add(a);
            } else {
              grouped['bank']!.add(a);
            }
          }

          // Urutkan akun di dalam tiap kategori berdasarkan saldo terbesar
          for (final list in grouped.values) {
            list.sort((a, b) {
              final balA = balances[a.id] ?? 0;
              final balB = balances[b.id] ?? 0;
              final cmp = balB.compareTo(balA);
              if (cmp != 0) return cmp;
              return a.name.compareTo(b.name);
            });
          }

          final activeCategories =
              categoryOrder.where((cat) => grouped[cat]!.isNotEmpty).toList();
          final hasSavingsAccount = accounts.any((w) => w.fundRole == FundRole.savings);
          final cashflowTotal = accounts
              .where((w) => w.fundRole == FundRole.cashflow)
              .fold<int>(0, (sum, w) => sum + (balances[w.id] ?? 0));
          final savingsTotal = total - cashflowTotal;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
            children: [
              StaggeredFadeSlide(
                child: HeroCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(context.tr('Total Balance'),
                              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                          const Spacer(),
                          IconButton(
                            tooltip: context.tr(hide ? 'Show amounts' : 'Hide amounts'),
                            visualDensity: VisualDensity.compact,
                            color: Colors.white70,
                            icon: Icon(hide ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                            onPressed: () => ref.read(hideBalanceProvider.notifier).toggle(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      blurred(
                        AnimatedMoneyCounter(
                          amount: total,
                          duration: const Duration(milliseconds: 680),
                          style: context.moneyStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        context.tr('Across all your accounts'),
                        style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                      ),
                      if (hasSavingsAccount) ...[
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr('Cashflow'),
                                    style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70),
                                  ),
                                  const SizedBox(height: 2),
                                  blurred(
                                    Text(
                                      money(cashflowTotal),
                                      style: context.moneyStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr('Savings / Emergency'),
                                    style: theme.textTheme.labelSmall?.copyWith(color: Colors.white70),
                                  ),
                                  const SizedBox(height: 2),
                                  blurred(
                                    Text(
                                      money(savingsTotal),
                                      style: context.moneyStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (activeCategories.isEmpty) ...[
                const SizedBox(height: 24),
                StaggeredFadeSlide(
                  delay: const Duration(milliseconds: 70),
                  child: EmptyStateCard(
                    illustrationAsset: 'assets/new_asset/expression/expression_08.png',
                    icon: Icons.account_balance_wallet_outlined,
                    title: context.tr('No accounts yet'),
                    subtitle: context.tr('Cash, bank, and e-wallet balances'),
                  ),
                ),
              ],
              for (int catIdx = 0; catIdx < activeCategories.length; catIdx++) ...[
                _AccountCategoryHeader(
                  title: accountKindLabel(context, activeCategories[catIdx]),
                  icon: accountIcon(activeCategories[catIdx]),
                  count: grouped[activeCategories[catIdx]]!.length,
                  subtotalFormatted: money(
                    grouped[activeCategories[catIdx]]!.fold<int>(
                      0,
                      (sum, a) => sum + (balances[a.id] ?? 0),
                    ),
                  ),
                  hide: hide,
                ),
                for (int idx = 0; idx < grouped[activeCategories[catIdx]]!.length; idx++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: StaggeredFadeSlide(
                      delay: Duration(
                        milliseconds: 70 + (catIdx + idx).clamp(0, 4) * 50,
                      ),
                      child: AppCard(
                        onTap: () => showAccountForm(
                          context,
                          wallet: grouped[activeCategories[catIdx]]![idx],
                        ),
                        child: Row(
                          children: [
                            CategoryBadge(
                              icon: accountIcon(
                                grouped[activeCategories[catIdx]]![idx].type,
                              ),
                              color: Color(
                                grouped[activeCategories[catIdx]]![idx].colorValue,
                              ),
                              categoryKey: grouped[activeCategories[catIdx]]![idx]
                                      .icon
                                      .isNotEmpty
                                  ? grouped[activeCategories[catIdx]]![idx].icon
                                  : grouped[activeCategories[catIdx]]![idx].type,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.tr(
                                      grouped[activeCategories[catIdx]]![idx].name,
                                    ),
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                      color: colors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    grouped[activeCategories[catIdx]]![idx].fundRole ==
                                            FundRole.savings
                                        ? '${accountKindLabel(context, grouped[activeCategories[catIdx]]![idx].type)} • ${context.tr('Savings / Emergency')}'
                                        : accountKindLabel(
                                            context,
                                            grouped[activeCategories[catIdx]]![idx].type,
                                          ),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: grouped[activeCategories[catIdx]]![idx]
                                                  .fundRole ==
                                              FundRole.savings
                                          ? colors.accentSecondary
                                          : colors.textMuted,
                                      fontWeight: grouped[activeCategories[catIdx]]![idx]
                                                  .fundRole ==
                                              FundRole.savings
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            blurred(
                              Text(
                                money(
                                  balances[grouped[activeCategories[catIdx]]![idx].id] ?? 0,
                                ),
                                style: context.moneyStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
              if (transfers.isNotEmpty) ...[
                SectionHeader(title: context.tr('Recent transfers')),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final t in transfers.take(10))
                        ListTile(
                          leading: CategoryBadge(
                            icon: Icons.swap_horiz_rounded,
                            color: colors.transfer,
                            categoryKey: 'swap_horiz',
                            size: 38,
                          ),
                          title: Text(
                            '${context.tr(walletMap[t.walletId]?.name ?? 'Wallet')}'
                            ' → ${context.tr(walletMap[t.toWalletId]?.name ?? 'Wallet')}',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: colors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            t.note.isEmpty ? shortDate(t.date) : '${shortDate(t.date)} • ${t.note}',
                            style: TextStyle(
                              fontSize: 12,
                              color: colors.textMuted,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              blurred(
                                Text(
                                  money(t.amount),
                                  style: context.moneyStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: colors.transfer,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: context.tr('Delete'),
                                icon: const Icon(Icons.delete_outline, size: 20),
                                onPressed: () => _confirmDeleteTransfer(context, ref, t.id),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
        ),
      ),
    );
  }

  Future<void> _confirmDeleteTransfer(
    BuildContext context,
    WidgetRef ref,
    String id,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: Text(context.tr('Delete this transfer?')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Delete')),
          ),
        ],
      ),
    );
    if (ok == true) {
      final db = ref.read(databaseProvider);
      await db.deleteTransaction(id);
      showUndoSnackBar(
        message: trG('Transaction deleted'),
        onUndo: () => db.restoreTransaction(id),
      );
    }
  }
}

// ---------------------------------------------------------------------------
// Form akun / dompet
// ---------------------------------------------------------------------------

Future<void> showAccountForm(BuildContext context, {Wallet? wallet}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => GlassSheetContainer(
      showDragHandle: true,
      child: AccountForm(wallet: wallet),
    ),
  );
}

class AccountForm extends ConsumerStatefulWidget {
  const AccountForm({super.key, this.wallet});

  final Wallet? wallet;

  @override
  ConsumerState<AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<AccountForm> {
  late final TextEditingController _name;
  late final TextEditingController _balance;
  late String _type;
  late int _color;
  late FundRole _fundRole;
  String? _error;

  static const _types = ['bank', 'digital', 'ewallet', 'cash'];

  @override
  void initState() {
    super.initState();
    final w = widget.wallet;
    _name = TextEditingController(text: w == null ? '' : w.name);
    final currentBal = w != null
        ? (ref.read(walletBalancesProvider)[w.id] ?? w.initialBalance)
        : 0;
    _balance = TextEditingController(
      text: currentBal > 0 ? formatThousands(currentBal) : (w == null ? '' : '0'),
    );
    _type = w?.type ?? 'bank';
    _color = w?.colorValue ?? categoryColors[1];
    _fundRole = w?.fundRole ?? FundRole.cashflow;
  }

  @override
  void dispose() {
    _name.dispose();
    _balance.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.tr('Account name cannot be empty.'));
      return;
    }
    final db = ref.read(databaseProvider);
    final balance = parseAmount(_balance.text);
    final w = widget.wallet;
    if (w == null) {
      await db.addWallet(
        name: name,
        type: _type,
        colorValue: _color,
        initialBalance: balance,
        fundRole: _fundRole,
        icon: _type == 'cash'
            ? 'payments'
            : _type == 'ewallet'
                ? 'account_balance_wallet'
                : _type == 'digital'
                    ? 'smartphone'
                    : 'account_balance',
      );
    } else {
      final currentBal = ref.read(walletBalancesProvider)[w.id] ?? w.initialBalance;
      final netTx = currentBal - w.initialBalance;
      final newInitial = balance - netTx;
      await db.updateWallet(
        w.id,
        name: name,
        type: _type,
        colorValue: _color,
        initialBalance: newInitial,
        fundRole: _fundRole,
        icon: w.icon,
      );
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _archive() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: Text(context.tr('Archive this account?')),
        content: Text(context.tr(
          'Its past transactions are kept, but the account will no longer count toward your total balance.',
        )),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Archive')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(databaseProvider).deleteWallet(widget.wallet!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEdit = widget.wallet != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(isEdit ? 'Edit account' : 'Add account'),
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: appInput(context, label: context.tr('Account name')),
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  for (final t in _types)
                    ButtonSegment(
                      value: t,
                      icon: Icon(accountIcon(t), size: 18),
                      label: Text(accountKindLabel(context, t)),
                    ),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
            ),
            const SizedBox(height: 14),
            Text(context.tr('Account Role'), style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            SegmentedButton<FundRole>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: FundRole.cashflow,
                  icon: const Icon(Icons.sync_alt_rounded, size: 18),
                  label: Text(context.tr('Default (Cashflow)')),
                ),
                ButtonSegment(
                  value: FundRole.savings,
                  icon: const Icon(Icons.savings_outlined, size: 18),
                  label: Text(context.tr('Savings / Emergency')),
                ),
              ],
              selected: {_fundRole},
              onSelectionChanged: (s) => setState(() => _fundRole = s.first),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr(_fundRole == FundRole.savings
                  ? 'Transactions from this account will not trigger daily cashflow cards unless marked as Cashflow.'
                  : 'Transactions from this account count toward your daily cashflow and budget by default.'),
              style: theme.textTheme.bodySmall?.copyWith(color: context.themeColors.textMuted),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _balance,
              keyboardType: TextInputType.number,
              inputFormatters: amountFormatters(),
              decoration: appInput(
                context,
                label: context.tr('Balance'),
                prefixText: currencyInputPrefix,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in categoryColors)
                  GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: _color == c
                            ? Border.all(color: theme.colorScheme.onSurface, width: 3)
                            : null,
                      ),
                      child: _color == c
                          ? const Icon(Icons.check, size: 16, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: context.themeColors.expense)),
            ],
            const SizedBox(height: 20),
            FilledButton(onPressed: _save, child: Text(context.tr('Save'))),
            if (isEdit)
              TextButton.icon(
                onPressed: _archive,
                icon: const Icon(Icons.archive_outlined),
                label: Text(context.tr('Archive account')),
              ),
          ],
        ),
      ),
    );
  }
}
