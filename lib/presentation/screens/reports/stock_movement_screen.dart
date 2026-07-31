import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../generated/app_localizations.dart';

class StockMovementScreen extends ConsumerWidget {
  const StockMovementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final invoices = ref.watch(invoiceProvider);
    final products = ref.watch(productProvider);

    // Calculate days since first invoice to determine movement speed
    final now = DateTime.now();
    final firstInvoiceDate = invoices.isEmpty
        ? now
        : invoices.map((i) => i.date).reduce((a, b) => a.isBefore(b) ? a : b);
    final totalDays = now.difference(firstInvoiceDate).inDays.clamp(1, 365);

    // Product movement stats
    final movementStats = <String, _MovementStat>{};

    for (final p in products) {
      movementStats[p.id] = _MovementStat(
        product: p,
        totalSold: 0,
        invoiceCount: 0,
      );
    }

    for (final inv in invoices) {
      for (final item in inv.items) {
        final stat = movementStats[item.productId];
        if (stat != null) {
          movementStats[item.productId] = stat.copyWith(
            totalSold: stat.totalSold + item.quantity,
            invoiceCount: stat.invoiceCount + 1,
          );
        }
      }
    }

    final stats = movementStats.values.toList();

    // Fast moving: high quantity sold per day, high turnover
    final fastMoving = stats.where((s) => s.dailyRate > 0).toList()
      ..sort((a, b) => b.dailyRate.compareTo(a.dailyRate));

    // Slow moving: low daily rate but some sales
    final slowMoving =
        stats.where((s) => s.dailyRate > 0 && s.dailyRate <= 0.5).toList()
          ..sort((a, b) => a.dailyRate.compareTo(b.dailyRate));

    // Dead stock: zero sales
    final deadStock = stats.where((s) => s.totalSold == 0).toList();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.stockMovement),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.fastMoving),
              Tab(text: l10n.slowMoving),
              Tab(text: l10n.deadStock),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildFastMoving(context, fastMoving, totalDays, theme),
            _buildSlowMoving(context, slowMoving, totalDays, theme),
            _buildDeadStock(context, deadStock, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildFastMoving(
    BuildContext context,
    List<_MovementStat> items,
    int totalDays,
    ThemeData theme,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (items.isEmpty) {
      return Center(child: Text(l10n.noSalesData));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.take(20).length,
      itemBuilder: (context, index) {
        final s = items[index];
        final turnover = s.product.stockQuantity > 0
            ? s.totalSold / (s.product.stockQuantity + s.totalSold)
            : 0.0;

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.success.withValues(alpha: 0.1),
              child: const Icon(
                Icons.trending_up_rounded,
                color: AppColors.success,
                size: 18,
              ),
            ),
            title: Text(
              s.product.name,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                LinearProgressIndicator(
                  value: turnover.clamp(0.0, 1.0),
                  backgroundColor: theme.dividerColor,
                  valueColor: const AlwaysStoppedAnimation(AppColors.success),
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
                const SizedBox(height: 4),
                Text(
                  '${s.totalSold.toStringAsFixed(s.totalSold == s.totalSold.toInt() ? 0 : 1)} sold • ${s.dailyRate.toStringAsFixed(1)}/day • ${(turnover * 100).toStringAsFixed(0)}% turnover',
                  style: Theme.of(context).textTheme.labelSmall!,
                ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${s.product.stockQuantity.toStringAsFixed(s.product.stockQuantity == s.product.stockQuantity.toInt() ? 0 : 1)}',
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  l10n.inStock,
                  style: Theme.of(context).textTheme.labelSmall!,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSlowMoving(
    BuildContext context,
    List<_MovementStat> items,
    int totalDays,
    ThemeData theme,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded, size: 48, color: AppColors.success),
            const SizedBox(height: 12),
            Text(
              l10n.noSlowMovingItems,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final s = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.warning.withValues(alpha: 0.1),
              child: const Icon(
                Icons.trending_flat_rounded,
                color: AppColors.warning,
                size: 18,
              ),
            ),
            title: Text(
              s.product.name,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              '${s.totalSold.toStringAsFixed(s.totalSold == s.totalSold.toInt() ? 0 : 1)} sold in $totalDays days • ${s.dailyRate.toStringAsFixed(2)}/day',
              style: Theme.of(context).textTheme.bodySmall!,
            ),
            trailing: Text(
              '${s.product.stockQuantity.toStringAsFixed(s.product.stockQuantity == s.product.stockQuantity.toInt() ? 0 : 1)} stock',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
            ),
          ),
        );
      },
    );
  }

  Widget _buildDeadStock(
    BuildContext context,
    List<_MovementStat> items,
    ThemeData theme,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.check_circle_rounded, size: 48, color: AppColors.success),
            const SizedBox(height: 12),
            Text(
              l10n.noDeadStock,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium!.copyWith(color: AppColors.success),
            ),
          ],
        ),
      );
    }

    final totalValue = items.fold(
      0.0,
      (s, i) => s + (i.product.stockQuantity * i.product.purchasePrice),
    );

    return Column(
      children: [
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.danger.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_rounded, color: AppColors.danger),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.itemsWithNoSales(items.length),
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.danger,
                      ),
                    ),
                    Text(
                      '${l10n.deadStockValue}: ${CurrencyFormatter.format(totalValue)}',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall!.copyWith(color: AppColors.danger),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: items.length,
            itemBuilder: (context, index) {
              final s = items[index];
              final value = s.product.stockQuantity * s.product.purchasePrice;
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.dangerLight,
                    child: Icon(Icons.block_rounded, color: AppColors.danger, size: 16),
                  ),
                  title: Text(
                    s.product.name,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    '${s.product.stockQuantity.toStringAsFixed(s.product.stockQuantity == s.product.stockQuantity.toInt() ? 0 : 1)} ${s.product.unit} • ${CurrencyFormatter.format(value)} tied up',
                    style: Theme.of(context).textTheme.bodySmall!,
                  ),
                  trailing: Text(
                    CurrencyFormatter.format(value),
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.danger,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _MovementStat {
  final dynamic product;
  final double totalSold;
  final int invoiceCount;

  _MovementStat({
    required this.product,
    required this.totalSold,
    required this.invoiceCount,
  });

  double get dailyRate => totalSold / 30; // approximate over last 30 days

  _MovementStat copyWith({
    dynamic product,
    double? totalSold,
    int? invoiceCount,
  }) {
    return _MovementStat(
      product: product ?? this.product,
      totalSold: totalSold ?? this.totalSold,
      invoiceCount: invoiceCount ?? this.invoiceCount,
    );
  }
}
