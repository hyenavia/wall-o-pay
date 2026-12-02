/// Komponen baris item transaksi ([TransactionTile]) yang digunakan pada daftar transaksi
/// di halaman Beranda maupun halaman Riwayat Transaksi.
library;

import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/icons.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_database.dart';
import '../../data/tables.dart' show FundRole, TxType;

/// Satu baris transaksi: ikon kategori, judul, subjudul, nominal, dan keterangan kecil.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.entry,
    required this.category,
    required this.trailingNote,
    this.wallet,
    this.toWallet,
    this.onTap,
    this.onLongPress,
  });

  final TransactionEntry entry;
  final Category? category;
  final Wallet? wallet;
  final Wallet? toWallet;
  final String trailingNote;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.themeColors;
    final isIncome = entry.type == TxType.income;
    final isTransfer = entry.type == TxType.transfer;

    final catName = categoryName(context, category);
    final color = isTransfer
        ? colors.transfer
        : Color(category?.colorValue ?? 0xFF607D8B);

    final title = isTransfer
        ? (entry.note.isNotEmpty ? entry.note : context.tr('Transfer Funds'))
        : (entry.note.isEmpty ? catName : entry.note);

    String subtitle;
    if (isTransfer) {
      final fromName = wallet != null ? context.tr(wallet!.name) : context.tr('Main Account');
      final toName = toWallet != null ? context.tr(toWallet!.name) : context.tr('Digital Bank');
      subtitle = '$fromName ➔ $toName';
    } else {
      final wName = wallet != null ? ' • ${context.tr(wallet!.name)}' : '';
      final roleTag = entry.fundRole == FundRole.savings
          ? ' • ${context.tr('Savings / Emergency')}'
          : '';
      subtitle = (entry.note.isEmpty ? context.tr(isIncome ? 'Income' : 'Expense') : catName) + wName + roleTag;
    }

    final muted = colors.textMuted;

    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            CategoryBadge(
              icon: isTransfer ? Icons.swap_horiz_rounded : iconFor(category?.icon ?? 'more'),
              color: color,
              categoryKey: isTransfer ? 'swap_horiz' : category?.icon,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  isTransfer
                      ? '⇄ ${rupiah(entry.amount)}'
                      : '${isIncome ? '+' : '-'}${rupiah(entry.amount)}',
                  style: context.moneyStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: isTransfer
                        ? colors.transfer
                        : (isIncome ? colors.income : colors.expense),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (entry.receiptPath != null) ...[
                      Icon(
                        Icons.receipt_long_rounded,
                        size: 13,
                        color: colors.highlightGold.withValues(alpha: 0.85),
                      ),
                      const SizedBox(width: 3),
                    ],
                    Text(
                      trailingNote,
                      style: theme.textTheme.bodySmall?.copyWith(color: muted, fontSize: 11),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    ),
      ),
    );
  }
}

/// Beberapa baris transaksi dalam satu kartu, dipisah garis tipis.
class TransactionGroupCard extends StatelessWidget {
  const TransactionGroupCard({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final divider = Divider(
      height: 1,
      indent: 72,
      color: colors.borderOutline.withValues(alpha: colors.isDark ? 0.45 : 0.75),
    );
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) divider,
            children[i],
          ],
        ],
      ),
    );
  }
}
