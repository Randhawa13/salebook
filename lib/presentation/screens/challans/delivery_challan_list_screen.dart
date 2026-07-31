import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/delivery_challan_provider.dart';
import '../products/product_picker_screen.dart';
import '../../../generated/app_localizations.dart';
import 'delivery_challan_detail_screen.dart';

class DeliveryChallanListScreen extends ConsumerWidget {
  const DeliveryChallanListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final challans = ref.watch(deliveryChallanProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.deliveryChallans)),
      body: challans.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.local_shipping_rounded,
                    size: 64,
                    color: theme.dividerColor,
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.noChallans, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text(
                    l10n.createDeliveryNotes,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: challans.length,
              itemBuilder: (context, index) {
                final c = challans[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DeliveryChallanDetailScreen(challan: c),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: c.status == 'Open'
                                      ? AppColors.info.withValues(alpha: 0.1)
                                      : AppColors.success.withValues(
                                          alpha: 0.1,
                                        ),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  c.status,
                                  style: Theme.of(context).textTheme.labelSmall!
                                      .copyWith(
                                        fontWeight: FontWeight.bold,
                                        color: c.status == 'Open'
                                            ? AppColors.info
                                            : AppColors.success,
                                      ),
                                ),
                              ),
                              Text(
                                c.challanNumber,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            c.customerName,
                            style: Theme.of(context).textTheme.titleLarge!
                                .copyWith(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${c.items.length} item${c.items.length > 1 ? 's' : ''} • ${c.date.day}/${c.date.month}/${c.date.year}',
                          ),
                          if (c.vehicleNumber != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              '${l10n.vehicleNumber}: ${c.vehicleNumber}',
                              style: Theme.of(context).textTheme.bodySmall!,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateChallanDialog(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.challan),
      ),
    );
  }

  void _showCreateChallanDialog(BuildContext context, WidgetRef ref) {
    final customers = ref.read(customerProvider);
    final products = ref.read(productProvider);

    showDialog(
      context: context,
      builder: (_) =>
          _CreateChallanDialog(customers: customers, products: products),
    );
  }
}

class _CreateChallanDialog extends ConsumerStatefulWidget {
  final List<dynamic> customers;
  final List<ProductModel> products;

  const _CreateChallanDialog({required this.customers, required this.products});

  @override
  ConsumerState<_CreateChallanDialog> createState() =>
      _CreateChallanDialogState();
}

class _CreateChallanDialogState extends ConsumerState<_CreateChallanDialog> {
  dynamic _selectedCustomer;
  final List<Map<String, dynamic>> _items = [];
  final _vehicleController = TextEditingController();
  final _driverController = TextEditingController();
  final _addressController = TextEditingController();

  @override
  void dispose() {
    _vehicleController.dispose();
    _driverController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.createDeliveryChallan),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField(
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.customer),
              items: widget.customers
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Text(c.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _selectedCustomer = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _vehicleController,
              decoration: InputDecoration(labelText: l10n.vehicleNumber),
            ),
            TextFormField(
              controller: _driverController,
              decoration: InputDecoration(labelText: l10n.driverName),
            ),
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(labelText: l10n.deliveryAddress),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            if (_items.isNotEmpty)
              Column(
                children: _items.asMap().entries.map((e) {
                  final item = e.value;
                  return ListTile(
                    dense: true,
                    title: Text(
                      item['product'].name,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    subtitle: Text(
                      '${l10n.quantityShort}: ${item['quantity']}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: () => setState(() => _items.removeAt(e.key)),
                    ),
                  );
                }).toList(),
              ),
            OutlinedButton.icon(
              onPressed: () => _showAddItemDialog(),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.addItemLabel),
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
            if (_selectedCustomer == null || _items.isEmpty) return;
            try {
              await ref
                  .read(deliveryChallanProvider.notifier)
                  .createChallan(
                    customerId: _selectedCustomer.id,
                    customerName: _selectedCustomer.name,
                    items: _items,
                    vehicleNumber: _vehicleController.text.trim().isEmpty
                        ? null
                        : _vehicleController.text.trim(),
                    driverName: _driverController.text.trim().isEmpty
                        ? null
                        : _driverController.text.trim(),
                    deliveryAddress: _addressController.text.trim().isEmpty
                        ? null
                        : _addressController.text.trim(),
                  );
              if (context.mounted) Navigator.pop(context);
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error: $e')),
                );
              }
            }
          },
          child: Text(l10n.create),
        ),
      ],
    );
  }

  Future<void> _showAddItemDialog() async {
    final selectedProduct = await Navigator.push<ProductModel>(
      context,
      MaterialPageRoute(builder: (_) => const ProductPickerScreen()),
    );

    if (selectedProduct == null || !mounted) return;

    final qtyController = TextEditingController(text: '1');

    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(selectedProduct.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${l10n.stock}: ${selectedProduct.stockQuantity.toStringAsFixed(selectedProduct.stockQuantity == selectedProduct.stockQuantity.toInt() ? 0 : 1)} ${selectedProduct.unit}',
              style: Theme.of(context).textTheme.bodyMedium!,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: qtyController,
              decoration: InputDecoration(labelText: l10n.quantity),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _items.add({
                  'product': selectedProduct,
                  'quantity': double.tryParse(qtyController.text) ?? 1,
                });
              });
              Navigator.pop(context);
            },
            child: Text(l10n.add),
          ),
        ],
      ),
    );
  }
}
