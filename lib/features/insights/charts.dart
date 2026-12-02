/// Kumpulan widget grafik visual berbasis `fl_chart` bergaya Glassy V7 untuk halaman Insight:
/// - Diagram donat interaktif ([ExpensePieChart]) dengan total/detail di tengah.
/// - Grafik tren 6 periode dual-mode ([TrendBarChart]): Batang Kapsul Gradient ↔ Kurva Area Halus.
/// - Grafik batang pengeluaran harian/mingguan ([PeriodExpenseBarChart]) berkapsul cahaya.
library;

import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/l10n.dart';
import '../../core/period.dart';
import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../data/app_database.dart';
import '../../data/tables.dart' show TxType;
import 'insight_engine.dart';

class _Slice {
  const _Slice(this.categoryId, this.label, this.color, this.value);
  final String? categoryId;
  final String label;
  final Color color;
  final int value;
}

/// Komposisi pengeluaran per kategori (5 teratas + sisanya digabung) dalam bentuk
/// Glassy Donut Chart interaktif dengan ringkasan total / irisan terpilih di tengah.
class ExpensePieChart extends StatefulWidget {
  const ExpensePieChart({
    super.key,
    required this.spent,
    required this.cats,
    this.onCategoryTap,
  });

  final Map<String, int> spent;
  final Map<String, Category> cats;
  final ValueChanged<String>? onCategoryTap;

  @override
  State<ExpensePieChart> createState() => _ExpensePieChartState();
}

class _ExpensePieChartState extends State<ExpensePieChart> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final total = widget.spent.values.fold<int>(0, (a, b) => a + b);
    if (total == 0) return const SizedBox.shrink();

    final colors = context.themeColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final sorted = widget.spent.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final rest = sorted.skip(5).fold<int>(0, (a, e) => a + e.value);
    final slices = <_Slice>[
      for (final e in sorted.take(5))
        _Slice(
          e.key,
          context.tr(widget.cats[e.key]?.name ?? 'Uncategorized'),
          Color(widget.cats[e.key]?.colorValue ?? 0xFF607D8B),
          e.value,
        ),
      if (rest > 0)
        _Slice(null, context.tr('Other categories'), Colors.blueGrey, rest),
    ];

    final activeIdx =
        (_touchedIndex >= 0 && _touchedIndex < slices.length)
            ? _touchedIndex
            : -1;
    final activeSlice = activeIdx >= 0 ? slices[activeIdx] : null;
    final activePct = activeSlice != null
        ? ((activeSlice.value / total) * 100).round()
        : null;

    return Column(
      children: [
        SizedBox(
          height: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3.5,
                  centerSpaceRadius: 56,
                  startDegreeOffset: -90,
                  pieTouchData: PieTouchData(
                    enabled: true,
                    touchCallback: (event, response) {
                      final idx =
                          response?.touchedSection?.touchedSectionIndex ?? -1;
                      if (event is FlTapUpEvent) {
                        if (idx >= 0 && idx < slices.length) {
                          setState(() => _touchedIndex = idx);
                          final catId = slices[idx].categoryId;
                          if (catId != null && widget.onCategoryTap != null) {
                            widget.onCategoryTap!(catId);
                          }
                        } else {
                          setState(() => _touchedIndex = -1);
                        }
                      } else if (event is FlPointerHoverEvent ||
                          event is FlTapDownEvent) {
                        if (_touchedIndex != idx) {
                          setState(() => _touchedIndex = idx);
                        }
                      } else if (event is FlPointerExitEvent) {
                        if (_touchedIndex != -1) {
                          setState(() => _touchedIndex = -1);
                        }
                      }
                    },
                  ),
                  sections: [
                    for (var i = 0; i < slices.length; i++)
                      PieChartSectionData(
                        color: slices[i].color.withValues(
                          alpha: activeIdx == -1 || activeIdx == i ? 0.96 : 0.48,
                        ),
                        value: slices[i].value.toDouble(),
                        radius: activeIdx == i ? 35 : 28,
                        borderSide: BorderSide(
                          color: Colors.white.withValues(
                            alpha: activeIdx == i
                                ? 0.55
                                : (colors.isDark ? 0.22 : 0.45),
                          ),
                          width: activeIdx == i ? 1.5 : 0.8,
                        ),
                        title: slices[i].value / total >= 0.10
                            ? '${(slices[i].value / total * 100).round()}%'
                            : '',
                        titleStyle: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          shadows: [
                            Shadow(color: Colors.black54, blurRadius: 4),
                          ],
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                  ],
                ),
                duration: disableAnimations
                    ? Duration.zero
                    : const Duration(milliseconds: 340),
                curve: Curves.easeOutCubic,
              ),
              // Center total / selected category readout
              IgnorePointer(
                child: SizedBox(
                  width: 104,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        activeSlice?.label ?? context.tr('Total Spent'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: activeSlice != null
                              ? activeSlice.color
                              : colors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          rupiah(activeSlice?.value ?? total),
                          maxLines: 1,
                          style: context.moneyStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: colors.textPrimary,
                          ),
                        ),
                      ),
                      if (activePct != null)
                        Text(
                          '$activePct%',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: colors.textMuted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final s in slices)
              if (s.categoryId != null && widget.onCategoryTap != null)
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => widget.onCategoryTap!(s.categoryId!),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: _Dot(
                      color: s.color,
                      label: '${s.label} • ${rupiah(s.value)}',
                    ),
                  ),
                )
              else
                _Dot(color: s.color, label: '${s.label} • ${rupiah(s.value)}'),
          ],
        ),
      ],
    );
  }
}

