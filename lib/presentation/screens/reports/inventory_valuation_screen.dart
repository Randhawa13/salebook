import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../generated/app_localizations.dart';

class InventoryValuationScreen extends ConsumerWidget {
  const InventoryValuationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    final valuationData = products
        .map((p) {
          final costValue = p.stockQuantity * p.purchasePrice;
          final saleValue = p.stockQuantity * p.salePrice;
          final potentialProfit = saleValue - costValue;
          return (
            product: p,
            costValue: costValue,
            saleValue: saleValue,
            potentialProfit: potentialProfit,
          );
        })
        .where((p) => p.product.stockQuantity > 0)
        .toList();

    valuationData.sort((a, b) => b.saleValue.compareTo(a.saleValue));

    final totalCost = valuationData.fold(0.0, (sum, p) => sum + p.costValue);
    final totalSale = valuationData.fold(0.0, (sum, p) => sum + p.saleValue);
    final totalProfit = valuationData.fold(
      0.0,
      (sum, p) => sum + p.potentialProfit,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventoryValuation)),
      body: Column(
        children: [
          // Summary cards
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        label: l10n.atCost,
                        value: totalCost,
                        color: AppColors.info,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryCard(
                        label: l10n.atSalePrice,
                        value: totalSale,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.success.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.success.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.trending_up_rounded, color: AppColors.success),
                      const SizedBox(width: 8),
                      Text(
                        '${l10n.potentialProfit}: ${CurrencyFormatter.format(totalProfit)}',
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // List
          Expanded(
            child: valuationData.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inventory_2_rounded,
                          size: 64,
                          color: theme.dividerColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.noStockAvailable,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: valuationData.length,
                    itemBuilder: (context, index) {
                      final p = valuationData[index];
                      return _ValuationCard(
                        productName: p.product.name,
                        stock: p.product.stockQuantity,
                        unit: p.product.unit,
                        costValue: p.costValue,
                        saleValue: p.saleValue,
                        profit: p.potentialProfit,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            CurrencyFormatter.format(value),
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _ValuationCard extends StatelessWidget {
  final String productName;
  final double stock;
  final String unit;
  final double costValue;
  final double saleValue;
  final double profit;

  const _ValuationCard({
    required this.productName,
    required this.stock,
    required this.unit,
    required this.costValue,
    required this.saleValue,
    required this.profit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.stock}: ${stock.toStringAsFixed(stock == stock.toInt() ? 0 : 1)} $unit',
                    style: Theme.of(context).textTheme.bodySmall!,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  CurrencyFormatter.format(saleValue),
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  '${l10n.cost}: ${CurrencyFormatter.format(costValue)}',
                  style: Theme.of(context).textTheme.labelSmall!,
                ),
                Text(
                  '+${CurrencyFormatter.format(profit)}',
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
