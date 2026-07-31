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
import '../../../generated/app_localizations.dart';

class DailySalesScreen extends ConsumerWidget {
  const DailySalesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final invoices = ref.watch(invoiceProvider);
    final now = DateTime.now();

    // Last 30 days data
    final dailySales = <DateTime, double>{};
    for (int i = 29; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      dailySales[date] = 0;
    }

    for (final inv in invoices) {
      final date = DateTime(inv.date.year, inv.date.month, inv.date.day);
      if (dailySales.containsKey(date)) {
        dailySales[date] = dailySales[date]! + inv.totalAmount;
      }
    }

    final sortedDates = dailySales.keys.toList()..sort();
    final total30Days = dailySales.values.fold(0.0, (a, b) => a + b);
    final avgDaily = total30Days / 30;
    final bestDay = sortedDates.reduce(
      (a, b) => (dailySales[a] ?? 0) > (dailySales[b] ?? 0) ? a : b,
    );
    final bestDayAmount = dailySales[bestDay] ?? 0;

    final spots = sortedDates.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), dailySales[e.value] ?? 0);
    }).toList();

    final maxY = dailySales.values.isEmpty
        ? 1000.0
        : (dailySales.values.reduce((a, b) => a > b ? a : b) * 1.2).toDouble();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.dailySales)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary cards
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    theme,
                    l10n.thirtyDaysTotal,
                    CurrencyFormatter.formatCompact(total30Days),
                    AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildStatCard(
                    theme,
                    l10n.avgDaily,
                    CurrencyFormatter.formatCompact(avgDaily),
                    AppColors.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildStatCard(
              theme,
              '${l10n.bestDay} (${bestDay.day}/${bestDay.month})',
              CurrencyFormatter.formatCompact(bestDayAmount),
              AppColors.success,
              fullWidth: true,
            ),

            const SizedBox(height: 24),
            Text(
              l10n.last30DaysTrend,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            if (spots.isNotEmpty && maxY > 0)
              AspectRatio(
                aspectRatio: 1.6,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                    child: LineChart(
                      LineChartData(
                        minY: 0,
                        maxY: maxY,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) =>
                              FlLine(color: theme.dividerColor, strokeWidth: 1),
                        ),
                        titlesData: FlTitlesData(
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 5,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index >= 0 && index < sortedDates.length) {
                                  final date = sortedDates[index];
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      '${date.day}',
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
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: AppColors.primary,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: AppColors.primary.withValues(alpha: 0.1),
                            ),
                          ),
                        ],
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((spot) {
                                final index = spot.x.toInt();
                                if (index >= 0 && index < sortedDates.length) {
                                  final date = sortedDates[index];
                                  return LineTooltipItem(
                                    '${date.day}/${date.month}\n${CurrencyFormatter.format(spot.y)}',
                                    const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  );
                                }
                                return null;
                              }).toList();
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            else
              _EmptyChart(message: l10n.noSalesLast30Days),

            const SizedBox(height: 24),
            Text(
              l10n.dailyBreakdown,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            ...sortedDates.reversed.map((date) {
              final amount = dailySales[date] ?? 0;
              final isToday =
                  date.year == now.year &&
                  date.month == now.month &&
                  date.day == now.day;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: amount > 0
                        ? AppColors.primary.withValues(alpha: 0.1)
                        : context.cTextMuted.withValues(alpha: 0.1),
                    child: Text(
                      '${date.day}',
                      style: theme.textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: amount > 0
                            ? AppColors.primary
                            : context.cTextMuted,
                      ),
                    ),
                  ),
                  title: Text(
                    '${_dayName(date.weekday)}, ${date.day} ${_monthName(date.month)}',
                    style: theme.textTheme.bodyMedium!.copyWith(
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: Text(
                    CurrencyFormatter.format(amount),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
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
    Color color, {
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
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

  String _dayName(int weekday) {
    const names = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[weekday];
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
