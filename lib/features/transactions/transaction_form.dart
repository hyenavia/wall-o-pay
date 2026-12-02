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

/// Buka halaman penuh tambah transaksi, atau ubah jika [entry] diisi.
/// Memakai transisi Glassy Rise & Emerge (slide naik 16% + scale 0.95 -> 1.0 + fade)
/// yang ramah GPU di Android dan langsung melepas layer transisi saat halaman diam.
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
  final disableAnimations = MediaQuery.disableAnimationsOf(context);
  final action = await Navigator.of(context).push<_TxFormAction>(
    PageRouteBuilder<_TxFormAction>(
      transitionDuration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 300),
      reverseTransitionDuration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 220),
      pageBuilder: (_, _, _) => TransactionForm(
        asFullPage: true,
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
      transitionsBuilder: (_, animation, _, child) {
        if (disableAnimations) return child;
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (_, routeChild) {
            final value = animation.value;
            // Lepas Opacity & Transform saat transisi selesai agar scroll tetap 60fps.
            if (value >= 1.0) return routeChild!;
            final isReverse = animation.status == AnimationStatus.reverse;
            final t = (isReverse ? Curves.easeInCubic : Curves.easeOutCubic)
                .transform(value);
            final opacity = Curves.easeOut.transform(
              (value / 0.7).clamp(0.0, 1.0),
            );
            return Opacity(
              opacity: opacity,
              child: FractionalTranslation(
                translation: Offset(0, 0.16 * (1.0 - t)),
                child: Transform.scale(
                  scale: 0.95 + (0.05 * t),
                  alignment: Alignment.bottomCenter,
                  child: routeChild,
                ),
              ),
            );
          },
        );
      },
    ),
  );
  if (action == _TxFormAction.duplicate && entry != null && context.mounted) {
    await showDuplicateTransactionForm(context, entry);
  }
}

