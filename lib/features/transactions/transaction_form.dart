/// Form bottom sheet untuk menambah atau mengubah transaksi ([TransactionForm]),
/// mendukung pemasukan, pengeluaran, dan transfer antar dompet, lengkap dengan template cepat,
/// kalkulator mini, lampiran foto struk, dan label Kebutuhan/Keinginan.
library;

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:phosphor_glyphs/phosphor_glyphs.dart';

import '../../core/calculator_sheet.dart';
import '../../core/format.dart';
import '../../core/icons.dart';
import '../../core/l10n.dart';
import '../../core/period.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_database.dart';
import '../../data/budget_rule.dart';
import '../../data/providers.dart';
import '../../data/prefs.dart';
import '../../data/feature_prefs.dart';
import '../../data/feature_providers.dart';
import '../../data/module_prefs.dart';
import '../../data/notifications.dart';
import '../../data/receipt_ocr_service.dart';
import '../../data/tables.dart' show FundRole, NeedWant, TxType;

enum _TxFormAction { duplicate }

/// Menyelesaikan pasangan dompet asal dan tujuan untuk mode Transfer agar pilihan
/// bawaan yang tampak aktif pada chip selalu sinkron saat disimpan.
({String? fromId, String? toId}) resolveTransferWallets(
  List<Wallet> wallets, {
  String? walletId,
  String? toWalletId,
}) {
  if (wallets.isEmpty) return (fromId: null, toId: null);
  final hasWallet = walletId != null && wallets.any((w) => w.id == walletId);
  final fromId = hasWallet ? walletId : wallets.first.id;
  final hasTo = toWalletId != null && wallets.any((w) => w.id == toWalletId);
  final toId = hasTo
      ? toWalletId
      : wallets.where((w) => w.id != fromId).firstOrNull?.id;
  return (fromId: fromId, toId: toId);
}

/// Buka form tambah transaksi baru hasil duplikasi dari [entry] untuk hari ini.
Future<void> showDuplicateTransactionForm(
  BuildContext context,
  TransactionEntry entry,
) {
  return showTransactionForm(
    context,
    initialType: entry.type,
    initialAmount: entry.amount,
    initialCategoryId: entry.categoryId,
    initialWalletId: entry.walletId,
    initialToWalletId: entry.toWalletId,
    initialNeedWant: entry.needWant,
    initialNote: entry.note,
    initialDate: DateTime.now(),
  );
}

/// Buka form tambah transaksi, atau ubah jika [entry] diisi.
Future<void> showTransactionForm(
  BuildContext context, {
  TransactionEntry? entry,
  TxType? initialType,
  int? initialAmount,
  String? initialCategoryId,
  String? initialNote,
  String? initialReceiptPath,
  String? initialWalletId,
  String? initialToWalletId,
  NeedWant? initialNeedWant,
  DateTime? initialDate,
}) async {
  final action = await showModalBottomSheet<_TxFormAction>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => TransactionForm(
      entry: entry,
      initialType: initialType,
      initialAmount: initialAmount,
      initialCategoryId: initialCategoryId,
      initialNote: initialNote,
      initialReceiptPath: initialReceiptPath,
      initialWalletId: initialWalletId,
      initialToWalletId: initialToWalletId,
      initialNeedWant: initialNeedWant,
      initialDate: initialDate,
    ),
  );
  if (action == _TxFormAction.duplicate && entry != null && context.mounted) {
    await showDuplicateTransactionForm(context, entry);
  }
}

/// Widget form input/edit transaksi di dalam modal bottom sheet.
class TransactionForm extends ConsumerStatefulWidget {
  const TransactionForm({
    super.key,
    this.entry,
    this.initialType,
    this.initialAmount,
    this.initialCategoryId,
    this.initialNote,
    this.initialReceiptPath,
    this.initialWalletId,
    this.initialToWalletId,
    this.initialNeedWant,
    this.initialDate,
  });

  final TransactionEntry? entry;
  final TxType? initialType;
  final int? initialAmount;
  final String? initialCategoryId;
  final String? initialNote;
  final String? initialReceiptPath;
  final String? initialWalletId;
  final String? initialToWalletId;
  final NeedWant? initialNeedWant;
  final DateTime? initialDate;

