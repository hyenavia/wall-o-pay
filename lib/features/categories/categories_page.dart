/// Halaman dan form pengelolaan daftar kategori pengeluaran serta pemasukan ([CategoriesPage]).
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:phosphor_glyphs/phosphor_glyphs.dart';

import '../../core/icons.dart';
import '../../core/l10n.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_database.dart';
import '../../data/providers.dart';
import '../../data/tables.dart' show TxType;

/// Halaman bertab untuk melihat, menambah, dan mengubah kategori Pengeluaran maupun Pemasukan.
class CategoriesPage extends StatelessWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final tabAccent = colors.isDark ? AppColors.mistyDockActive : colors.primary;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: secondaryAppBar(
          context,
          title: Text(context.tr('Categories')),
          bottom: TabBar(
            indicatorColor: tabAccent,
            labelColor: tabAccent,
            unselectedLabelColor: colors.textMuted,
            indicatorWeight: 3,
            tabs: [
              Tab(text: context.tr('Expense')),
              Tab(text: context.tr('Income')),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => showCategoryForm(context),
          icon: const Icon(Icons.add),
          label: Text(context.tr('New category')),
        ),
        body: const AmbientGlassCanvas(
          child: TabBarView(
            children: [
              _CategoryList(type: TxType.expense),
              _CategoryList(type: TxType.income),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.type});

  final TxType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.themeColors;
    final async = ref.watch(categoriesProvider);
    return async.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(
        child: Text(context.tr('Could not load data: {error}', {'error': e})),
      ),
      data: (all) {
        final list = all.where((c) => c.type == type).toList();
        if (list.isEmpty) {
          return EmptyState(
            icon: Icons.category_outlined,
            message: context.tr('No categories yet.'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 96),
          itemCount: list.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final c = list[i];
            final color = Color(c.colorValue);
            return StaggeredFadeSlide(
              delay: Duration(milliseconds: i.clamp(0, 5) * 45),
              child: AppCard(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                onTap: () => showCategoryForm(context, category: c),
                child: Row(
                  children: [
                    CategoryBadge(
                      icon: iconFor(c.icon),
                      color: color,
                      categoryKey: c.icon,
                      size: 44,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        context.tr(c.name),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: colors.textMuted,
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

/// Form tambah kategori, atau ubah jika [category] diisi.
Future<void> showCategoryForm(BuildContext context, {Category? category}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => GlassSheetContainer(
      showDragHandle: true,
      child: CategoryForm(category: category),
    ),
  );
}

class CategoryForm extends ConsumerStatefulWidget {
  const CategoryForm({super.key, this.category});

  final Category? category;

  @override
  ConsumerState<CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<CategoryForm> {
  late final TextEditingController _name;
  late TxType _type;
  late String _icon;
  late int _color;
  String? _error;

  @override
  void initState() {
    super.initState();
    final c = widget.category;
    _name = TextEditingController(text: c?.name ?? '');
    _type = c?.type ?? TxType.expense;
    _icon = c?.icon ?? 'more';
    _color = c?.colorValue ?? categoryColors.first;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _error = context.tr('Category name cannot be empty.'));
      return;
    }
    final db = ref.read(databaseProvider);
    final c = widget.category;
    if (c == null) {
      await db.addCategory(name: name, type: _type, icon: _icon, colorValue: _color);
    } else {
      await db.updateCategory(c.id, name: name, icon: _icon, colorValue: _color);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => GlassDialog(
        title: Text(context.tr(
          'Delete category "{name}"?',
          {'name': context.tr(widget.category!.name)},
        )),
        content: Text(context.tr(
          'Existing transactions in this category are kept, but it will no longer appear as a choice.',
        )),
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
    await ref.read(databaseProvider).deleteCategory(widget.category!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isNew = widget.category == null;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isNew) ...[
              SegmentedButton<TxType>(
                segments: [
                  ButtonSegment(value: TxType.expense, label: Text(context.tr('Expense'))),
                  ButtonSegment(value: TxType.income, label: Text(context.tr('Income'))),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: appInput(context, label: context.tr('Category name')),
            ),
            const SizedBox(height: 16),
            Text(context.tr('Icon'), style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final e in categoryIcons.entries)
                  ChoiceChip(
                    showCheckmark: false,
                    label: AppDuotoneIcon(
                      phosphorForKey(e.key) ??
                          phosphorForIcon(e.value) ??
                          PhosphorIconsDuotone.squaresFour,
                      size: 20,
                      color: _icon == e.key
                          ? Color(_color)
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    selected: _icon == e.key,
                    onSelected: (_) => setState(() => _icon = e.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(context.tr('Color'), style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final c in categoryColors)
                  GestureDetector(
                    onTap: () => setState(() => _color = c),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: _color == c
                            ? Border.all(color: theme.colorScheme.onSurface, width: 3)
                            : null,
                      ),
                      child: _color == c
                          ? const Icon(Icons.check, size: 18, color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: context.themeColors.primary,
                foregroundColor: context.themeColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: _save,
              child: Text(
                context.tr('Save'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            if (!isNew)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: context.themeColors.expense,
                  ),
                  onPressed: _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(context.tr('Delete category')),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
