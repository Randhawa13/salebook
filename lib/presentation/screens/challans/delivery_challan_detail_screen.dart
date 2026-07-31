import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/local/database_service.dart';
import '../../../data/models/delivery_challan_model.dart';
import '../../../domain/providers/delivery_challan_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../generated/app_localizations.dart';

class DeliveryChallanDetailScreen extends ConsumerWidget {
  final DeliveryChallanModel challan;

  const DeliveryChallanDetailScreen({super.key, required this.challan});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(challan.challanNumber),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'delete') {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: Text(l10n.deleteChallan),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(l10n.cancel),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          ref
                              .read(deliveryChallanProvider.notifier)
                              .deleteChallan(challan.id);
                          Navigator.pop(context);
                          Navigator.pop(context);
                        },
                        child: Text(l10n.delete),
                      ),
                    ],
                  ),
                );
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  l10n.delete,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(color: AppColors.danger),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: AppColors.info.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.local_shipping_rounded, color: AppColors.info, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          challan.status,
                          style: Theme.of(context).textTheme.titleSmall!
                              .copyWith(
                                fontWeight: FontWeight.bold,
                                color: AppColors.info,
                              ),
                        ),
                        Text(
                          challan.customerName,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              context,
              l10n.date,
              DateFormatter.dayMonthYear(challan.date),
            ),
            if (challan.vehicleNumber != null)
              _buildInfoRow(context, l10n.vehicle, challan.vehicleNumber!),
            if (challan.driverName != null)
              _buildInfoRow(context, l10n.driverName, challan.driverName!),
            if (challan.deliveryAddress != null)
              _buildInfoRow(context, l10n.address, challan.deliveryAddress!),
            const SizedBox(height: 20),
            Text(
              l10n.items,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...challan.items.map(
              (item) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(
                    item.productName,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  trailing: Text(
                    '${l10n.quantityShort}: ${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (challan.status == 'Open')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _convertToInvoice(context, ref),
                  icon: const Icon(Icons.receipt_rounded),
                  label: Text(l10n.convertToInvoice),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall!),
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Future<void> _convertToInvoice(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final db = DatabaseService();

    // Resolve each challan line to a real product at its current sale price.
    final items = <Map<String, dynamic>>[];
    for (final line in challan.items) {
      final product = db.productBox.get(line.productId);
      if (product == null) continue;
      items.add({
        'product': product,
        'quantity': line.quantity,
        'rate': product.salePrice,
      });
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.convertToInvoiceHint)),
      );
      return;
    }

    final customer = db.customerBox.get(challan.customerId);

    await ref.read(invoiceProvider.notifier).createInvoice(
          customerId: challan.customerId,
          customerName: challan.customerName,
          customerGstin: customer?.gstin,
          items: items,
          customer: customer,
        );

    // Link the challan to the invoice that was just created.
    final latest = db.invoiceBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    final invoiceId = latest.isNotEmpty ? latest.first.id : '';
    await ref
        .read(deliveryChallanProvider.notifier)
        .convertToInvoice(challan.id, invoiceId);

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Invoice created from delivery challan')),
    );
    Navigator.pop(context);
  }
}
