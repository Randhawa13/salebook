import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/stock_adjustment_provider.dart';
import '../../../generated/app_localizations.dart';
import '../products/product_picker_screen.dart';

class StockAdjustmentScreen extends ConsumerWidget {
  const StockAdjustmentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productProvider);
    final adjustments = ref.watch(stockAdjustmentProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.stockAdjustment)),
      body: Column(
        children: [
          // Adjustment button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _showAdjustmentDialog(context, ref, products),
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.newAdjustment),
              ),
            ),
          ),
          // History
          Expanded(
            child: adjustments.isEmpty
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
                          l10n.noAdjustments,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: adjustments.length,
                    itemBuilder: (context, index) {
                      final adj = adjustments[index];
                      final isIncrease = adj.type == 'Increase';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: isIncrease
                                ? AppColors.success.withValues(alpha: 0.1)
                                : AppColors.danger.withValues(alpha: 0.1),
                            child: Icon(
                              isIncrease
                                  ? Icons.arrow_upward_rounded
                                  : Icons.arrow_downward_rounded,
                              color: isIncrease
                                  ? AppColors.success
                                  : AppColors.danger,
                            ),
                          ),
                          title: Text(
                            adj.productName,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${adj.reason} • ${adj.date.day}/${adj.date.month}/${adj.date.year}',
                          ),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${isIncrease ? '+' : '-'}${adj.quantity.toStringAsFixed(0)}',
                                style: Theme.of(context).textTheme.titleSmall!
                                    .copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: isIncrease
                                          ? AppColors.success
                                          : AppColors.danger,
                                    ),
                              ),
                              Text(
                                '${adj.stockBefore.toStringAsFixed(0)} → ${adj.stockAfter.toStringAsFixed(0)}',
                                style: Theme.of(context).textTheme.labelSmall!,
                              ),
                            ],
                          ),
                          onLongPress: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: Text(l10n.deleteAdjustment),
                                content: Text(l10n.deleteAdjustmentConfirm),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(l10n.cancel),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      ref
                                          .read(
                                            stockAdjustmentProvider.notifier,
                                          )
                                          .deleteAdjustment(adj.id);
                                      Navigator.pop(context);
                                    },
                                    child: Text(l10n.delete),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAdjustmentDialog(
    BuildContext context,
    WidgetRef ref,
    List<ProductModel> products,
  ) async {
    final selectedProduct = await Navigator.push<ProductModel>(
      context,
      MaterialPageRoute(builder: (_) => const ProductPickerScreen()),
    );

    if (selectedProduct == null || !context.mounted) return;

    final l10n = AppLocalizations.of(context)!;
    final qtyController = TextEditingController();
    final reasonController = TextEditingController();
    String adjustmentType = 'Increase';

    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(selectedProduct.name),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${l10n.currentStock}: ${selectedProduct.stockQuantity.toStringAsFixed(selectedProduct.stockQuantity == selectedProduct.stockQuantity.toInt() ? 0 : 1)} ${selectedProduct.unit}',
                  style: Theme.of(context).textTheme.bodyMedium!,
                ),
                const SizedBox(height: 12),
                SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                      value: 'Increase',
                      label: Text(l10n.increase),
                    ),
                    ButtonSegment(
                      value: 'Decrease',
                      label: Text(l10n.decrease),
                    ),
                  ],
                  selected: {adjustmentType},
                  onSelectionChanged: (s) =>
                      setState(() => adjustmentType = s.first),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: qtyController,
                  decoration: InputDecoration(labelText: l10n.quantity),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: reasonController,
                  decoration: InputDecoration(
                    labelText: l10n.reason,
                    hintText: l10n.egDamagedFoundExtra,
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () async {
                final qty = double.tryParse(qtyController.text) ?? 0;
                if (qty <= 0) return;

                try {
                  await ref
                      .read(stockAdjustmentProvider.notifier)
                      .addAdjustment(
                        productId: selectedProduct.id,
                        quantity: qty,
                        type: adjustmentType,
                        reason: reasonController.text.trim().isEmpty
                            ? 'Manual adjustment'
                            : reasonController.text.trim(),
                      );
                  if (context.mounted) Navigator.pop(context);
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text(e.toString())));
                  }
                }
              },
              child: Text(l10n.adjustLabel),
            ),
          ],
        ),
      ),
    );
  }
}
