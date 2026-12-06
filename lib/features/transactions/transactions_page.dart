/// Halaman daftar riwayat transaksi ([TransactionsPage]) yang dilengkapi fitur pencarian SQL langsung,
/// filter tipe transaksi, filter dompet/rekening, filter kategori, dan filter rentang tanggal kustom.
library;

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_glyphs/phosphor_glyphs.dart';

import '../../core/format.dart';
import '../../core/icons.dart';
import '../../core/l10n.dart';
import '../../core/period.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_database.dart';
import '../../data/feature_providers.dart';
import '../../data/providers.dart';
import '../../data/tables.dart' show NeedWant, TxType;
import '../settings/report_dialog.dart';
import 'transaction_form.dart';
import 'transaction_tile.dart';

/// Widget halaman tab Transaksi (Transactions) pada navigasi utama.
class TransactionsPage extends ConsumerStatefulWidget {
  const TransactionsPage({super.key});

  @override
  ConsumerState<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends ConsumerState<TransactionsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  Timer? _searchDebounce;
  TxType? _filter;
  DateTimeRange? _range;
  String? _selectedWalletId;
  String? _selectedCategoryId;
  NeedWant? _needWant;
  bool _showCalendar = false;
  DateTime? _selectedDay;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasAnyFilter =>
      _query.isNotEmpty ||
      _filter != null ||
      _selectedWalletId != null ||
      _selectedCategoryId != null ||
      _needWant != null ||
      _selectedDay != null ||
      _range != null;

