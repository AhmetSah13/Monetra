import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/money.dart';
import '../../../core/ui.dart';
import '../../../l10n/app_localizations.dart';
import '../../rates/presentation/rate_widgets.dart';
import '../../settings/presentation/settings_cubit.dart';
import '../../transactions/domain/txn.dart';
import '../../transactions/presentation/transactions_bloc.dart';
import '../../transactions/presentation/txn_tile.dart';
import '../domain/summary.dart';
import 'analytics_cubit.dart';

class AnalyticsScreen extends StatelessWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final filter = context.watch<AnalyticsCubit>().state;
    final cubit = context.read<AnalyticsCubit>();
    final preferred = context.watch<SettingsCubit>().state.currency;
    final state = context.watch<TransactionsBloc>().state;
    final currency = filter.currency ?? preferred;
    final now = DateTime.now();
    final trend = monthlyTrend(state.all, currency, now, filter.months);
    final spending = spendingByCategory(
      state.all,
      currency,
      from: trend.first.month,
      until: DateTime(now.year, now.month + 1),
    );
    final hasData = trend.any((m) => m.incomeMinor + m.expenseMinor > 0);
    final currencies = {
      preferred,
      currency,
      ...state.all.map((t) => t.currency),
    };

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).navInsights)),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : PageBody(
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in const [3, 6, 12])
                      ChoiceChip(
                        label: Text(context.l10n.monthsN('$m')),
                        selected: filter.months == m,
                        onSelected: (_) => cubit.selectMonths(m),
                      ),
                    if (currencies.length > 1)
                      for (final c in currencies)
                        ChoiceChip(
                          label: Text(c.code),
                          selected: currency == c,
                          onSelected: (_) => cubit.selectCurrency(c),
                        ),
                  ],
                ),
                if (!hasData)
                  EmptyState(
                    icon: Icons.insights_rounded,
                    title: context.l10n.nothingToChart,
                    message: context.l10n.nothingToChartBody(currency.code),
                  )
                else ...[
                  SectionHeader(context.l10n.incomeAndExpenses),
                  AppCard(
                    child: Column(
                      spacing: 14,
                      children: [
                        Row(
                          spacing: 16,
                          children: [
                            _Legend(context.l10n.income, context.incomeColor),
                            _Legend(
                              context.l10n.expenses,
                              context.expenseColor,
                            ),
                          ],
                        ),
                        SizedBox(height: 200, child: _CashFlowChart(trend)),
                      ],
                    ),
                  ),
                  SectionHeader(context.l10n.monthlyNet),
                  AppCard(
                    child: SizedBox(height: 180, child: _NetChart(trend)),
                  ),
                  SectionHeader(context.l10n.spendingByCategory),
                  AppCard(
                    child: spending.isEmpty
                        ? Text(context.l10n.noExpensesPeriod)
                        : _CategoryChart(spending, currency),
                  ),
                ],
                ConvertedFlowCard(
                  state.all,
                  from: trend.first.month,
                  until: DateTime(now.year, now.month + 1),
                ),
              ],
            ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend(this.label, this.color);
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 6,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
      Text(label, style: context.text.bodySmall),
    ],
  );
}

FlTitlesData _titles(BuildContext context, List<MonthSummary> trend) {
  final fmt = context.fmt;
  final style = context.text.labelSmall?.copyWith(
    color: context.colors.onSurfaceVariant,
  );
  return FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 44,
        minIncluded: false,
        maxIncluded: false,
        getTitlesWidget: (v, meta) => SideTitleWidget(
          meta: meta,
          child: Text(fmt.compact(v), style: style),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        interval: 1,
        reservedSize: 26,
        getTitlesWidget: (v, meta) {
          final i = v.round();
          // With 12 months, label every other one.
          if (i < 0 || i >= trend.length || (trend.length > 6 && i.isEven)) {
            return const SizedBox.shrink();
          }
          return SideTitleWidget(
            meta: meta,
            child: Text(DateFormat.MMM().format(trend[i].month), style: style),
          );
        },
      ),
    ),
  );
}

FlGridData _grid(BuildContext context) => FlGridData(
  drawVerticalLine: false,
  getDrawingHorizontalLine: (_) =>
      FlLine(color: context.colors.outlineVariant, strokeWidth: 1),
);

class _CashFlowChart extends StatelessWidget {
  const _CashFlowChart(this.trend);
  final List<MonthSummary> trend;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final width = trend.length > 6 ? 6.0 : 11.0;
    BarChartRodData rod(int minor, Color color) => BarChartRodData(
      toY: minor.toDouble(),
      color: color,
      width: width,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
    );
    return BarChart(
      BarChartData(
        titlesData: _titles(context, trend),
        gridData: _grid(context),
        borderData: FlBorderData(show: false),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => Brand.navy,
            getTooltipItem: (_, _, rod, _) => BarTooltipItem(
              fmt.plain(rod.toY.round()),
              const TextStyle(color: Colors.white),
            ),
          ),
        ),
        barGroups: [
          for (final (i, m) in trend.indexed)
            BarChartGroupData(
              x: i,
              barsSpace: 3,
              barRods: [
                rod(m.incomeMinor, context.incomeColor),
                rod(m.expenseMinor, context.expenseColor),
              ],
            ),
        ],
      ),
    );
  }
}

class _NetChart extends StatelessWidget {
  const _NetChart(this.trend);
  final List<MonthSummary> trend;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final color = context.colors.primary;
    final nets = trend.map((m) => m.netMinor.toDouble());
    // Keep zero visible so losses read as losses.
    final high = math.max(nets.reduce(math.max), 0.0);
    final low = math.min(nets.reduce(math.min), 0.0);
    final pad = math.max((high - low) * .15, 100.0);
    return LineChart(
      LineChartData(
        minY: low < 0 ? low - pad : 0,
        maxY: high + pad,
        titlesData: _titles(context, trend),
        gridData: _grid(context),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => Brand.navy,
            getTooltipItems: (spots) => [
              for (final s in spots)
                LineTooltipItem(
                  fmt.plain(s.y.round()),
                  const TextStyle(color: Colors.white),
                ),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (final (i, n) in nets.indexed) FlSpot(i.toDouble(), n)],
            color: color,
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(
              show: true,
              color: color.withValues(alpha: .10),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChart extends StatelessWidget {
  const _CategoryChart(this.spending, this.currency);
  final List<MapEntry<TxnCategory, int>> spending;
  final Currency currency;

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final total = spending.fold(0, (sum, e) => sum + e.value);
    return Column(
      spacing: 12,
      children: [
        SizedBox(
          height: 190,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  centerSpaceRadius: 64,
                  sectionsSpace: 2,
                  sections: [
                    for (final e in spending)
                      PieChartSectionData(
                        value: e.value.toDouble(),
                        color: e.key.color,
                        radius: 24,
                        showTitle: false,
                      ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.l10n.spent, style: context.text.bodySmall),
                  Text(
                    '${currency.symbol}${fmt.compact(total)}',
                    style: context.text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        for (final e in spending)
          Row(
            children: [
              Expanded(child: _Legend(e.key.label(context.l10n), e.key.color)),
              Text(
                '${fmt.percent(e.value / total)}   '
                '${fmt.money(e.value, currency)}',
                style: const TextStyle(fontFeatures: tabular),
              ),
            ],
          ),
      ],
    );
  }
}