/// Income vs expense selama 6 periode yang berakhir di [period].
/// Mendukung toggle antara mode **Batang Kapsul Gradient** dan **Kurva Area Halus** (Glassy V7).
class TrendBarChart extends StatefulWidget {
  const TrendBarChart({super.key, required this.txs, required this.period});

  final List<TransactionEntry> txs;
  final Period period;

  @override
  State<TrendBarChart> createState() => _TrendBarChartState();
}

class _TrendBarChartState extends State<TrendBarChart> {
  bool _isCurveMode = false;

  @override
  Widget build(BuildContext context) {
    final periods = [for (var i = 5; i >= 0; i--) widget.period.shift(-i)];
    final income = List<int>.filled(6, 0);
    final expense = List<int>.filled(6, 0);
    for (final t in widget.txs) {
      final idx = periods.indexWhere((p) => p.contains(t.date));
      if (idx < 0) continue;
      if (t.type == TxType.income) {
        income[idx] += t.amount;
      } else {
        expense[idx] += t.amount;
      }
    }
    final maxValue = [...income, ...expense].fold<int>(0, math.max);
    final colors = context.themeColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final incColor = colors.income;
    final expColor = colors.expense;
    final trendMaxY = maxValue == 0 ? 1.0 : maxValue * 1.18;

    return Column(
      children: [
        // Compact Glassy Mode Toggle (Bar <-> Smooth Area Curve)
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: colors.isDark
                    ? Colors.white.withValues(alpha: 0.06)
                    : colors.surfaceContainer.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: colors.glassBorder.withValues(alpha: 0.7),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MiniModeChip(
                    icon: Icons.bar_chart_rounded,
                    label: context.tr('Bar'),
                    selected: !_isCurveMode,
                    onTap: () => setState(() => _isCurveMode = false),
                  ),
                  _MiniModeChip(
                    icon: Icons.show_chart_rounded,
                    label: context.tr('Curve'),
                    selected: _isCurveMode,
                    onTap: () => setState(() => _isCurveMode = true),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 200,
          child: AnimatedSwitcher(
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            child: _isCurveMode
                ? _buildCurveChart(
                    context,
                    periods: periods,
                    income: income,
                    expense: expense,
                    maxY: trendMaxY,
                    incColor: incColor,
                    expColor: expColor,
                    disableAnimations: disableAnimations,
                  )
                : _buildCapsuleBarChart(
                    context,
                    periods: periods,
                    income: income,
                    expense: expense,
                    maxY: trendMaxY,
                    incColor: incColor,
                    expColor: expColor,
                    disableAnimations: disableAnimations,
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Dot(color: incColor, label: context.tr('Income')),
            const SizedBox(width: 16),
            _Dot(color: expColor, label: context.tr('Expense')),
          ],
        ),
      ],
    );
  }

  Widget _buildCapsuleBarChart(
    BuildContext context, {
    required List<Period> periods,
    required List<int> income,
    required List<int> expense,
    required double maxY,
    required Color incColor,
    required Color expColor,
    required bool disableAnimations,
  }) {
    final colors = context.themeColors;
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));
    final tooltipBg = colors.isDark
        ? const Color(0xEB1E0E3B)
        : const Color(0xF5FAF7FD);