  void _clearAllFilters() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = null;
      _selectedWalletId = null;
      _selectedCategoryId = null;
      _needWant = null;
      _selectedDay = null;
      _range = null;
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      final next = value.trim().toLowerCase();
      if (_query != next) {
        setState(() => _query = next);
      }
    });
  }

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final isSearching = _query.isNotEmpty;
    final cats = ref.watch(categoryMapProvider);
    final wallets = ref.watch(walletMapProvider);
    final period = ref.watch(selectedPeriodProvider);

    final matchedCategoryIds = isSearching
        ? [
            for (final c in cats.values)
              if (c.name.toLowerCase().contains(_query) ||
                  context.tr(c.name).toLowerCase().contains(_query))
                c.id,
          ]
        : const <String>[];

    final txAsync =
        (isSearching
                ? ref.watch(
                    searchTransactionsProvider(
                      TxSearchParams(
                        query: _query,
                        type: _filter,
                        range: _range,
                        walletId: _selectedWalletId,
                        categoryId: _selectedCategoryId,
                        needWant: _needWant,
                        matchedCategoryIds: matchedCategoryIds,
                      ),
                    ),
                  )
                : (_range == null
                      ? ref.watch(transactionsProvider)
                      : ref.watch(rangeTransactionsProvider(_range!))))
            .unwrapPrevious();

    return Scaffold(
      appBar: pageAppBar(
        context,
        title: Text(context.tr('Transactions')),
        actions: [
          IconButton(
            tooltip: context.tr('Cashflow Calendar'),
            icon: AppDuotoneIcon(
              PhosphorIconsDuotone.calendarBlank,
              size: 22,
              color: (_showCalendar || _selectedDay != null)
                  ? AppColors.mistyDockActive
                  : Colors.white,
            ),
            onPressed: () => setState(() {
              _showCalendar = !_showCalendar;
              if (!_showCalendar) _selectedDay = null;
            }),
          ),
          IconButton(
            tooltip: context.tr('Filter by date range'),
            icon: Icon(
              Icons.date_range_rounded,
              color: _range == null ? Colors.white : AppColors.mistyDockActive,
            ),
            onPressed: _pickRange,
          ),
          PopupMenuButton<String>(
            tooltip: context.tr('Export'),
            icon: const AppDuotoneIcon(
              PhosphorIconsDuotone.fileText,
              size: 22,
              color: Colors.white,
            ),
            onSelected: (choice) {
              if (choice == 'pdf') {
                showReportDialog(context);
              } else if (choice == 'csv') {
                showCsvExportDialog(context, ref);
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem<String>(
                value: 'pdf',
                child: Row(
                  children: [
                    AppDuotoneIcon(
                      PhosphorIconsDuotone.filePdf,
                      size: 18,
                      color: colors.expense,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ctx.tr('Export PDF report'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem<String>(
                value: 'csv',
                child: Row(
                  children: [
                    AppDuotoneIcon(
                      PhosphorIconsDuotone.table,
                      size: 18,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        ctx.tr('Export transactions (CSV)'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: Center(
          child: _range != null
              ? InputChip(
                  avatar: const AppDuotoneIcon(
                    PhosphorIconsDuotone.calendarDots,
                    size: 17,
                    color: Colors.white,
                  ),
                  label: Text(
                    '${shortDate(_range!.start)} - ${shortDate(_range!.end)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  deleteIconColor: Colors.white.withValues(alpha: 0.85),
                  backgroundColor: Colors.white.withValues(alpha: 0.16),
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.30)),
                  onDeleted: () => setState(() => _range = null),
                )
              : isSearching
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        context.tr('Searching across all dates'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                )
              : const PeriodSwitcher(onDark: true),
        ),
        bottomHeight: 44,
      ),
      body: BotanicalBackgroundSheet(
        child: txAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(
            child: Text(
              context.tr('Could not load data: {error}', {'error': e}),
            ),
          ),
          data: (txs) {
            final shown = txs.where((t) {
              if (!isSearching && _filter != null && t.type != _filter) {
                return false;
              }
              if (_selectedWalletId != null &&
                  t.walletId != _selectedWalletId &&
                  t.toWalletId != _selectedWalletId) {
                return false;
              }
              if (_selectedCategoryId != null &&
                  t.categoryId != _selectedCategoryId) {
                return false;
              }
              if (_needWant != null && t.needWant != _needWant) {
                return false;
              }
              if (_selectedDay != null &&
                  (t.date.year != _selectedDay!.year ||
                      t.date.month != _selectedDay!.month ||
                      t.date.day != _selectedDay!.day)) {
                return false;
              }
              return true;
            }).toList();

            final totalIncome = shown
                .where((t) => t.type == TxType.income)
                .fold<int>(0, (a, t) => a + t.amount);
            final totalExpense = shown
                .where((t) => t.type == TxType.expense)
                .fold<int>(0, (a, t) => a + t.amount);
            final netFlow = totalIncome - totalExpense;

            // Kelompokkan per hari (urutan sudah dari terbaru).
            final groups = <DateTime, List<TransactionEntry>>{};
            for (final t in shown) {
              final day = DateTime(t.date.year, t.date.month, t.date.day);
              groups.putIfAbsent(day, () => []).add(t);
            }
            final groupEntries = groups.entries.toList(growable: false);

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        StaggeredFadeSlide(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              TextField(
                                controller: _searchController,
                                onChanged: _onSearchChanged,
                                decoration: appInput(
                                  context,
                                  hint: context.tr('Search transaction...'),
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.all(12),
                                    child: AppDuotoneIcon(
                                      PhosphorIconsDuotone.magnifyingGlass,
                                      size: 20,
                                      color: colors.textMuted,
                                    ),
                                  ),
                                  suffixIcon:
                                      (_query.isNotEmpty ||
                                          _searchController.text.isNotEmpty)
                                      ? IconButton(
                                          tooltip: context.tr('Clear search'),
                                          icon: Icon(
                                            Icons.close_rounded,
                                            color: colors.textMuted,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            _searchDebounce?.cancel();
                                            _searchController.clear();
                                            setState(() => _query = '');
                                          },
                                        )
                                      : null,
                                ),
                              ),
                              const SizedBox(height: 12),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    for (final f
                                        in <
                                          (
                                            String,
                                            TxType?,
                                            PhosphorDuotoneIconData,
                                          )
                                        >[
                                          (
                                            context.tr('All'),
                                            null,
                                            PhosphorIconsDuotone.funnel,
                                          ),
                                          (
                                            context.tr('Expense'),
                                            TxType.expense,
                                            PhosphorIconsDuotone.trendDown,
                                          ),
                                          (
                                            context.tr('Income'),
                                            TxType.income,
                                            PhosphorIconsDuotone.trendUp,
                                          ),
                                          (
                                            context.tr('Transfer'),
                                            TxType.transfer,
                                            PhosphorIconsDuotone
                                                .arrowsLeftRight,
                                          ),
                                        ])
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 8,
                                        ),
                                        child: AppChip(
                                          label: f.$1,
                                          duotoneIcon: f.$3,
                                          selected: _filter == f.$2,
                                          onSelected: () =>
                                              setState(() => _filter = f.$2),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    // Account filter button
                                    PopupMenuButton<String?>(
                                      tooltip: context.tr('Filter by account'),
                                      onSelected: (val) => setState(
                                        () => _selectedWalletId = val,
                                      ),
                                      itemBuilder: (context) => [
                                        PopupMenuItem<String?>(
                                          value: null,
                                          child: Text(
                                            context.tr('All Accounts'),
                                          ),
                                        ),
                                        for (final w in wallets.values)
                                          PopupMenuItem<String?>(
                                            value: w.id,
                                            child: Row(
                                              children: [
                                                if (w.id == _selectedWalletId)
                                                  Icon(
                                                    Icons.check,
                                                    size: 16,
                                                    color: colors.income,
                                                  )
                                                else
                                                  const SizedBox(width: 16),
                                                const SizedBox(width: 8),
                                                Text(context.tr(w.name)),
                                              ],
                                            ),
                                          ),
                                      ],
                                      child: _FilterDropdownChip(
                                        icon: PhosphorIconsDuotone.wallet,
                                        active: _selectedWalletId != null,
                                        label: _selectedWalletId == null
                                            ? context.tr('All Accounts')
                                            : (wallets[_selectedWalletId] !=
                                                      null
                                                  ? context.tr(
                                                      wallets[_selectedWalletId]!
                                                          .name,
                                                    )
                                                  : context.tr('All Accounts')),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Category filter button
                                    PopupMenuButton<String?>(
                                      tooltip: context.tr('Filter by category'),
                                      onSelected: (val) => setState(
                                        () => _selectedCategoryId = val,
                                      ),
                                      itemBuilder: (context) => [
                                        PopupMenuItem<String?>(
                                          value: null,
                                          child: Text(
                                            context.tr('All Categories'),
                                          ),
                                        ),
                                        for (final c in cats.values)
                                          PopupMenuItem<String?>(
                                            value: c.id,
                                            child: Row(
                                              children: [
                                                if (c.id == _selectedCategoryId)
                                                  Icon(
                                                    Icons.check,
                                                    size: 16,
                                                    color: colors.income,
                                                  )
                                                else
                                                  const SizedBox(width: 16),
                                                const SizedBox(width: 8),
                                                Text(context.tr(c.name)),
                                              ],
                                            ),
                                          ),
                                      ],
                                      child: _FilterDropdownChip(
                                        icon: PhosphorIconsDuotone.tag,
                                        active: _selectedCategoryId != null,
                                        label: _selectedCategoryId == null
                                            ? context.tr('All Categories')
                                            : (cats[_selectedCategoryId] != null
                                                  ? context.tr(
                                                      cats[_selectedCategoryId]!
                                                          .name,
                                                    )
                                                  : context.tr(
                                                      'All Categories',
                                                    )),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    // Need / Want filter button
                                    PopupMenuButton<NeedWant?>(
                                      tooltip: context.tr(
                                        'Filter by Need / Want',
                                      ),
                                      onSelected: (val) =>
                                          setState(() => _needWant = val),
                                      itemBuilder: (context) => [
                                        PopupMenuItem<NeedWant?>(
                                          value: null,
                                          child: Text(
                                            context.tr('All Needs & Wants'),
                                          ),
                                        ),
                                        PopupMenuItem<NeedWant?>(
                                          value: NeedWant.need,
                                          child: Row(
                                            children: [
                                              if (_needWant == NeedWant.need)
                                                Icon(
                                                  Icons.check,
                                                  size: 16,
                                                  color: colors.income,
                                                )
                                              else
                                                const SizedBox(width: 16),
                                              const SizedBox(width: 8),
                                              Text(context.tr('Needs')),
                                            ],
                                          ),
                                        ),
                                        PopupMenuItem<NeedWant?>(
                                          value: NeedWant.want,
                                          child: Row(
                                            children: [
                                              if (_needWant == NeedWant.want)
                                                Icon(
                                                  Icons.check,
                                                  size: 16,
                                                  color: colors.income,
                                                )
                                              else
                                                const SizedBox(width: 16),
                                              const SizedBox(width: 8),
                                              Text(context.tr('Wants')),
                                            ],
                                          ),
                                        ),
                                      ],
                                      child: _FilterDropdownChip(
                                        icon:
                                            PhosphorIconsDuotone.chartPieSlice,
                                        active: _needWant != null,
                                        label: _needWant == null
                                            ? context.tr('Need / Want')
                                            : context.tr(
                                                _needWant == NeedWant.need
                                                    ? 'Needs'
                                                    : 'Wants',
                                              ),
                                      ),
                                    ),
                                    if (_hasAnyFilter) ...[
                                      const SizedBox(width: 8),
                                      TactilePressSurface(
                                        pressedScale: 0.95,
                                        child: InkWell(
                                          onTap: _clearAllFilters,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 6,
                                            ),
                                            decoration: BoxDecoration(
                                              color: colors.expense.withValues(
                                                alpha: 0.12,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                              border: Border.all(
                                                color: colors.expense
                                                    .withValues(alpha: 0.38),
                                                width: 0.9,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(
                                                  Icons.close_rounded,
                                                  size: 14,
                                                  color: colors.expense,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  context.tr('Clear filters'),
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: colors.expense,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_showCalendar) ...[
                          const SizedBox(height: 12),
                          StaggeredFadeSlide(
                            delay: const Duration(milliseconds: 50),
                            child: _CashflowCalendarCard(
                              period: period,
                              txs: txs,
                              selectedDay: _selectedDay,
                              onSelectDay: (day) => setState(() {
                                if (_selectedDay != null &&
                                    day != null &&
                                    _selectedDay!.year == day.year &&
                                    _selectedDay!.month == day.month &&
                                    _selectedDay!.day == day.day) {
                                  _selectedDay = null;
                                } else {
                                  _selectedDay = day;
                                }
                              }),
                            ),
                          ),
                        ],
                        const SizedBox(height: 14),
                        _PeriodFlowSummaryCard(
                          totalIncome: totalIncome,
                          totalExpense: totalExpense,
                          netFlow: netFlow,
                          txCount: shown.length,
                        ),
                      ],
                    ),
                  ),
                ),
                if (txs.isEmpty && !_hasAnyFilter)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                    sliver: SliverToBoxAdapter(
                      child: StaggeredFadeSlide(
                        delay: const Duration(milliseconds: 160),
                        child: EmptyStateCard(
                          title: context.tr(
                            'Start recording your first transaction!',
                          ),
                          subtitle: context.tr(
                            'Every small transaction brings you closer to your financial goals.',
                          ),
                          actionLabel: context.tr('Add transaction'),
                          onAction: () => showTransactionForm(context),
                        ),
                      ),
                    ),
                  )
                else if (shown.isEmpty)
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
                    sliver: SliverToBoxAdapter(
                      child: StaggeredFadeSlide(
                        delay: const Duration(milliseconds: 160),
                        child: EmptyStateCard(
                          illustrationAsset:
                              'assets/new_asset/expression/expression_08.png',
                          icon: Icons.search_off_rounded,
                          title: context.tr('No matching transactions.'),
                          subtitle: context.tr(
                            'Try adjusting your search keywords or active filters.',
                          ),
                          actionLabel: context.tr('Clear filters'),
                          onAction: _clearAllFilters,
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 96),
                    sliver: SliverList.builder(
                      itemCount: groupEntries.length,
                      itemBuilder: (context, index) {
                        final entry = groupEntries[index];
                        final dayIncome = entry.value
                            .where((t) => t.type == TxType.income)
                            .fold<int>(0, (s, t) => s + t.amount);
                        final dayExpense = entry.value
                            .where((t) => t.type == TxType.expense)
                            .fold<int>(0, (s, t) => s + t.amount);
                        final hasDayNet = dayIncome > 0 || dayExpense > 0;
                        final netDay = dayIncome - dayExpense;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 20,
                                bottom: 8,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    dayHeader(entry.key),
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge
                                        ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: colors.textMuted,
                                        ),
                                  ),
                                  const Spacer(),
                                  if (hasDayNet)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color:
                                            (netDay >= 0
                                                    ? colors.income
                                                    : colors.expense)
                                                .withValues(alpha: 0.10),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${netDay >= 0 ? '+' : '-'}${rupiah(netDay.abs())}',
                                        style: context.moneyStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: netDay >= 0
                                              ? colors.income
                                              : colors.expense,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            TransactionGroupCard(
                              children: [
                                for (final t in entry.value)
                                  TransactionTile(
                                    entry: t,
                                    category: cats[t.categoryId],
                                    wallet: t.walletId != null
                                        ? wallets[t.walletId!]
                                        : null,
                                    toWallet: t.toWalletId != null
                                        ? wallets[t.toWalletId!]
                                        : null,
                                    trailingNote: timeLabel(t.createdAt),
                                    onTap: () =>
                                        showTransactionForm(context, entry: t),
                                    onLongPress: () =>
                                        showDuplicateTransactionForm(
                                          context,
                                          t,
                                        ),
                                  ),
                              ],
                            ),
                          ],
                        );
                      },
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

class _FilterDropdownChip extends StatelessWidget {
  const _FilterDropdownChip({
    required this.icon,
    required this.label,
    required this.active,
  });

  final PhosphorDuotoneIconData icon;
  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final fgColor = active ? colors.primary : colors.textPrimary;
    return TactilePressSurface(
      pressedScale: 0.95,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? colors.featuredSurface : colors.glassSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: active ? colors.primary : colors.glassBorder,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppDuotoneIcon(
              icon,
              size: 15,
              color: active ? colors.primary : colors.accentSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: fgColor,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              size: 16,
              color: active ? colors.primary : colors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}

class _PeriodFlowSummaryCard extends StatelessWidget {
  const _PeriodFlowSummaryCard({
    required this.totalIncome,
    required this.totalExpense,
    required this.netFlow,
    required this.txCount,
  });

  final int totalIncome;
  final int totalExpense;
  final int netFlow;
  final int txCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: StaggeredFadeSlide(
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.income,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              context.tr('Total Income'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AnimatedMoneyCounter(
                        amount: totalIncome,
                        duration: const Duration(milliseconds: 700),
                        style: context.moneyStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: colors.income,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: StaggeredFadeSlide(
                delay: const Duration(milliseconds: 80),
                child: AppCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: colors.expense,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              context.tr('Total Expense'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: colors.textMuted,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      AnimatedMoneyCounter(
                        amount: totalExpense,
                        duration: const Duration(milliseconds: 700),
                        style: context.moneyStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: colors.expense,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        StaggeredFadeSlide(
          delay: const Duration(milliseconds: 150),
          child: AppCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                AppDuotoneIcon(
                  PhosphorIconsDuotone.receipt,
                  size: 15,
                  color: colors.textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  txCount == 1
                      ? context.tr('1 transaction')
                      : context.tr('{count} transactions', {'count': txCount}),
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                Text(
                  '${context.tr('Net flow')}: ',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${netFlow >= 0 ? '+' : '-'}${rupiah(netFlow.abs())}',
                  style: context.moneyStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: netFlow >= 0 ? colors.income : colors.expense,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Kartu kalender arus kas interaktif yang hanya di-render saat diaktifkan pengguna (on-demand).
class _CashflowCalendarCard extends StatelessWidget {
  const _CashflowCalendarCard({
    required this.period,
    required this.txs,
    required this.selectedDay,
    required this.onSelectDay,
  });

  final Period period;
  final List<TransactionEntry> txs;
  final DateTime? selectedDay;
  final ValueChanged<DateTime?> onSelectDay;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final isId = AppLocale.code == 'id';
    final weekdays = isId
        ? const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min']
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    // Petakan total pemasukan & pengeluaran per tanggal di periode aktif
    final dailyIncome = <DateTime, int>{};
    final dailyExpense = <DateTime, int>{};
    for (final t in txs) {
      final d = DateTime(t.date.year, t.date.month, t.date.day);
      if (t.type == TxType.income) {
        dailyIncome[d] = (dailyIncome[d] ?? 0) + t.amount;
      } else if (t.type == TxType.expense) {
        dailyExpense[d] = (dailyExpense[d] ?? 0) + t.amount;
      }
    }

    // Daftar seluruh hari dalam periode
    final days = <DateTime>[];
    var cursor = DateTime(
      period.start.year,
      period.start.month,
      period.start.day,
    );
    final end = DateTime(period.end.year, period.end.month, period.end.day);
    while (cursor.isBefore(end)) {
      days.add(cursor);
      cursor = cursor.add(const Duration(days: 1));
    }

    final leadingEmpty = days.isEmpty ? 0 : (days.first.weekday - 1);
    final totalCells = leadingEmpty + days.length;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: colors.primary.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: AppDuotoneIcon(
                  PhosphorIconsDuotone.calendarDots,
                  size: 16,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('Cashflow Calendar'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                  ),
                ),
              ),
              if (selectedDay != null)
                InkWell(
                  onTap: () => onSelectDay(null),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primary.withValues(
                        alpha: colors.isDark ? 0.25 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: colors.isDark
                            ? AppColors.mistyDockActive.withValues(alpha: 0.5)
                            : colors.primary,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          shortDate(selectedDay!),
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: colors.isDark
                                ? AppColors.mistyDockActive
                                : colors.primary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.close_rounded,
                          size: 12,
                          color: colors.isDark
                              ? AppColors.mistyDockActive
                              : colors.primary,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text(
                  context.tr('Tap a date to filter'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: colors.textMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final w in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      w,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w600,
                        color: colors.textMuted,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: totalCells,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, idx) {
              if (idx < leadingEmpty) {
                return const SizedBox.shrink();
              }
              final date = days[idx - leadingEmpty];
              final inc = dailyIncome[date] ?? 0;
              final exp = dailyExpense[date] ?? 0;
              final isSelected =
                  selectedDay != null &&
                  selectedDay!.year == date.year &&
                  selectedDay!.month == date.month &&
                  selectedDay!.day == date.day;
              final isToday = date == today;

              return InkWell(
                onTap: () => onSelectDay(date),
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected
                        ? colors.primary.withValues(
                            alpha: colors.isDark ? 0.30 : 0.14,
                          )
                        : (inc > 0 || exp > 0)
                        ? colors.surfaceContainer.withValues(
                            alpha: colors.isDark ? 0.65 : 0.90,
                          )
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                    border: isSelected
                        ? Border.all(
                            color: colors.isDark
                                ? AppColors.mistyDockActive
                                : colors.primary,
                            width: 1.5,
                          )
                        : isToday
                        ? Border.all(
                            color: colors.accentSecondary.withValues(
                              alpha: 0.75,
                            ),
                            width: 1.2,
                          )
                        : (inc > 0 || exp > 0)
                        ? Border.all(
                            color: colors.borderOutline.withValues(
                              alpha: colors.isDark ? 0.45 : 1.0,
                            ),
                            width: 0.8,
                          )
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${date.day}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: isSelected || isToday
                              ? FontWeight.w800
                              : FontWeight.w600,
                          color: isSelected
                              ? (colors.isDark
                                    ? AppColors.mistyDockActive
                                    : colors.primary)
                              : isToday
                              ? (colors.isDark
                                    ? AppColors.mistyDockActive
                                    : colors.accentSecondary)
                              : (inc > 0 || exp > 0)
                              ? colors.textPrimary
                              : colors.textMuted,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (inc > 0)
                            Container(
                              width: 5.5,
                              height: 5.5,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: colors.income,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.income.withValues(alpha: 0.4),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                          if (exp > 0)
                            Container(
                              width: 5.5,
                              height: 5.5,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 1.5,
                              ),
                              decoration: BoxDecoration(
                                color: colors.expense,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: colors.expense.withValues(
                                      alpha: 0.4,
                                    ),
                                    blurRadius: 3,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
