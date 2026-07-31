import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/invoice_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/services/csv_export_service.dart';
import '../../../domain/services/excel_export_service.dart';
import '../../../generated/app_localizations.dart';

class SalesReportScreen extends ConsumerStatefulWidget {
  const SalesReportScreen({super.key});

  @override
  ConsumerState<SalesReportScreen> createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends ConsumerState<SalesReportScreen> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final invoices = ref.watch(invoiceProvider);
    final customers = ref.watch(customerProvider);
    final products = ref.watch(productProvider);
    final notifier = ref.read(invoiceProvider.notifier);

    final todaySales = _getTodaySales(invoices);
    final thisMonthSales = _getThisMonthSales(invoices);
    final thisYearSales = _getThisYearSales(invoices);

    final paidCount = invoices.where((i) => i.paymentStatus == 'Paid').length;
    final unpaidCount = invoices
        .where((i) => i.paymentStatus == 'Unpaid')
        .length;
    final partialCount = invoices
        .where((i) => i.paymentStatus == 'Partial')
        .length;
    final overdueCount = invoices.where((i) => i.isOverdue).length;

    final monthlyData = _getMonthlySales(invoices);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reports),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.download_rounded),
            onSelected: (v) => _handleExport(v, invoices, customers, products),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'excel', child: Text(l10n.exportExcel)),
              PopupMenuItem(value: 'csv', child: Text(l10n.exportCsv)),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards
            _buildSectionTitle(l10n.salesOverview),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SummaryCard(
                    title: l10n.today,
                    value: CurrencyFormatter.formatCompact(todaySales),
                    icon: Icons.today_rounded,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _SummaryCard(
                    title: l10n.thisMonth,
                    value: CurrencyFormatter.formatCompact(thisMonthSales),
                    icon: Icons.calendar_month_rounded,
                    color: AppColors.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SummaryCard(
              title: l10n.thisYear,
              value: CurrencyFormatter.formatCompact(thisYearSales),
              icon: Icons.calendar_today_rounded,
              color: Colors.purple,
            ),

            const SizedBox(height: 24),
            _buildSectionTitle(l10n.paymentStatusTitle),
            const SizedBox(height: 12),

            // Pie Chart
            if (invoices.isNotEmpty)
              AspectRatio(
                aspectRatio: 1.3,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              pieTouchData: PieTouchData(
                                touchCallback: (event, pieTouchResponse) {
                                  setState(() {
                                    if (!event.isInterestedForInteractions ||
                                        pieTouchResponse == null ||
                                        pieTouchResponse.touchedSection ==
                                            null) {
                                      _touchedIndex = -1;
                                      return;
                                    }
                                    _touchedIndex = pieTouchResponse
                                        .touchedSection!
                                        .touchedSectionIndex;
                                  });
                                },
                              ),
                              borderData: FlBorderData(show: false),
                              sectionsSpace: 2,
                              centerSpaceRadius: 40,
                              sections: _buildPieSections(
                                paid: paidCount,
                                unpaid: unpaidCount,
                                partial: partialCount,
                                overdue: overdueCount,
                              ),
                            ),
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLegend(
                              l10n.paid,
                              AppColors.success,
                              paidCount,
                            ),
                            _buildLegend(
                              l10n.unpaid,
                              AppColors.info,
                              unpaidCount,
                            ),
                            _buildLegend(
                              l10n.partial,
                              AppColors.warning,
                              partialCount,
                            ),
                            _buildLegend(
                              l10n.overdue,
                              AppColors.danger,
                              overdueCount,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              _EmptyChart(message: l10n.noInvoiceDataChart),

            const SizedBox(height: 24),
            _buildSectionTitle(l10n.monthlySalesTrend),
            const SizedBox(height: 12),

            // Bar Chart
            if (monthlyData.isNotEmpty)
              AspectRatio(
                aspectRatio: 1.5,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY:
                            monthlyData.values.reduce((a, b) => a > b ? a : b) *
                            1.2,
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final month = monthlyData.keys.elementAt(
                                groupIndex,
                              );
                              return BarTooltipItem(
                                CurrencyFormatter.format(rod.toY),
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index >= 0 && index < monthlyData.length) {
                                  final month = monthlyData.keys.elementAt(
                                    index,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      month,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall!,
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
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelSmall!,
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
                        gridData: const FlGridData(show: false),
                        borderData: FlBorderData(show: false),
                        barGroups: monthlyData.entries
                            .toList()
                            .asMap()
                            .entries
                            .map((entry) {
                              final index = entry.key;
                              final amount = entry.value.value;
                              return BarChartGroupData(
                                x: index,
                                barRods: [
                                  BarChartRodData(
                                    toY: amount,
                                    color: AppColors.primary,
                                    width: 20,
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(4),
                                    ),
                                  ),
                                ],
                              );
                            })
                            .toList(),
                      ),
                    ),
                  ),
                ),
              )
            else
              _EmptyChart(message: l10n.noMonthlyData),

            const SizedBox(height: 24),
            _buildSectionTitle(l10n.financialSummary),
            const SizedBox(height: 12),

            _buildSummaryTile(
              title: l10n.totalSales,
              value: notifier.getTotalSales(),
              icon: Icons.trending_up_rounded,
              color: AppColors.success,
            ),
            _buildSummaryTile(
              title: l10n.totalCollected,
              value: notifier.getTotalCollected(),
              icon: Icons.check_circle_rounded,
              color: AppColors.primary,
            ),
            _buildSummaryTile(
              title: l10n.totalReceivable,
              value: notifier.getTotalReceivable(),
              icon: Icons.pending_rounded,
              color: AppColors.warning,
            ),
            _buildSummaryTile(
              title: l10n.totalCustomers,
              value: customers.length.toDouble(),
              icon: Icons.people_rounded,
              color: AppColors.info,
              isCount: true,
            ),
            _buildSummaryTile(
              title: l10n.totalProducts,
              value: products.length.toDouble(),
              icon: Icons.inventory_2,
              color: Colors.teal,
              isCount: true,
            ),
            _buildSummaryTile(
              title: l10n.unpaidInvoices,
              value: notifier.getUnpaidCount().toDouble(),
              icon: Icons.receipt_long_rounded,
              color: AppColors.danger,
              isCount: true,
            ),
            _buildSummaryTile(
              title: l10n.overdueInvoices,
              value: notifier.getOverdueCount().toDouble(),
              icon: Icons.warning_rounded,
              color: AppColors.danger,
              isCount: true,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  List<PieChartSectionData> _buildPieSections({
    required int paid,
    required int unpaid,
    required int partial,
    required int overdue,
  }) {
    final total = paid + unpaid + partial + overdue;
    if (total == 0) return [];

    final data = [
      (paid, AppColors.success, 'Paid'),
      (unpaid, AppColors.info, 'Unpaid'),
      (partial, AppColors.warning, 'Partial'),
      (overdue, AppColors.danger, 'Overdue'),
    ];

    return data.asMap().entries.map((entry) {
      final index = entry.key;
      final (count, color, label) = entry.value;
      final isTouched = index == _touchedIndex;
      final radius = isTouched ? 60.0 : 50.0;
      final percentage = total > 0
          ? (count / total * 100).toStringAsFixed(1)
          : '0';

      return PieChartSectionData(
        color: color,
        value: count.toDouble(),
        title: count > 0 ? '$percentage%' : '',
        radius: radius,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        badgeWidget: count > 0
            ? Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Text(
                  '$count',
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              )
            : null,
        badgePositionPercentageOffset: 1.1,
      );
    }).toList();
  }

  Widget _buildLegend(String label, Color color, int count) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 8),
          Text('$label ($count)', style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }

  Widget _buildSummaryTile({
    required String title,
    required double value,
    required IconData icon,
    required Color color,
    bool isCount = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        title: Text(title),
        trailing: Text(
          isCount ? value.toInt().toString() : CurrencyFormatter.format(value),
          style: Theme.of(
            context,
          ).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  double _getTodaySales(List<InvoiceModel> invoices) {
    final now = DateTime.now();
    return invoices
        .where(
          (i) =>
              i.date.year == now.year &&
              i.date.month == now.month &&
              i.date.day == now.day,
        )
        .fold(0.0, (sum, i) => sum + i.totalAmount);
  }

  double _getThisMonthSales(List<InvoiceModel> invoices) {
    final now = DateTime.now();
    return invoices
        .where((i) => i.date.year == now.year && i.date.month == now.month)
        .fold(0.0, (sum, i) => sum + i.totalAmount);
  }

  double _getThisYearSales(List<InvoiceModel> invoices) {
    final now = DateTime.now();
    return invoices
        .where((i) => i.date.year == now.year)
        .fold(0.0, (sum, i) => sum + i.totalAmount);
  }

  Map<String, double> _getMonthlySales(List<InvoiceModel> invoices) {
    final Map<String, double> monthly = {};
    final now = DateTime.now();

    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final key =
          '${_monthName(month.month)} ${month.year.toString().substring(2)}';
      monthly[key] = 0;
    }

    for (final inv in invoices) {
      final key =
          '${_monthName(inv.date.month)} ${inv.date.year.toString().substring(2)}';
      if (monthly.containsKey(key)) {
        monthly[key] = monthly[key]! + inv.totalAmount;
      }
    }

    return monthly;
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

  Future<void> _handleExport(
    String type,
    List<InvoiceModel> invoices,
    List<dynamic> customers,
    List<dynamic> products,
  ) async {
    final company = ref.read(companyProvider);
    final l10n = AppLocalizations.of(context)!;
    if (type == 'excel') {
      await ExcelExportService.exportInvoices(invoices, company: company);
    } else {
      await CsvExportService.exportInvoices(invoices, company: company, l: l10n);
    }
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  final String message;

  const _EmptyChart({required this.message});

  @override
  Widget build(BuildContext context) {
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
            Text(message, style: Theme.of(context).textTheme.bodyMedium!),
          ],
        ),
      ),
    );
  }
}