/// Widget form input/edit transaksi bergaya True Glassy V24.
/// Dapat dibuka sebagai halaman penuh ([asFullPage] = true) atau disematkan langsung.
class TransactionForm extends ConsumerStatefulWidget {
  const TransactionForm({
    super.key,
    this.asFullPage = false,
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

  final bool asFullPage;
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
    final isNotToday =
        e != null &&
        (e.date.year != now.year ||
            e.date.month != now.month ||
            e.date.day != now.day);
    final hasReceipt =
        (e?.receiptPath != null) || (widget.initialReceiptPath != null);
    final hasNeedWant = (e?.needWant ?? widget.initialNeedWant) != null;

    _showMoreDetails =
        (isEdit && (isNotToday || hasReceipt || hasNeedWant)) ||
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
    final targetId =
        _walletId ?? (wallets.isNotEmpty ? wallets.first.id : null);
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
                child: Image.file(File(path), fit: BoxFit.contain),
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
      setState(
        () => _error = context.tr('Fill in the amount and category first.'),
      );
      return;
    }
    final controller = TextEditingController(
      text: _note.text.trim().isEmpty ? '' : _note.text.trim(),
    );
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => GlassDialog(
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
    await ref
        .read(databaseProvider)
        .addTemplate(
          name: name,
          type: _type,
          amount: amount,
          categoryId: _categoryId!,
          walletId: _walletId,
          needWant: _type == TxType.expense ? _needWant : null,
          note: _note.text.trim(),
        );
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(context.tr('Template saved.'))));
    }
  }

  Future<void> _confirmDeleteTemplate(TxTemplate t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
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
            style: FilledButton.styleFrom(
              backgroundColor: ctx.themeColors.expense,
            ),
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
        setState(
          () => _error = context.tr(
            'Please choose source and destination wallets.',
          ),
        );
        return;
      }
      if (fromWalletId == toWalletId) {
        setState(
          () => _error = context.tr(
            'Source and destination wallets must be different.',
          ),
        );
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
          final toWalletName =
              activeWallets
                  .where((w) => w.id == toWalletId)
                  .firstOrNull
                  ?.name ??
              '';
          await db.addTransaction(
            amount: feeAmount,
            type: TxType.expense,
            categoryId: 'cat-exp-admin',
            date: day,
            walletId: fromWalletId,
            note: trG('Admin fee: transfer to {wallet}', {
              'wallet': toWalletName.isNotEmpty
                  ? trG(toWalletName)
                  : trG('Destination'),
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
      final defaultWalletId = activeWallets.isNotEmpty
          ? activeWallets.first.id
          : 'wallet-main';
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
    final savedAsCashflow =
        _effectiveFundRole(savedWallets) == FundRole.cashflow;
    if (_type == TxType.expense &&
        savedAsCashflow &&
        _categoryId != null &&
        ref.read(featurePrefsProvider).budgetAlerts) {
      final cats = ref
          .read(categoriesProvider)
          .maybeWhen(data: (list) => list, orElse: () => const <Category>[]);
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
        totalBudgetPool: ref
            .read(budgetRuleProvider)
            .getTotalBudget(txPeriod.key),
      );
    }

    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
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

  void _openAllCategoriesPicker(List<Category> cats) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        final colors = sheetCtx.themeColors;
        final maxH = MediaQuery.sizeOf(sheetCtx).height * 0.65;
        return GlassSheetContainer(
          showDragHandle: true,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxH),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: Text(
                      sheetCtx.tr('All Categories'),
                      style: Theme.of(sheetCtx).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                  Flexible(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final c in cats)
                            AppChip(
                              icon: iconFor(c.icon),
                              categoryKey: c.icon,
                              label: sheetCtx.tr(c.name),
                              selected: _categoryId == c.id,
                              onSelected: () {
                                setState(() {
                                  _categoryId = c.id;
                                  _error = null;
                                });
                                Navigator.pop(sheetCtx);
                              },
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Category> _featuredCategories(List<Category> sorted) {
    const maxVisible = 6;
    if (sorted.length <= maxVisible) return sorted;
    final top = sorted.take(maxVisible).toList();
    if (_categoryId != null && !top.any((c) => c.id == _categoryId)) {
      final selected = sorted.where((c) => c.id == _categoryId).firstOrNull;
      if (selected != null) {
        top
          ..removeLast()
          ..insert(0, selected);
      }
    }
    return top;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final wallets = ref
        .watch(walletsProvider)
        .maybeWhen(data: (list) => list, orElse: () => const <Wallet>[]);
    final cats =
        ref
            .watch(categoriesProvider)
            .maybeWhen(
              data: (list) => list.where((c) => c.type == _type).toList(),
              orElse: () => <Category>[],
            )
          ..sort((a, b) {
            final byUsage = (_usage[b.id] ?? 0).compareTo(_usage[a.id] ?? 0);
            return byUsage != 0 ? byUsage : a.name.compareTo(b.name);
          });
    final isEdit = widget.entry != null;
    final templates = ref
        .watch(templatesProvider)
        .maybeWhen(data: (list) => list, orElse: () => const <TxTemplate>[]);
    final transferEnabled = ref.watch(
      modulePrefsProvider.select((m) => m.transfer),
    );
    final showTransferSegment = transferEnabled || _type == TxType.transfer;
    final walletBalances = ref.watch(walletBalancesProvider);
    final hideBalance = ref.watch(hideBalanceProvider);
    final resolvedTransfer = resolveTransferWallets(
      wallets,
      walletId: _walletId,
      toWalletId: _toWalletId,
    );
    final featuredCats = _featuredCategories(cats);
    final hasExtraCats = cats.length > featuredCats.length;
    final accentColor = _type == TxType.expense
        ? colors.expense
        : (_type == TxType.income ? colors.income : colors.transfer);

    Widget buildPrimaryActionButton() {
      return TactilePressSurface(
        pressedScale: 0.97,
        child: SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: colors.isDark
                  ? AppColors.midnightNavy
                  : Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: Colors.white.withValues(
                    alpha: colors.isDark ? 0.25 : 0.30,
                  ),
                  width: 1,
                ),
              ),
              elevation: 0,
            ),
            child: Text(
              _type == TxType.transfer
                  ? context.tr('Transfer Funds')
                  : context.tr('Save'),
              style: const TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      );
    }

    final formCards = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.asFullPage) ...[
          Row(
            children: [
              AppDuotoneIcon(
                isEdit
                    ? PhosphorIconsDuotone.pencilSimple
                    : PhosphorIconsDuotone.plusCircle,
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
                  onPressed: () =>
                      Navigator.pop(context, _TxFormAction.duplicate),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline, color: colors.expense),
                  tooltip: context.tr('Delete transaction'),
                  onPressed: _delete,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
        ],

        // Quick Templates Strip (only when templates exist on new entry)
        if (!isEdit && templates.isNotEmpty) ...[
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: templates.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final t = templates[idx];
                return GestureDetector(
                  onLongPress: () => _confirmDeleteTemplate(t),
                  child: InputChip(
                    avatar: Icon(
                      Icons.flash_on,
                      size: 15,
                      color: colors.highlightGold,
                    ),
                    label: Text(context.tr(t.name)),
                    backgroundColor: colors.glassSurface,
                    side: BorderSide(color: colors.glassBorder),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                    deleteIcon: Icon(
                      Icons.close,
                      size: 14,
                      color: colors.textMuted,
                    ),
                    deleteButtonTooltipMessage: context.tr('Delete template'),
                    onDeleted: () => _confirmDeleteTemplate(t),
                    onPressed: () => _applyTemplate(t),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
        ],

        // Card 1: Transaction Type + Amount + Slim Quick Chips
        StaggeredFadeSlide(
          delay: const Duration(milliseconds: 40),
          duration: const Duration(milliseconds: 300),
          offsetY: 12,
          beginScale: 0.97,
          child: AppCard(
            featured: true,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TxTypePillBar(
                  selected: _type,
                  showTransfer: showTransferSegment,
                  onChanged: (next) => setState(() {
                    _type = next;
                    _categoryId = null;
                    _error = null;
                  }),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: amountFormatters(),
                  style: context.moneyStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: accentColor,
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
                const SizedBox(height: 10),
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
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Card 2: Category & Wallet (Clean Horizontal Rows — Zero Clutter)
        StaggeredFadeSlide(
          delay: const Duration(milliseconds: 95),
          duration: const Duration(milliseconds: 300),
          offsetY: 12,
          beginScale: 0.97,
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_type == TxType.transfer) ...[
                  Text(
                    context.tr('From Wallet / Account'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < wallets.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          AppChip(
                            icon: iconFor(wallets[i].icon),
                            categoryKey: wallets[i].icon,
                            label: context.tr(wallets[i].name),
                            subtitle: hideBalance
                                ? null
                                : compactRupiah(
                                    walletBalances[wallets[i].id] ?? 0,
                                  ),
                            selected: resolvedTransfer.fromId == wallets[i].id,
                            onSelected: () => setState(() {
                              _walletId = wallets[i].id;
                              _error = null;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    color: colors.glassBorder.withValues(alpha: 0.45),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    context.tr('To Wallet / Account'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < wallets.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          AppChip(
                            icon: iconFor(wallets[i].icon),
                            categoryKey: wallets[i].icon,
                            label: context.tr(wallets[i].name),
                            subtitle: hideBalance
                                ? null
                                : compactRupiah(
                                    walletBalances[wallets[i].id] ?? 0,
                                  ),
                            selected: resolvedTransfer.toId == wallets[i].id,
                            onSelected: () => setState(() {
                              _toWalletId = wallets[i].id;
                              _error = null;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!isEdit) ...[
                    const SizedBox(height: 10),
                    if (!_showAdminFee && parseAmount(_fee.text) == 0)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: EdgeInsets.zero,
                          ),
                          onPressed: () => setState(() => _showAdminFee = true),
                          icon: Icon(
                            Icons.add_circle_outline,
                            size: 16,
                            color: colors.accentSecondary,
                          ),
                          label: Text(
                            context.tr('+ Add admin fee'),
                            style: TextStyle(
                              color: colors.accentSecondary,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      )
                    else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.tr('Admin Fee (Optional)'),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colors.textMuted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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
                                  ? context.tr('Free / {zero}', {
                                      'zero': rupiah(0),
                                    })
                                  : context.tr('Hide admin fee'),
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _fee,
                        keyboardType: TextInputType.number,
                        inputFormatters: amountFormatters(),
                        onChanged: (_) => setState(() {}),
                        decoration: appInput(
                          context,
                          prefixText: currencyInputPrefix,
                          hint: '0',
                          helper: context.tr(
                            'Deducted from source wallet as an admin fee expense',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final opt in [
                              (
                                amount: 0,
                                label: context.tr('Free ({zero})', {
                                  'zero': rupiah(0),
                                }),
                              ),
                              for (final fee in AppCurrency.current.adminFees)
                                (amount: fee, label: rupiah(fee)),
                            ])
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: _QuickAmountChip(
                                  label: opt.label,
                                  onTap: () => setState(() {
                                    if (opt.amount == 0) {
                                      _fee.clear();
                                    } else {
                                      _fee.text = formatThousands(opt.amount);
                                    }
                                  }),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ] else ...[
                  Row(
                    children: [
                      Text(
                        context.tr('Category'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.textMuted,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      if (hasExtraCats)
                        TextButton(
                          style: TextButton.styleFrom(
                            visualDensity: VisualDensity.compact,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () => _openAllCategoriesPicker(cats),
                          child: Text(
                            context.tr('All Categories'),
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: colors.accentSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < featuredCats.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          AppChip(
                            icon: iconFor(featuredCats[i].icon),
                            categoryKey: featuredCats[i].icon,
                            label: context.tr(featuredCats[i].name),
                            selected: _categoryId == featuredCats[i].id,
                            onSelected: () => setState(() {
                              _categoryId = featuredCats[i].id;
                              _error = null;
                            }),
                          ),
                        ],
                        if (hasExtraCats) ...[
                          const SizedBox(width: 8),
                          AppChip(
                            icon: Icons.grid_view_rounded,
                            label: context.tr('More'),
                            selected: false,
                            onSelected: () => _openAllCategoriesPicker(cats),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Divider(
                    height: 1,
                    color: colors.glassBorder.withValues(alpha: 0.45),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _type == TxType.expense
                        ? context.tr('Pay from (Wallet / Account)')
                        : context.tr('Deposit to (Wallet / Account)'),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.textMuted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < wallets.length; i++) ...[
                          if (i > 0) const SizedBox(width: 8),
                          AppChip(
                            icon: iconFor(wallets[i].icon),
                            categoryKey: wallets[i].icon,
                            label: context.tr(wallets[i].name),
                            subtitle: hideBalance
                                ? null
                                : compactRupiah(
                                    walletBalances[wallets[i].id] ?? 0,
                                  ),
                            selected:
                                (_walletId ??
                                    (wallets.isNotEmpty
                                        ? wallets.first.id
                                        : '')) ==
                                wallets[i].id,
                            onSelected: () => setState(() {
                              _walletId = wallets[i].id;
                              _fundRole = wallets[i].fundRole;
                            }),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Card 3: Note + Collapsible Extra Details + Save as Template
        StaggeredFadeSlide(
          delay: const Duration(milliseconds: 150),
          duration: const Duration(milliseconds: 300),
          offsetY: 12,
          beginScale: 0.97,
          child: AppCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _note,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: appInput(
                    context,
                    label: context.tr('Note (optional)'),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    TactilePressSurface(
                      pressedScale: 0.96,
                      child: InkWell(
                        onTap: () => setState(
                          () => _showMoreDetails = !_showMoreDetails,
                        ),
                        borderRadius: BorderRadius.circular(999),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: _showMoreDetails
                                ? colors.primary.withValues(alpha: 0.14)
                                : colors.glassSurface,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: _showMoreDetails
                                  ? colors.primary.withValues(alpha: 0.45)
                                  : colors.glassBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _showMoreDetails
                                    ? Icons.expand_less_rounded
                                    : Icons.tune_rounded,
                                size: 16,
                                color: _showMoreDetails
                                    ? colors.primary
                                    : colors.accentSecondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                _showMoreDetails
                                    ? context.tr('Hide extra details')
                                    : context.tr(
                                        'More details (Date, receipt...)',
                                      ),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: _showMoreDetails
                                      ? colors.primary
                                      : colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (!isEdit && _type != TxType.transfer)
                      TextButton.icon(
                        onPressed: _saveAsTemplate,
                        style: TextButton.styleFrom(
                          foregroundColor: colors.accentSecondary,
                          visualDensity: VisualDensity.compact,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        icon: const Icon(Icons.bolt_rounded, size: 16),
                        label: Text(
                          context.tr('Save as template'),
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                  ],
                ),
                AnimatedSize(
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.topCenter,
                  child: _showMoreDetails
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 14),
                            Divider(
                              height: 1,
                              color: colors.glassBorder.withValues(alpha: 0.45),
                            ),
                            const SizedBox(height: 12),
                            // Date picker row
                            Material(
                              color: colors.isDark
                                  ? Colors.white.withValues(alpha: 0.05)
                                  : colors.surfaceContainer.withValues(
                                      alpha: 0.65,
                                    ),
                              borderRadius: BorderRadius.circular(14),
                              clipBehavior: Clip.antiAlias,
                              child: ListTile(
                                dense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                leading: AppDuotoneIcon(
                                  PhosphorIconsDuotone.calendarBlank,
                                  size: 20,
                                  color: colors.primary,
                                ),
                                title: Text(
                                  dateLabel(_date),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w700,
                                    color: colors.textPrimary,
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.chevron_right_rounded,
                                  color: colors.textMuted,
                                ),
                                onTap: _pickDate,
                              ),
                            ),
                            if (_type != TxType.transfer) ...[
                              const SizedBox(height: 14),
                              Text(
                                context.tr('Fund Mark'),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SegmentedButton<FundRole>(
                                showSelectedIcon: false,
                                segments: [
                                  ButtonSegment(
                                    value: FundRole.cashflow,
                                    icon: const Icon(
                                      Icons.sync_alt_rounded,
                                      size: 16,
                                    ),
                                    label: Text(context.tr('Cashflow')),
                                  ),
                                  ButtonSegment(
                                    value: FundRole.savings,
                                    icon: const Icon(
                                      Icons.savings_outlined,
                                      size: 16,
                                    ),
                                    label: Text(
                                      context.tr('Savings / Emergency'),
                                    ),
                                  ),
                                ],
                                selected: {_effectiveFundRole(wallets)},
                                onSelectionChanged: (s) =>
                                    setState(() => _fundRole = s.first),
                              ),
                            ],
                            if (_type == TxType.expense) ...[
                              const SizedBox(height: 14),
                              Text(
                                context.tr('Need or want?'),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: colors.textMuted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: SegmentedButton<NeedWant>(
                                  emptySelectionAllowed: true,
                                  showSelectedIcon: false,
                                  segments: [
                                    ButtonSegment(
                                      value: NeedWant.need,
                                      icon: const Icon(
                                        Icons.check_circle_outline,
                                        size: 16,
                                      ),
                                      label: Text(context.tr('Need')),
                                    ),
                                    ButtonSegment(
                                      value: NeedWant.want,
                                      icon: const Icon(
                                        Icons.favorite_border,
                                        size: 16,
                                      ),
                                      label: Text(context.tr('Want')),
                                    ),
                                  ],
                                  selected: _needWant == null
                                      ? {}
                                      : {_needWant!},
                                  onSelectionChanged: (s) => setState(
                                    () =>
                                        _needWant = s.isEmpty ? null : s.first,
                                  ),
                                ),
                              ),
                              if (!isEdit) ...[
                                const SizedBox(height: 14),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      context.tr('Admin Fee (Optional)'),
                                      style: theme.textTheme.labelMedium
                                          ?.copyWith(
                                            color: colors.textMuted,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    if (parseAmount(_fee.text) > 0)
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          visualDensity: VisualDensity.compact,
                                          padding: EdgeInsets.zero,
                                        ),
                                        onPressed: () =>
                                            setState(() => _fee.clear()),
                                        child: Text(
                                          context.tr('Free / {zero}', {
                                            'zero': rupiah(0),
                                          }),
                                          style: const TextStyle(fontSize: 12),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _fee,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: amountFormatters(),
                                  onChanged: (_) => setState(() {}),
                                  decoration: appInput(
                                    context,
                                    prefixText: currencyInputPrefix,
                                    hint: '0',
                                    helper: context.tr(
                                      'Recorded as an additional admin fee expense',
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                SingleChildScrollView(
                                  scrollDirection: Axis.horizontal,
                                  child: Row(
                                    children: [
                                      for (final opt in [
                                        (
                                          amount: 0,
                                          label: context.tr('Free ({zero})', {
                                            'zero': rupiah(0),
                                          }),
                                        ),
                                        for (final fee
                                            in AppCurrency
                                                .current
                                                .expenseAdminFees)
                                          (amount: fee, label: rupiah(fee)),
                                      ])
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            right: 6,
                                          ),
                                          child: _QuickAmountChip(
                                            label: opt.label,
                                            onTap: () => setState(() {
                                              if (opt.amount == 0) {
                                                _fee.clear();
                                              } else {
                                                _fee.text = formatThousands(
                                                  opt.amount,
                                                );
                                              }
                                            }),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                AppDuotoneIcon(
                                  PhosphorIconsDuotone.notePencil,
                                  size: 17,
                                  color: colors.accentSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  context.tr('Receipt / Struk (Optional)'),
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colors.textMuted,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_receiptPath != null &&
                                File(_receiptPath!).existsSync()) ...[
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: colors.isDark
                                      ? Colors.white.withValues(alpha: 0.05)
                                      : colors.surfaceContainer.withValues(
                                          alpha: 0.72,
                                        ),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: colors.glassBorder),
                                ),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () => _showReceiptPreview(
                                        context,
                                        _receiptPath!,
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.file(
                                          File(_receiptPath!),
                                          width: 52,
                                          height: 52,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _isScanningReceipt
                                                ? context.tr(
                                                    'Scanning receipt...',
                                                  )
                                                : context.tr(
                                                    'Receipt Attached',
                                                  ),
                                            style: theme.textTheme.bodyMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                  color: colors.textPrimary,
                                                ),
                                          ),
                                          GestureDetector(
                                            onTap: () => _showReceiptPreview(
                                              context,
                                              _receiptPath!,
                                            ),
                                            child: Text(
                                              context.tr('Tap to preview'),
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                    color:
                                                        colors.accentSecondary,
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        Icons.delete_outline,
                                        color: colors.expense,
                                      ),
                                      tooltip: context.tr('Remove receipt'),
                                      onPressed: () =>
                                          setState(() => _receiptPath = null),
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
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 11,
                                        ),
                                        side: BorderSide(
                                          color: colors.glassBorder,
                                        ),
                                        foregroundColor: colors.textPrimary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                      onPressed: () =>
                                          _pickReceipt(ImageSource.camera),
                                      icon: const Icon(
                                        Icons.camera_alt_outlined,
                                        size: 18,
                                      ),
                                      label: Text(context.tr('Camera')),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 11,
                                        ),
                                        side: BorderSide(
                                          color: colors.glassBorder,
                                        ),
                                        foregroundColor: colors.textPrimary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                        ),
                                      ),
                                      onPressed: () =>
                                          _pickReceipt(ImageSource.gallery),
                                      icon: const Icon(
                                        Icons.photo_library_outlined,
                                        size: 18,
                                      ),
                                      label: Text(context.tr('Gallery')),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        ),

        if (!widget.asFullPage) ...[
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(
                color: colors.expense,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
          const SizedBox(height: 16),
          buildPrimaryActionButton(),
          if (isEdit) ...[
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _delete,
              icon: Icon(Icons.delete_outline, color: colors.expense),
              label: Text(
                context.tr('Delete transaction'),
                style: TextStyle(
                  color: colors.expense,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ],
    );

    if (!widget.asFullPage) {
      final bottomInset = MediaQuery.of(context).viewInsets.bottom;
      return Padding(
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottomInset),
        child: SingleChildScrollView(child: formCards),
      );
    }

    return Scaffold(
      appBar: secondaryAppBar(
        context,
        title: Text(
          context.tr(isEdit ? 'Edit transaction' : 'Add transaction'),
        ),
        actions: [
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
      body: AmbientGlassCanvas(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                child: formCards,
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
                decoration: BoxDecoration(
                  color: colors.isDark
                      ? const Color(0xCC120726)
                      : const Color(0xE6F5F1FC),
                  border: Border(
                    top: BorderSide(
                      color: colors.isDark
                          ? Colors.white.withValues(alpha: 0.14)
                          : colors.glassBorder,
                    ),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_error != null) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: colors.expense,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    buildPrimaryActionButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pemilih tipe transaksi bergaya pil kaca (Pengeluaran / Pemasukan / Transfer)
/// yang lebih ringan dan rapi dibanding Material `SegmentedButton`.
class _TxTypePillBar extends StatelessWidget {
  const _TxTypePillBar({
    required this.selected,
    required this.showTransfer,
    required this.onChanged,
  });

  final TxType selected;
  final bool showTransfer;
  final ValueChanged<TxType> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final options = <(TxType, String, Color)>[
      (TxType.expense, context.tr('Expense'), colors.expense),
      (TxType.income, context.tr('Income'), colors.income),
      if (showTransfer)
        (TxType.transfer, context.tr('Transfer'), colors.transfer),
    ];

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: colors.isDark
            ? Colors.white.withValues(alpha: 0.06)
            : colors.surfaceContainer.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.glassBorder.withValues(alpha: 0.7)),
      ),
      child: Row(
        children: [
          for (final (type, label, accent) in options)
            Expanded(
              child: TactilePressSurface(
                pressedScale: 0.96,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onChanged(type),
                  child: AnimatedContainer(
                    duration: disableAnimations
                        ? Duration.zero
                        : const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    decoration: BoxDecoration(
                      color: selected == type
                          ? accent.withValues(
                              alpha: colors.isDark ? 0.24 : 0.92,
                            )
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: selected == type
                          ? Border.all(
                              color: accent.withValues(
                                alpha: colors.isDark ? 0.55 : 1.0,
                              ),
                            )
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: selected == type
                            ? (colors.isDark
                                  ? colors.textPrimary
                                  : Colors.white)
                            : colors.textMuted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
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
    return TactilePressSurface(
      pressedScale: 0.94,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.isDark
              ? Colors.white.withValues(alpha: 0.07)
              : colors.surfaceContainer.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: colors.glassBorder.withValues(alpha: 0.85),
            width: 1.0,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(999),
            splashColor: colors.primary.withValues(alpha: 0.14),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colors.isDark
                      ? colors.accentSecondary
                      : colors.textPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