    return BarChart(
      key: const ValueKey('trend-bar'),
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 3,
          getDrawingHorizontalLine: (value) => FlLine(
            color: colors.glassBorder.withValues(
              alpha: colors.isDark ? 0.38 : 0.60,
            ),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => tooltipBg,
            tooltipBorderRadius: BorderRadius.circular(12),
            tooltipBorder: BorderSide(
              color: colors.isDark
                  ? Colors.white.withValues(alpha: 0.22)
                  : colors.glassBorder,
              width: 1,
            ),
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final isInc = rodIndex == 0;
              final pLabel = periods[group.x.toInt()].shortLabel();
              return BarTooltipItem(
                '$pLabel • ${context.tr(isInc ? 'Income' : 'Expense')}\n',
                TextStyle(
                  color: colors.textMuted,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                ),
                children: [
                  TextSpan(
                    text: rupiah(rod.toY.toInt()),
                    style: TextStyle(
                      color: isInc ? incColor : expColor,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: hidden,
          topTitles: hidden,
          rightTitles: hidden,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  periods[value.toInt()].shortLabel(),
                  style: TextStyle(
                    fontSize: 11,
                    color: colors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < 6; i++)
            BarChartGroupData(
              x: i,
              barsSpace: 5,
              barRods: [
                BarChartRodData(
                  toY: income[i].toDouble(),
                  width: 11,
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      incColor,
                      incColor.withValues(alpha: colors.isDark ? 0.36 : 0.55),
                    ],
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY,
                    color: colors.isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : colors.surfaceContainer.withValues(alpha: 0.55),
                  ),
                ),
                BarChartRodData(
                  toY: expense[i].toDouble(),
                  width: 11,
                  borderRadius: BorderRadius.circular(8),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      expColor,
                      expColor.withValues(alpha: colors.isDark ? 0.36 : 0.55),
                    ],
                  ),
                  backDrawRodData: BackgroundBarChartRodData(
                    show: true,
                    toY: maxY,
                    color: colors.isDark
                        ? Colors.white.withValues(alpha: 0.05)
                        : colors.surfaceContainer.withValues(alpha: 0.55),
                  ),
                ),
              ],
            ),
        ],
      ),
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _buildCurveChart(
    BuildContext context, {
    required List<Period> periods,
    required List<int> income,
    required List<int> expense,
    required double maxY,
    required Color incColor,
    required Color expColor,
    required bool disableAnimations,
  }) {
    final colors = context.themeColors;
    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));
    final tooltipBg = colors.isDark
        ? const Color(0xEB1E0E3B)
        : const Color(0xF5FAF7FD);

    LineChartBarData areaSeries(List<int> values, Color color) {
      return LineChartBarData(
        spots: [
          for (var i = 0; i < 6; i++) FlSpot(i.toDouble(), values[i].toDouble()),
        ],
        isCurved: true,
        curveSmoothness: 0.32,
        preventCurveOverShooting: true,
        color: color,
        barWidth: 2.8,
        isStrokeCapRound: true,
        dotData: FlDotData(
          show: true,
          getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
            radius: 3.5,
            color: color,
            strokeWidth: 2,
            strokeColor: colors.isDark ? AppColors.midnightNavy : colors.bg,
          ),
        ),
        belowBarData: BarAreaData(
          show: true,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: colors.isDark ? 0.32 : 0.24),
              color.withValues(alpha: 0.0),
            ],
          ),
        ),
      );
    }

    return LineChart(
      key: const ValueKey('trend-curve'),
      LineChartData(
        minX: 0,
        maxX: 5,
        minY: 0,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 3,
          getDrawingHorizontalLine: (value) => FlLine(
            color: colors.glassBorder.withValues(
              alpha: colors.isDark ? 0.38 : 0.60,
            ),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => tooltipBg,
            tooltipBorderRadius: BorderRadius.circular(12),
            tooltipBorder: BorderSide(
              color: colors.isDark
                  ? Colors.white.withValues(alpha: 0.22)
                  : colors.glassBorder,
              width: 1,
            ),
            tooltipPadding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            getTooltipItems: (spots) {
              return spots.map((s) {
                final isInc = s.barIndex == 0;
                final idx = s.x.round().clamp(0, periods.length - 1);
                final prefix = s == spots.first
                    ? '${periods[idx].shortLabel()}\n'
                    : '';
                return LineTooltipItem(
                  '$prefix${context.tr(isInc ? 'Income' : 'Expense')}: ',
                  TextStyle(
                    color: colors.textMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                  children: [
                    TextSpan(
                      text: rupiah(s.y.toInt()),
                      style: TextStyle(
                        color: isInc ? incColor : expColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                );
              }).toList();
            },
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: hidden,
          topTitles: hidden,
          rightTitles: hidden,
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final idx = value.round();
                if (idx < 0 || idx >= periods.length || value != idx.toDouble()) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    periods[idx].shortLabel(),
                    style: TextStyle(
                      fontSize: 11,
                      color: colors.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        lineBarsData: [
          areaSeries(income, incColor),
          areaSeries(expense, expColor),
        ],
      ),
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }
}

class _MiniModeChip extends StatelessWidget {
  const _MiniModeChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final fg = selected
        ? (colors.isDark ? colors.textPrimary : colors.onPrimary)
        : colors.textMuted;
    return TactilePressSurface(
      pressedScale: 0.94,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: selected
                ? (colors.isDark
                    ? colors.primary.withValues(alpha: 0.24)
                    : colors.primary)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: selected && colors.isDark
                ? Border.all(color: colors.primary.withValues(alpha: 0.55))
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: context.themeColors.textMuted,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Grafik batang pengeluaran harian atau mingguan berkapsul gradient kaca (Glassy V7).
class PeriodExpenseBarChart extends StatefulWidget {
  const PeriodExpenseBarChart({
    super.key,
    required this.points,
    required this.totalExpense,
  });

  final List<ChartPoint> points;
  final int totalExpense;

  @override
  State<PeriodExpenseBarChart> createState() => _PeriodExpenseBarChartState();
}

class _PeriodExpenseBarChartState extends State<PeriodExpenseBarChart> {
  int? _touchedIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final maxAmount = widget.points.fold<int>(0, (m, p) => math.max(m, p.amount));
    final peakIdx = maxAmount > 0
        ? widget.points.indexWhere((p) => p.amount == maxAmount)
        : -1;
    final maxY = maxAmount == 0 ? 10000.0 : (maxAmount * 1.25).toDouble();
    final tooltipBg = colors.isDark
        ? const Color(0xEB1E0E3B)
        : const Color(0xF5FAF7FD);

    const hidden = AxisTitles(sideTitles: SideTitles(showTitles: false));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 184,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY > 0 ? maxY / 3 : 1,
                getDrawingHorizontalLine: (value) => FlLine(
                  color: colors.glassBorder.withValues(
                    alpha: colors.isDark ? 0.38 : 0.60,
                  ),
                  strokeWidth: 1,
                  dashArray: [4, 4],
                ),
              ),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                enabled: true,
                touchCallback: (event, response) {
                  setState(() {
                    if (event is FlTapUpEvent || event is FlPanEndEvent) {
                      _touchedIndex = null;
                    } else if (response != null && response.spot != null) {
                      _touchedIndex = response.spot!.touchedBarGroupIndex;
                    }
                  });
                },
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (group) => tooltipBg,
                  tooltipBorderRadius: BorderRadius.circular(12),
                  tooltipBorder: BorderSide(
                    color: colors.isDark
                        ? Colors.white.withValues(alpha: 0.22)
                        : colors.glassBorder,
                    width: 1,
                  ),
                  tooltipPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final p = widget.points[group.x.toInt()];
                    return BarTooltipItem(
                      '${p.fullLabel}\n',
                      TextStyle(
                        color: colors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      children: [
                        TextSpan(
                          text: rupiah(rod.toY.toInt()),
                          style: TextStyle(
                            color: colors.primary,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              titlesData: FlTitlesData(
                leftTitles: hidden,
                topTitles: hidden,
                rightTitles: hidden,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 28,
                    getTitlesWidget: (value, meta) {
                      final idx = value.toInt();
                      if (idx < 0 || idx >= widget.points.length) {
                        return const SizedBox.shrink();
                      }
                      final isSelected =
                          _touchedIndex == idx ||
                          (_touchedIndex == null && peakIdx == idx);
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          widget.points[idx].label,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                isSelected ? FontWeight.w800 : FontWeight.w500,
                            color: isSelected
                                ? colors.primary
                                : colors.textMuted,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: [
                for (int i = 0; i < widget.points.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      _buildCapsuleRod(
                        colors: colors,
                        amount: widget.points[i].amount,
                        maxY: maxY,
                        isHighlighted:
                            _touchedIndex == i ||
                            (_touchedIndex == null && peakIdx == i),
                        width: widget.points.length > 7 ? 15 : 22,
                      ),
                    ],
                  ),
              ],
            ),
            duration: disableAnimations
                ? Duration.zero
                : const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
          ),
        ),
      ],
    );
  }

  BarChartRodData _buildCapsuleRod({
    required AppThemeColors colors,
    required int amount,
    required double maxY,
    required bool isHighlighted,
    required double width,
  }) {
    final baseColor = isHighlighted ? colors.primary : colors.accentSecondary;
    return BarChartRodData(
      toY: amount.toDouble(),
      width: width,
      borderRadius: BorderRadius.circular(10),
      gradient: amount > 0
          ? LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isHighlighted
                  ? [
                      baseColor,
                      baseColor.withValues(alpha: colors.isDark ? 0.44 : 0.62),
                    ]
                  : [
                      baseColor.withValues(alpha: colors.isDark ? 0.85 : 0.90),
                      baseColor.withValues(alpha: colors.isDark ? 0.24 : 0.42),
                    ],
            )
          : null,
      color: amount > 0 ? null : colors.borderOutline.withValues(alpha: 0.35),
      backDrawRodData: BackgroundBarChartRodData(
        show: true,
        toY: maxY,
        color: colors.isDark
            ? Colors.white.withValues(alpha: 0.06)
            : colors.surfaceContainer.withValues(alpha: 0.65),
      ),
    );
  }
}
