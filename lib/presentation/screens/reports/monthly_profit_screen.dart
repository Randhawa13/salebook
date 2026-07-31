import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/purchase_provider.dart';
import '../../../domain/providers/expense_provider.dart';
import '../../../generated/app_localizations.dart';

class MonthlyProfitScreen extends ConsumerWidget {
  const MonthlyProfitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final invoices = ref.watch(invoiceProvider);
    final purchases = ref.watch(purchaseProvider);
    final expenses = ref.watch(expenseProvider);
    final now = DateTime.now();

    // Last 12 months data
    final monthlyData = <String, _MonthData>{};
    for (int i = 11; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final key = '${_monthName(month.month)} ${month.year}';
      monthlyData[key] = _MonthData(
        month: month,
        sales: 0,
        purchases: 0,
        expenses: 0,
      );
    }

    for (final inv in invoices) {
      final key = '${_monthName(inv.date.month)} ${inv.date.year}';
      if (monthlyData.containsKey(key)) {
        final current = monthlyData[key]!;
        monthlyData[key] = current.copyWith(
          sales: current.sales + inv.totalAmount,
        );
      }
    }

    for (final pur in purchases) {
      final key = '${_monthName(pur.date.month)} ${pur.date.year}';
      if (monthlyData.containsKey(key)) {
        final current = monthlyData[key]!;
        monthlyData[key] = current.copyWith(
          purchases: current.purchases + pur.totalAmount,
        );
      }
    }

    for (final exp in expenses) {
      final key = '${_monthName(exp.date.month)} ${exp.date.year}';
      if (monthlyData.containsKey(key)) {
        final current = monthlyData[key]!;
        monthlyData[key] = current.copyWith(
          expenses: current.expenses + exp.amount,
        );
      }
    }

    final sortedKeys = monthlyData.keys.toList();
    final profits = sortedKeys.map((k) => monthlyData[k]!.profit).toList();
    final maxProfit = profits.isEmpty
        ? 0
        : profits.reduce((a, b) => a > b ? a : b);
    final minProfit = profits.isEmpty
        ? 0
        : profits.reduce((a, b) => a < b ? a : b);
    final maxY = (maxProfit > 0 ? maxProfit : 0) * 1.2;
    final minY = (minProfit < 0 ? minProfit : 0) * 1.2;

    final totalProfit = profits.fold(0.0, (a, b) => a + b);
    final profitableMonths = profits.where((p) => p > 0).length;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.monthlyProfit)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    theme,
                    l10n.twelveMonthProfit,
                    CurrencyFormatter.formatCompact(totalProfit),
                    totalProfit >= 0 ? AppColors.success : AppColors.danger,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    theme,
                    l10n.profitableMonths,
                    '$profitableMonths/12',
                    AppColors.info,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),
            Text(
              l10n.monthlyPnLTrend,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (sortedKeys.isNotEmpty)
              AspectRatio(
                aspectRatio: 1.5,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                    child: BarChart(
                      BarChartData(
                        minY: minY,
                        maxY: maxY,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) =>
                              FlLine(color: theme.dividerColor, strokeWidth: 1),
                        ),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, index, rod, rodIndex) {
                              final key = sortedKeys[index];
                              final data = monthlyData[key]!;
                              return BarTooltipItem(
                                '$key\nSales: ${CurrencyFormatter.formatCompact(data.sales)}\nProfit: ${CurrencyFormatter.formatCompact(data.profit)}',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index >= 0 && index < sortedKeys.length) {
                                  final key = sortedKeys[index];
                                  final parts = key.split(' ');
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      parts[0],
                                      style: theme.textTheme.labelSmall!,
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 60,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${countryConfig.currencySymbol}${(value / 1000).toStringAsFixed(0)}k',
                                  style: theme.textTheme.labelSmall!,
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: sortedKeys.asMap().entries.map((entry) {
                          final index = entry.key;
                          final data = monthlyData[entry.value]!;
                          final profit = data.profit;
                          final isPositive = profit >= 0;

                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: profit,
                                color: isPositive
                                    ? AppColors.success
                                    : AppColors.danger,
                                width: 16,
                                borderRadius: BorderRadius.vertical(
                                  top: isPositive
                                      ? const Radius.circular(4)
                                      : Radius.zero,
                                  bottom: isPositive
                                      ? Radius.zero
                                      : const Radius.circular(4),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),
              )
            else
              _EmptyChart(message: l10n.noDataAvailable),

            const SizedBox(height: 24),
            Text(
              l10n.monthlyBreakdown,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            ...sortedKeys.reversed.map((key) {
              final data = monthlyData[key]!;
              final profit = data.profit;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        key,
                        style: theme.textTheme.titleSmall!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildBreakdownRow(
                        theme,
                        l10n.sales,
                        data.sales,
                        AppColors.primary,
                      ),
                      _buildBreakdownRow(
                        theme,
                        l10n.purchases,
                        data.purchases,
                        Colors.deepOrange,
                      ),
                      _buildBreakdownRow(
                        theme,
                        l10n.expenses,
                        data.expenses,
                        AppColors.danger,
                      ),
                      const Divider(height: 16),
                      _buildBreakdownRow(
                        theme,
                        l10n.netProfit,
                        profit,
                        profit >= 0 ? AppColors.success : AppColors.danger,
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    ThemeData theme,
    String title,
    String value,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.bodySmall!.copyWith(
              color: color.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: theme.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreakdownRow(
    ThemeData theme,
    String label,
    double value,
    Color color, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium!.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            CurrencyFormatter.format(value),
            style: theme.textTheme.bodyMedium!.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: isBold ? color : null,
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month];
  }
}

class _MonthData {
  final DateTime month;
  final double sales;
  final double purchases;
  final double expenses;

  _MonthData({
    required this.month,
    required this.sales,
    required this.purchases,
    required this.expenses,
  });

  double get profit => sales - purchases - expenses;

  _MonthData copyWith({
    DateTime? month,
    double? sales,
    double? purchases,
    double? expenses,
  }) {
    return _MonthData(
      month: month ?? this.month,
      sales: sales ?? this.sales,
      purchases: purchases ?? this.purchases,
      expenses: expenses ?? this.expenses,
    );
  }
}

class _EmptyChart extends StatelessWidget {
  final String message;
  const _EmptyChart({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: context.cBackground,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_rounded, size: 48, color: context.cTextMuted),
            const SizedBox(height: 8),
            Text(message, style: theme.textTheme.bodyMedium!),
          ],
        ),
      ),
    );
  }
}