  @override
  ConsumerState<TransactionForm> createState() => _TransactionFormState();
}

class _TransactionFormState extends ConsumerState<TransactionForm> {
  late TxType _type;
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late final TextEditingController _fee;
  String? _categoryId;
  String? _walletId;
  String? _toWalletId;
  late DateTime _date;
  String? _receiptPath;
  NeedWant? _needWant;
  FundRole? _fundRole;
  String? _error;
  Map<String, int> _usage = const {};
  bool _showMoreDetails = false;
  bool _showAdminFee = false;
  bool _isScanningReceipt = false;

  @override
  void initState() {
    super.initState();
    final e = widget.entry;
    final isEdit = e != null;
    final now = DateTime.now();
    final isNotToday = e != null && (e.date.year != now.year || e.date.month != now.month || e.date.day != now.day);
    final hasReceipt = (e?.receiptPath != null) || (widget.initialReceiptPath != null);
    final hasNeedWant = (e?.needWant ?? widget.initialNeedWant) != null;

    _showMoreDetails = (isEdit && (isNotToday || hasReceipt || hasNeedWant)) ||
        (!isEdit && widget.initialNeedWant != null);
    _showAdminFee = false;
    _type = e?.type ?? widget.initialType ?? TxType.expense;
    _amount = TextEditingController(
      text: e != null
          ? formatThousands(e.amount)
          : (widget.initialAmount != null && widget.initialAmount! > 0
              ? formatThousands(widget.initialAmount!)
              : ''),
    );
    _note = TextEditingController(text: e?.note ?? widget.initialNote ?? '');
    _fee = TextEditingController();
    _categoryId = e?.categoryId ?? widget.initialCategoryId;
    _walletId = e?.walletId ?? widget.initialWalletId;
    _toWalletId = e?.toWalletId ?? widget.initialToWalletId;
    _date = e?.date ?? widget.initialDate ?? DateTime.now();
    _receiptPath = e?.receiptPath ?? widget.initialReceiptPath;
    _needWant = e?.needWant ?? widget.initialNeedWant;
    _fundRole = e?.fundRole;

    ref.read(databaseProvider).categoryUsageCounts().then((u) {
      if (mounted) setState(() => _usage = u);
    });
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    _fee.dispose();
    super.dispose();
  }

