import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../generated/app_localizations.dart';

class ItemProfitReportScreen extends ConsumerWidget {
  const ItemProfitReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productProvider);
    final invoices = ref.watch(invoiceProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    // Calculate profit per product
    final itemProfits = products
        .map((product) {
          double totalQty = 0;
          double totalRevenue = 0;
          double totalCost = 0;

          for (final invoice in invoices) {
            for (final item in invoice.items) {
              if (item.productId == product.id) {
                totalQty += item.quantity;
                totalRevenue += item.amount;
                totalCost += item.quantity * product.purchasePrice;
              }
            }
          }

          final profit = totalRevenue - totalCost;
          final margin = totalRevenue > 0 ? (profit / totalRevenue) * 100 : 0.0;

          return (
            product: product,
            qty: totalQty,
            revenue: totalRevenue,
            cost: totalCost,
            profit: profit,
            margin: margin,
          );
        })
        .where((p) => p.qty > 0)
        .toList();

    itemProfits.sort((a, b) => b.profit.compareTo(a.profit));

    final totalProfit = itemProfits.fold(0.0, (sum, p) => sum + p.profit);
    final totalRevenue = itemProfits.fold(0.0, (sum, p) => sum + p.revenue);
    final avgMargin = totalRevenue > 0 ? (totalProfit / totalRevenue) * 100 : 0;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.itemWiseProfit)),
      body: Column(
        children: [
          // Summary card
          Card(
            margin: const EdgeInsets.all(16),
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.totalProfit,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(totalProfit),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.avgMargin}: ${avgMargin.toStringAsFixed(1)}%',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer.withValues(
                        alpha: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // List
          Expanded(
            child: itemProfits.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 64,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.noSalesData,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: itemProfits.length,
                    itemBuilder: (context, index) {
                      final p = itemProfits[index];
                      return _ItemProfitCard(
                        productName: p.product.name,
                        qty: p.qty,
                        revenue: p.revenue,
                        cost: p.cost,
                        profit: p.profit,
                        margin: p.margin,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _ItemProfitCard extends StatelessWidget {
  final String productName;
  final double qty;
  final double revenue;
  final double cost;
  final double profit;
  final double margin;

  const _ItemProfitCard({
    required this.productName,
    required this.qty,
    required this.revenue,
    required this.cost,
    required this.profit,
    required this.margin,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isProfit = profit >= 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    productName,
                    style: theme.textTheme.titleLarge!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isProfit
                        ? AppColors.success.withValues(alpha: 0.1)
                        : AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Text(
                    '${isProfit ? '+' : ''}${margin.toStringAsFixed(1)}%',
                    style: theme.textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isProfit ? AppColors.success : AppColors.danger,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildStat(
                    l10n.qtySold,
                    qty.toStringAsFixed(qty == qty.toInt() ? 0 : 1),
                    theme,
                  ),
                ),
                Expanded(
                  child: _buildStat(
                    l10n.revenue,
                    CurrencyFormatter.format(revenue),
                    theme,
                  ),
                ),
                Expanded(
                  child: _buildStat(
                    l10n.cost,
                    CurrencyFormatter.format(cost),
                    theme,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isProfit
                          ? AppColors.success.withValues(alpha: 0.08)
                          : AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isProfit ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                          size: 16,
                          color: isProfit
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${l10n.profit}: ${CurrencyFormatter.format(profit)}',
                          style: theme.textTheme.bodySmall!.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isProfit
                                ? AppColors.success
                                : AppColors.danger,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, ThemeData theme) {
    return Column(
      children: [
        Text(label, style: theme.textTheme.labelSmall!),
        Text(
          value,
          style: theme.textTheme.bodySmall!.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }
}
