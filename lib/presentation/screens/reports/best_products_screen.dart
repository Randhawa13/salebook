import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../generated/app_localizations.dart';

class BestProductsScreen extends ConsumerWidget {
  const BestProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final invoices = ref.watch(invoiceProvider);
    final products = ref.watch(productProvider);

    // Aggregate sales by product
    final productStats = <String, _ProductStat>{};

    for (final inv in invoices) {
      for (final item in inv.items) {
        final pid = item.productId;
        final existing = productStats[pid];
        if (existing == null) {
          productStats[pid] = _ProductStat(
            productId: pid,
            productName: item.productName,
            quantitySold: item.quantity,
            revenue: item.totalAmount,
          );
        } else {
          productStats[pid] = existing.copyWith(
            quantitySold: existing.quantitySold + item.quantity,
            revenue: existing.revenue + item.totalAmount,
          );
        }
      }
    }

    // Add products with 0 sales
    for (final p in products) {
      if (!productStats.containsKey(p.id)) {
        productStats[p.id] = _ProductStat(
          productId: p.id,
          productName: p.name,
          quantitySold: 0,
          revenue: 0,
        );
      }
    }

    final sortedByRevenue = productStats.values.toList()
      ..sort((a, b) => b.revenue.compareTo(a.revenue));

    final sortedByQty = productStats.values.toList()
      ..sort((a, b) => b.quantitySold.compareTo(a.quantitySold));

    final topRevenue = sortedByRevenue.take(10).toList();
    final topQty = sortedByQty.take(10).toList();
    final neverSold = sortedByQty.where((p) => p.quantitySold == 0).toList();

    final totalRevenue = sortedByRevenue.fold(0.0, (s, p) => s + p.revenue);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.bestProducts),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.byRevenue),
              Tab(text: l10n.byQuantity),
              Tab(text: l10n.notSold),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildRevenueTab(context, topRevenue, totalRevenue, theme),
            _buildQuantityTab(context, topQty, theme),
            _buildNotSoldTab(context, neverSold, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildRevenueTab(
    BuildContext context,
    List<_ProductStat> products,
    double totalRevenue,
    ThemeData theme,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (products.isEmpty || products.every((p) => p.revenue == 0)) {
      return Center(child: Text(l10n.noSalesData));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final p = products[index];
        final percent = totalRevenue > 0 ? (p.revenue / totalRevenue) * 100 : 0;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: index < 3
                  ? [
                      Colors.amber,
                      Colors.grey,
                      Colors.orange,
                    ][index].withValues(alpha: 0.2)
                  : AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                '${index + 1}',
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: index < 3
                      ? [
                          Colors.amber.shade800,
                          Colors.grey.shade800,
                          Colors.orange.shade800,
                        ][index]
                      : AppColors.primary,
                ),
              ),
            ),
            title: Text(
              p.productName,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: totalRevenue > 0
                      ? p.revenue / sortedByRevenueFirst(products).revenue
                      : 0,
                  backgroundColor: theme.dividerColor,
                  valueColor: AlwaysStoppedAnimation(
                    index < 3 ? AppColors.success : AppColors.primary,
                  ),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: 4),
                Text(
                  '${percent.toStringAsFixed(1)}% of total revenue',
                  style: Theme.of(context).textTheme.labelSmall!,
                ),
              ],
            ),
            trailing: Text(
              CurrencyFormatter.format(p.revenue),
              style: Theme.of(
                context,
              ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
        );
      },
    );
  }

  Widget _buildQuantityTab(
    BuildContext context,
    List<_ProductStat> products,
    ThemeData theme,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (products.isEmpty || products.every((p) => p.quantitySold == 0)) {
      return Center(child: Text(l10n.noSalesData));
    }

    final maxQty = products.isEmpty ? 1 : products.first.quantitySold;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.where((p) => p.quantitySold > 0).length,
      itemBuilder: (context, index) {
        final p = products.where((p) => p.quantitySold > 0).elementAt(index);
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: index < 3
                  ? [
                      Colors.amber,
                      Colors.grey,
                      Colors.orange,
                    ][index].withValues(alpha: 0.2)
                  : AppColors.secondary.withValues(alpha: 0.1),
              child: Text(
                '${index + 1}',
                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                  fontWeight: FontWeight.bold,
                  color: index < 3
                      ? [
                          Colors.amber.shade800,
                          Colors.grey.shade800,
                          Colors.orange.shade800,
                        ][index]
                      : AppColors.secondary,
                ),
              ),
            ),
            title: Text(
              p.productName,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: maxQty > 0 ? p.quantitySold / maxQty : 0,
                  backgroundColor: theme.dividerColor,
                  valueColor: const AlwaysStoppedAnimation(AppColors.secondary),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: 4),
                Text(
                  '${p.quantitySold.toStringAsFixed(p.quantitySold == p.quantitySold.toInt() ? 0 : 1)} units sold',
                  style: Theme.of(context).textTheme.labelSmall!,
                ),
              ],
            ),
            trailing: Text(
              CurrencyFormatter.format(p.revenue),
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                fontWeight: FontWeight.bold,
                color: context.cTextSecondary,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotSoldTab(
    BuildContext context,
    List<_ProductStat> products,
    ThemeData theme,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (products.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded, size: 48, color: AppColors.success),
            const SizedBox(height: 12),
            Text(
              l10n.allProductsHaveSales,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(color: AppColors.success),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final p = products[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: AppColors.dangerLight,
              child: Icon(Icons.warning_rounded, color: AppColors.danger, size: 16),
            ),
            title: Text(
              p.productName,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              l10n.noSalesRecorded,
              style: Theme.of(
                context,
              ).textTheme.bodySmall!.copyWith(color: AppColors.danger),
            ),
            trailing: Text(
              '0 sold',
              style: Theme.of(context).textTheme.titleSmall!.copyWith(
                fontWeight: FontWeight.bold,
                color: context.cTextMuted,
              ),
            ),
          ),
        );
      },
    );
  }

  _ProductStat sortedByRevenueFirst(List<_ProductStat> list) {
    return list.reduce((a, b) => a.revenue > b.revenue ? a : b);
  }
}

class _ProductStat {
  final String productId;
  final String productName;
  final double quantitySold;
  final double revenue;

  _ProductStat({
    required this.productId,
    required this.productName,
    required this.quantitySold,
    required this.revenue,
  });

  _ProductStat copyWith({
    String? productId,
    String? productName,
    double? quantitySold,
    double? revenue,
  }) {
    return _ProductStat(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantitySold: quantitySold ?? this.quantitySold,
      revenue: revenue ?? this.revenue,
    );
  }
}