  FundRole _effectiveFundRole(List<Wallet> wallets) {
    if (_fundRole != null) return _fundRole!;
    final targetId = _walletId ?? (wallets.isNotEmpty ? wallets.first.id : null);
    if (targetId == null) return FundRole.cashflow;
    for (final w in wallets) {
      if (w.id == targetId) return w.fundRole;
    }
    return FundRole.cashflow;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _openCalculator() async {
    final current = parseAmount(_amount.text);
    final result = await showCalculatorSheet(
      context,
      initialValue: current > 0 ? current : null,
    );
    if (result != null && result > 0) {
      setState(() {
        _amount.text = formatThousands(result);
        _error = null;
      });
    }
  }

  Future<void> _pickReceipt(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );
      if (picked == null || !mounted) return;
      setState(() {
        _receiptPath = picked.path;
        _isScanningReceipt = true;
      });
      try {
        final ocr = await ReceiptOcrService.parseReceiptImage(picked.path);
        if (!mounted || ocr == null) return;
        var detectedAmount = false;
        setState(() {
          if (ocr.amount != null &&
              ocr.amount! > 0 &&
              parseAmount(_amount.text) == 0) {
            _amount.text = formatThousands(ocr.amount!);
            detectedAmount = true;
          }
          if (_note.text.trim().isEmpty &&
              ocr.note != null &&
              ocr.note!.isNotEmpty) {
            _note.text = ocr.note!;
          }
          if (_categoryId == null &&
              ocr.categoryId != null &&
              ocr.type == _type) {
            _categoryId = ocr.categoryId;
          }
        });
        if (detectedAmount) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(context.tr('Receipt amount detected'))),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isScanningReceipt = false);
        }
      }
    } catch (e) {
      debugPrint('Error picking receipt image: $e');
    }
  }

  void _showReceiptPreview(BuildContext context, String path) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: InteractiveViewer(
                child: Image.file(
                  File(path),
                  fit: BoxFit.contain,
                ),
              ),
            ),
            IconButton.filled(
              icon: const Icon(Icons.close, color: Colors.white),
              style: IconButton.styleFrom(backgroundColor: Colors.black54),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }


  void _applyTemplate(TxTemplate t) {
    setState(() {
      _type = t.type;
      _amount.text = formatThousands(t.amount);
      _note.text = t.note;
      _categoryId = t.categoryId;
      _walletId = t.walletId ?? _walletId;
      _needWant = t.needWant;
      if (t.needWant != null) {
        _showMoreDetails = true;
      }
      _error = null;
    });
  }

  Future<void> _saveAsTemplate() async {
    final amount = parseAmount(_amount.text);
    if (amount <= 0 || _categoryId == null) {
      setState(() => _error = context.tr('Fill in the amount and category first.'));
      return;
    }
    final controller = TextEditingController(
      text: _note.text.trim().isEmpty ? '' : _note.text.trim(),
    );
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Save as template')),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: appInput(context, label: context.tr('Template name')),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: Text(context.tr('Save')),
          ),
        ],
      ),
    );
    if (name == null || name.isEmpty) return;
    await ref.read(databaseProvider).addTemplate(
          name: name,
          type: _type,
          amount: amount,
          categoryId: _categoryId!,
          walletId: _walletId,
          needWant: _type == TxType.expense ? _needWant : null,
          note: _note.text.trim(),
        );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.tr('Template saved.'))),
      );
    }
  }

  Future<void> _confirmDeleteTemplate(TxTemplate t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Delete template?')),
        content: Text(
          context.tr('Remove "{name}" from your saved templates?', {
            'name': context.tr(t.name),
          }),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(context.tr('Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: ctx.themeColors.expense),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(context.tr('Delete')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(databaseProvider).deleteTemplate(t.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Template deleted.'))),
        );
      }
    }
  }

  Future<void> _save() async {
    final amount = parseAmount(_amount.text);
    if (amount <= 0) {
      setState(() => _error = context.tr('Amount must be greater than 0.'));
      return;
    }

    final db = ref.read(databaseProvider);
    final day = DateTime(_date.year, _date.month, _date.day);
    final e = widget.entry;
    final feeAmount = parseAmount(_fee.text);

    if (_type == TxType.transfer) {
      final activeWallets = ref.read(walletsProvider).value ?? const [];
      final resolved = resolveTransferWallets(
        activeWallets,
        walletId: _walletId,
        toWalletId: _toWalletId,
      );
      final fromWalletId = resolved.fromId;
      final toWalletId = resolved.toId;

      if (fromWalletId == null || toWalletId == null) {
        setState(() => _error = context.tr('Please choose source and destination wallets.'));
        return;
      }
      if (fromWalletId == toWalletId) {
        setState(() => _error = context.tr('Source and destination wallets must be different.'));
        return;
      }

      if (e == null) {
        await db.transferBetweenWallets(
          amount: amount,
          fromWalletId: fromWalletId,
          toWalletId: toWalletId,
          date: day,
          note: _note.text.trim(),
          receiptPath: _receiptPath,
        );
        if (feeAmount > 0) {
          final toWalletName = activeWallets
              .where((w) => w.id == toWalletId)
              .firstOrNull
              ?.name ?? '';
          await db.addTransaction(
            amount: feeAmount,
            type: TxType.expense,
            categoryId: 'cat-exp-admin',
            date: day,
            walletId: fromWalletId,
            note: trG('Admin fee: transfer to {wallet}', {
              'wallet': toWalletName.isNotEmpty ? trG(toWalletName) : trG('Destination'),
            }),
          );
        }
      } else {
        await db.updateTransaction(
          e.id,
          amount: amount,
          type: TxType.transfer,
          categoryId: 'cat-tra-transfer',
          date: day,
          note: _note.text.trim(),
          walletId: fromWalletId,
          toWalletId: toWalletId,
          receiptPath: _receiptPath,
          clearReceipt: _receiptPath == null,
          clearNeedWant: true,
        );
      }
    } else {
      final activeCats = ref.read(categoriesProvider).value;
      final effectiveCategoryId = activeCats == null
          ? _categoryId
          : (activeCats.any((c) => c.id == _categoryId && c.type == _type)
              ? _categoryId
              : null);
      if (effectiveCategoryId == null) {
        setState(() => _error = context.tr('Please choose a category.'));
        return;
      }

      final activeWallets = ref.read(walletsProvider).value ?? const [];
      final defaultWalletId = activeWallets.isNotEmpty ? activeWallets.first.id : 'wallet-main';
      final actualWalletId = _walletId ?? defaultWalletId;
      final effectiveRole = _effectiveFundRole(activeWallets);

      if (e == null) {
        await db.addTransaction(
          amount: amount,
          type: _type,
          categoryId: effectiveCategoryId,
          date: day,
          note: _note.text.trim(),
          walletId: actualWalletId,
          receiptPath: _receiptPath,
          needWant: _type == TxType.expense ? _needWant : null,
          fundRole: effectiveRole,
        );
        if (_type == TxType.expense && feeAmount > 0) {
          final cat = (activeCats ?? const <Category>[])
              .where((c) => c.id == effectiveCategoryId)
              .firstOrNull;
          final catName = cat?.name ?? 'Expense';
          final noteContext = _note.text.trim().isNotEmpty
              ? _note.text.trim()
              : trG(catName);
          await db.addTransaction(
            amount: feeAmount,
            type: TxType.expense,
            categoryId: 'cat-exp-admin',
            date: day,
            walletId: actualWalletId,
            note: trG('Admin fee: {context}', {'context': noteContext}),
            fundRole: effectiveRole,
          );
        }
      } else {
        await db.updateTransaction(
          e.id,
          amount: amount,
          type: _type,
          categoryId: effectiveCategoryId,
          date: day,
          note: _note.text.trim(),
          walletId: actualWalletId,
          receiptPath: _receiptPath,
          clearReceipt: _receiptPath == null,
          needWant: _type == TxType.expense ? _needWant : null,
          clearNeedWant: _type != TxType.expense || _needWant == null,
          fundRole: effectiveRole,
        );
      }
    }

    final savedWallets = ref.read(walletsProvider).value ?? const [];
    final savedAsCashflow = _effectiveFundRole(savedWallets) == FundRole.cashflow;
    if (_type == TxType.expense && savedAsCashflow && _categoryId != null && ref.read(featurePrefsProvider).budgetAlerts) {
      final cats = ref.read(categoriesProvider).maybeWhen(
            data: (list) => list,
            orElse: () => const <Category>[],
          );
      final cat = cats.where((c) => c.id == _categoryId).firstOrNull;
      final appPrefs = ref.read(appPrefsProvider);
      final txPeriod = Period.containing(
        appPrefs.periodType,
        day,
        firstDayOfWeek: appPrefs.firstDayOfWeek,
        firstDayOfMonth: appPrefs.firstDayOfMonth,
      );
      await checkBudgetAfterExpense(
        db: db,
        prefs: ref.read(sharedPreferencesProvider),
        periodType: appPrefs.periodType,
        categoryId: _categoryId!,
        categoryName: cat?.name ?? 'Uncategorized',
        date: day,
        firstDayOfWeek: appPrefs.firstDayOfWeek,
        firstDayOfMonth: appPrefs.firstDayOfMonth,
        rolloverEnabled: ref.read(featurePrefsProvider).rollover,
        totalBudgetPool: ref.read(budgetRuleProvider).getTotalBudget(txPeriod.key),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.tr('Delete this transaction?')),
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
    if (ok != true) return;
    final id = widget.entry!.id;
    final db = ref.read(databaseProvider);
    await db.deleteTransaction(id);
    if (mounted) Navigator.pop(context);
    showUndoSnackBar(
      message: trG('Transaction deleted'),
      onUndo: () async {
        await db.restoreTransaction(id);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final wallets = ref.watch(walletsProvider).maybeWhen(
          data: (list) => list,
          orElse: () => const <Wallet>[],
        );
    final cats = ref.watch(categoriesProvider).maybeWhen(
          data: (list) => list.where((c) => c.type == _type).toList(),
          orElse: () => <Category>[],
        )
      ..sort((a, b) {
        final byUsage = (_usage[b.id] ?? 0).compareTo(_usage[a.id] ?? 0);
        return byUsage != 0 ? byUsage : a.name.compareTo(b.name);
      });
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isEdit = widget.entry != null;
    final templates = ref.watch(templatesProvider).maybeWhen(
          data: (list) => list,
          orElse: () => const <TxTemplate>[],
        );
    final transferEnabled =
        ref.watch(modulePrefsProvider.select((m) => m.transfer));
    final showTransferSegment = transferEnabled || _type == TxType.transfer;
    final walletBalances = ref.watch(walletBalancesProvider);
    final hideBalance = ref.watch(hideBalanceProvider);
    final resolvedTransfer = resolveTransferWallets(
      wallets,
      walletId: _walletId,
      toWalletId: _toWalletId,
    );

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                AppDuotoneIcon(
                  isEdit ? PhosphorIconsDuotone.pencilSimple : PhosphorIconsDuotone.plusCircle,
                  size: 24,
                  color: colors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    context.tr(isEdit ? 'Edit transaction' : 'Add transaction'),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                if (isEdit) ...[
                  IconButton(
                    icon: Icon(Icons.copy_rounded, color: colors.accentSecondary),
                    tooltip: context.tr('Record again'),
                    onPressed: () => Navigator.pop(context, _TxFormAction.duplicate),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: colors.expense),
                    tooltip: context.tr('Delete transaction'),
                    onPressed: _delete,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            if (widget.entry == null && templates.isNotEmpty) ...[
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final t in templates)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: GestureDetector(
                          onLongPress: () => _confirmDeleteTemplate(t),
                          child: InputChip(
                            avatar: Icon(Icons.flash_on, size: 16, color: colors.highlightGold),
                            label: Text(context.tr(t.name)),
                            backgroundColor: colors.surfaceContainer.withValues(
                              alpha: colors.isDark ? 0.65 : 1.0,
                            ),
                            side: BorderSide(
                              color: colors.isDark
                                  ? AppColors.dewMint.withValues(alpha: 0.18)
                                  : colors.inputBorder,
                            ),
                            labelStyle: TextStyle(fontWeight: FontWeight.w700, color: colors.textPrimary),
                            deleteIcon: Icon(Icons.close, size: 15, color: colors.textMuted),
                            deleteButtonTooltipMessage: context.tr('Delete template'),
                            onDeleted: () => _confirmDeleteTemplate(t),
                            onPressed: () => _applyTemplate(t),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            SegmentedButton<TxType>(
              segments: [
                ButtonSegment(
                  value: TxType.expense,
                  label: Text(context.tr('Expense')),
                ),
                ButtonSegment(
                  value: TxType.income,
                  label: Text(context.tr('Income')),
                ),
                if (showTransferSegment)
                  ButtonSegment(
                    value: TxType.transfer,
                    label: Text(context.tr('Transfer')),
                  ),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _categoryId = null;
                _error = null;
              }),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: amountFormatters(),
              style: context.moneyStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: _type == TxType.expense
                    ? colors.expense
                    : (_type == TxType.income ? colors.income : colors.transfer),
              ),
              decoration: appInput(
                context,
                label: context.tr('Amount'),
                prefixText: currencyInputPrefix,
                suffixIcon: IconButton(
                  icon: AppDuotoneIcon(
                    PhosphorIconsDuotone.calculator,
                    size: 22,
                    color: colors.accentSecondary,
                  ),
                  tooltip: context.tr('Calculator'),
                  onPressed: _openCalculator,
                ),
              ),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _QuickAmountChip(
                    label: '+000',
                    onTap: () {
                      final cur = parseAmount(_amount.text);
                      if (cur == 0) {
                        _amount.text = formatThousands(1000);
                      } else if (cur <= 999999999) {
                        _amount.text = formatThousands(cur * 1000);
                      }
                      setState(() => _error = null);
                    },
                  ),
                  for (final chip in currencyQuickChips()) ...[
                    const SizedBox(width: 6),
                    _QuickAmountChip(
                      label: chip.label,
                      onTap: () {
                        final cur = parseAmount(_amount.text);
                        _amount.text = formatThousands(cur + chip.amount);
                        setState(() => _error = null);
                      },
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),


            // Core Selection: Transfer vs Income/Expense
            if (_type == TxType.transfer) ...[
              Text(context.tr('From Wallet / Account'), style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final w in wallets)
                    AppChip(
                      icon: iconFor(w.icon),
                      categoryKey: w.icon,
                      label: context.tr(w.name),
                      subtitle: hideBalance ? null : compactRupiah(walletBalances[w.id] ?? 0),
                      selected: resolvedTransfer.fromId == w.id,
                      onSelected: () => setState(() {
                        _walletId = w.id;
                        _error = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(context.tr('To Wallet / Account'), style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final w in wallets)
                    AppChip(
                      icon: iconFor(w.icon),
                      categoryKey: w.icon,
                      label: context.tr(w.name),
                      subtitle: hideBalance ? null : compactRupiah(walletBalances[w.id] ?? 0),
                      selected: resolvedTransfer.toId == w.id,
                      onSelected: () => setState(() {
                        _toWalletId = w.id;
                        _error = null;
                      }),
                    ),
                ],
              ),
              if (!isEdit) ...[
                const SizedBox(height: 12),
                if (!_showAdminFee && parseAmount(_fee.text) == 0)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                      onPressed: () => setState(() => _showAdminFee = true),
                      icon: Icon(Icons.add_circle_outline, size: 16, color: context.themeColors.primary),
                      label: Text(context.tr('+ Add admin fee'), style: TextStyle(color: context.themeColors.primary, fontSize: 13)),
                    ),
                  )
                else ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('Admin Fee (Optional)'), style: theme.textTheme.labelLarge),
                      TextButton(
                        style: TextButton.styleFrom(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                        ),
                        onPressed: () => setState(() {
                          _fee.clear();
                          _showAdminFee = false;
                        }),
                        child: Text(
                          parseAmount(_fee.text) > 0
                              ? context.tr('Free / {zero}', {'zero': rupiah(0)})
                              : context.tr('Hide admin fee'),
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _fee,
                    keyboardType: TextInputType.number,
                    inputFormatters: amountFormatters(),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      prefixText: currencyInputPrefix,
                      hintText: '0 (${context.tr("Free ({zero})", {"zero": rupiah(0)})})',
                      helperText: context.tr('Deducted from source wallet as an admin fee expense'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final opt in [
                        (amount: 0, label: context.tr('Free ({zero})', {'zero': rupiah(0)})),
                        for (final fee in AppCurrency.current.adminFees)
                          (amount: fee, label: rupiah(fee)),
                      ])
                        ActionChip(
                          label: Text(opt.label),
                          avatar: (opt.amount == 0 && parseAmount(_fee.text) == 0) ||
                                  (opt.amount > 0 && parseAmount(_fee.text) == opt.amount)
                              ? const Icon(Icons.check, size: 16)
                              : null,
                          onPressed: () {
                            setState(() {
                              if (opt.amount == 0) {
                                _fee.clear();
                              } else {
                                _fee.text = formatThousands(opt.amount);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ],
            ] else ...[
              Text(context.tr('Category'), style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final c in cats)
                    AppChip(
                      icon: iconFor(c.icon),
                      categoryKey: c.icon,
                      label: context.tr(c.name),
                      selected: _categoryId == c.id,
                      onSelected: () => setState(() => _categoryId = c.id),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                _type == TxType.expense
                    ? context.tr('Pay from (Wallet / Account)')
                    : context.tr('Deposit to (Wallet / Account)'),
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final w in wallets)
                    AppChip(
                      icon: iconFor(w.icon),
                      categoryKey: w.icon,
                      label: context.tr(w.name),
                      subtitle: hideBalance ? null : compactRupiah(walletBalances[w.id] ?? 0),
                      selected: (_walletId ?? (wallets.isNotEmpty ? wallets.first.id : '')) == w.id,
                      onSelected: () => setState(() {
                        _walletId = w.id;
                        _fundRole = w.fundRole;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(context.tr('Fund Mark'), style: theme.textTheme.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<FundRole>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: FundRole.cashflow,
                    icon: const Icon(Icons.sync_alt_rounded, size: 18),
                    label: Text(context.tr('Cashflow')),
                  ),
                  ButtonSegment(
                    value: FundRole.savings,
                    icon: const Icon(Icons.savings_outlined, size: 18),
                    label: Text(context.tr('Savings / Emergency')),
                  ),
                ],
                selected: {_effectiveFundRole(wallets)},
                onSelectionChanged: (s) => setState(() => _fundRole = s.first),
              ),
            ],

            const SizedBox(height: 16),
            TextField(
              controller: _note,
              textCapitalization: TextCapitalization.sentences,
              decoration: appInput(context, label: context.tr('Note (optional)')),
            ),
            const SizedBox(height: 14),
            InkWell(
              onTap: () => setState(() => _showMoreDetails = !_showMoreDetails),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                decoration: BoxDecoration(
                  color: colors.surfaceContainer.withValues(
                    alpha: colors.isDark ? 0.60 : 0.90,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _showMoreDetails
                        ? colors.primary.withValues(alpha: 0.55)
                        : (colors.isDark
                            ? AppColors.dewMint.withValues(alpha: 0.14)
                            : colors.borderOutline),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _showMoreDetails ? Icons.expand_less : Icons.tune_rounded,
                      size: 18,
                      color: colors.accentSecondary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _showMoreDetails
                          ? context.tr('Hide extra details')
                          : context.tr('More details (Date, receipt...)'),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.isDark ? AppColors.dewMint : colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            if (_showMoreDetails) ...[
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  color: colors.surfaceContainer.withValues(
                    alpha: colors.isDark ? 0.50 : 0.85,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.isDark
                        ? AppColors.dewMint.withValues(alpha: 0.14)
                        : colors.borderOutline,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                    leading: AppDuotoneIcon(
                      PhosphorIconsDuotone.calendarBlank,
                      size: 22,
                      color: colors.primary,
                    ),
                    title: Text(
                      dateLabel(_date),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: colors.textPrimary,
                      ),
                    ),
                    trailing: Icon(Icons.chevron_right, color: colors.textMuted),
                    onTap: _pickDate,
                  ),
                ),
              ),
              if (_type == TxType.expense) ...[
                const SizedBox(height: 16),
                Text(context.tr('Need or want?'), style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<NeedWant>(
                    emptySelectionAllowed: true,
                    showSelectedIcon: false,
                    segments: [
                      ButtonSegment(
                        value: NeedWant.need,
                        icon: const Icon(Icons.check_circle_outline, size: 16),
                        label: Text(context.tr('Need')),
                      ),
                      ButtonSegment(
                        value: NeedWant.want,
                        icon: const Icon(Icons.favorite_border, size: 16),
                        label: Text(context.tr('Want')),
                      ),
                    ],
                    selected: _needWant == null ? {} : {_needWant!},
                    onSelectionChanged: (s) => setState(() => _needWant = s.isEmpty ? null : s.first),
                  ),
                ),
                if (!isEdit) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('Admin Fee (Optional)'), style: theme.textTheme.labelLarge),
                      if (parseAmount(_fee.text) > 0)
                        TextButton(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () => setState(() => _fee.clear()),
                          child: Text(
                            context.tr('Free / {zero}', {'zero': rupiah(0)}),
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _fee,
                    keyboardType: TextInputType.number,
                    inputFormatters: amountFormatters(),
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      prefixText: currencyInputPrefix,
                      hintText: '0 (${context.tr("Free ({zero})", {"zero": rupiah(0)})})',
                      helperText: context.tr('Recorded as an additional admin fee expense'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final opt in [
                        (amount: 0, label: context.tr('Free ({zero})', {'zero': rupiah(0)})),
                        for (final fee in AppCurrency.current.expenseAdminFees)
                          (amount: fee, label: rupiah(fee)),
                      ])
                        ActionChip(
                          label: Text(opt.label),
                          avatar: (opt.amount == 0 && parseAmount(_fee.text) == 0) ||
                                  (opt.amount > 0 && parseAmount(_fee.text) == opt.amount)
                              ? const Icon(Icons.check, size: 16)
                              : null,
                          onPressed: () {
                            setState(() {
                              if (opt.amount == 0) {
                                _fee.clear();
                              } else {
                                _fee.text = formatThousands(opt.amount);
                              }
                            });
                          },
                        ),
                    ],
                  ),
                ],
              ],
              const SizedBox(height: 16),
              // Lampiran Struk / Receipt Attachment
              Row(
                children: [
                  AppDuotoneIcon(
                    PhosphorIconsDuotone.notePencil,
                    size: 18,
                    color: colors.accentSecondary,
                  ),
                  const SizedBox(width: 6),
                  Text(context.tr('Receipt / Struk (Optional)'), style: theme.textTheme.labelLarge),
                ],
              ),
              const SizedBox(height: 8),
              if (_receiptPath != null && File(_receiptPath!).existsSync()) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.surfaceContainer.withValues(
                      alpha: colors.isDark ? 0.65 : 0.90,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: colors.isDark
                          ? AppColors.dewMint.withValues(alpha: 0.20)
                          : colors.borderOutline,
                    ),
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _showReceiptPreview(context, _receiptPath!),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(_receiptPath!),
                            width: 56,
                            height: 56,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _isScanningReceipt
                                  ? context.tr('Scanning receipt...')
                                  : context.tr('Receipt Attached'),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                color: colors.textPrimary,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => _showReceiptPreview(context, _receiptPath!),
                              child: Text(
                                context.tr('Tap to preview'),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: colors.accentSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, color: colors.expense),
                        tooltip: context.tr('Remove receipt'),
                        onPressed: () => setState(() => _receiptPath = null),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(
                            color: colors.isDark
                                ? AppColors.dewMint.withValues(alpha: 0.18)
                                : colors.inputBorder,
                          ),
                          backgroundColor: colors.surfaceContainer.withValues(
                            alpha: colors.isDark ? 0.50 : 0.85,
                          ),
                          foregroundColor: colors.isDark ? AppColors.dewMint : colors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () => _pickReceipt(ImageSource.camera),
                        icon: const Icon(Icons.camera_alt_outlined, size: 20),
                        label: Text(context.tr('Camera')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          side: BorderSide(
                            color: colors.isDark
                                ? AppColors.dewMint.withValues(alpha: 0.18)
                                : colors.inputBorder,
                          ),
                          backgroundColor: colors.surfaceContainer.withValues(
                            alpha: colors.isDark ? 0.50 : 0.85,
                          ),
                          foregroundColor: colors.isDark ? AppColors.dewMint : colors.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () => _pickReceipt(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_outlined, size: 20),
                        label: Text(context.tr('Gallery')),
                      ),
                    ),
                  ],
                ),
              ],
            ],
            if (!isEdit && _type != TxType.transfer) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: _saveAsTemplate,
                  style: TextButton.styleFrom(
                    foregroundColor: colors.accentSecondary,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  ),
                  icon: const Icon(Icons.bolt_rounded, size: 17),
                  label: Text(
                    context.tr('Save as template'),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: colors.expense, fontWeight: FontWeight.w600)),
            ],
            const SizedBox(height: 20),
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: colors.isDark
                      ? AppColors.dewMint.withValues(alpha: 0.40)
                      : Colors.white.withValues(alpha: 0.25),
                  width: 1.2,
                ),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: _type == TxType.transfer
                      ? [const Color(0xFF00A896), const Color(0xFF026A5F)]
                      : (_type == TxType.income
                          ? [const Color(0xFF2E8B57), const Color(0xFF1E633E)]
                          : [const Color(0xFFD64545), const Color(0xFF9E2A2B)]),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: colors.isDark ? 0.35 : 0.16),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: _save,
                  borderRadius: BorderRadius.circular(16),
                  splashColor: Colors.white24,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    child: Center(
                      child: Text(
                        _type == TxType.transfer
                            ? context.tr('Transfer Funds')
                            : context.tr('Save'),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (isEdit) ...[
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: _delete,
                icon: Icon(Icons.delete_outline, color: colors.expense),
                label: Text(
                  context.tr('Delete transaction'),
                  style: TextStyle(color: colors.expense, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _QuickAmountChip extends StatelessWidget {
  const _QuickAmountChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceContainer.withValues(alpha: colors.isDark ? 0.70 : 1.0),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.isDark
              ? AppColors.dewMint.withValues(alpha: 0.18)
              : colors.inputBorder,
          width: 1.0,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          splashColor: colors.primary.withValues(alpha: 0.14),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colors.isDark ? AppColors.dewMint : colors.primary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
