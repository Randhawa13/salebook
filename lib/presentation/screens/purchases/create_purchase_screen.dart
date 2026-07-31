import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/tax_calculator.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../data/enums/gst_type.dart';
import '../../../data/enums/vat_type.dart';
import '../../../data/local/database_service.dart';
import '../../../data/models/company_model.dart';
import '../../../generated/app_localizations.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/purchase_provider.dart';
import '../products/product_picker_screen.dart';

class CreatePurchaseScreen extends ConsumerStatefulWidget {
  final String? prefillSupplier;
  final double? prefillAmount;
  final DateTime? prefillDate;

  const CreatePurchaseScreen({
    super.key,
    this.prefillSupplier,
    this.prefillAmount,
    this.prefillDate,
  });

  @override
  ConsumerState<CreatePurchaseScreen> createState() =>
      _CreatePurchaseScreenState();
}

class _CreatePurchaseScreenState extends ConsumerState<CreatePurchaseScreen> {
  final List<Map<String, dynamic>> _items = [];

  final _supplierController = TextEditingController();
  final _supplierGstinController = TextEditingController();
  final _notesController = TextEditingController();
  final _placeOfSupplyController = TextEditingController();
  DateTime _purchaseDate = DateTime.now();
  double _discount = 0;
  GstType _gstType = GstType.cgstSgst;

  @override
  void initState() {
    super.initState();
    if (widget.prefillSupplier != null) {
      _supplierController.text = widget.prefillSupplier!;
    }
    if (widget.prefillDate != null) {
      _purchaseDate = widget.prefillDate!;
    }
  }

  @override
  void dispose() {
    _supplierController.dispose();
    _supplierGstinController.dispose();
    _notesController.dispose();
    _placeOfSupplyController.dispose();
    super.dispose();
  }

  TaxParams get _taxParams {
    final company = DatabaseService().companyBox.isNotEmpty
        ? DatabaseService().companyBox.values.first as CompanyModel?
        : null;
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final regime = company?.taxRegime ?? countryConfig.defaultTaxRegime;
    return TaxParams(
      regime: regime,
      gstType: _gstType,
      vatType: VatType.exclusive,
    );
  }

  CalculatedInvoice get _taxResult => TaxCalculator.calculateInvoice(
    items: _items,
    invoiceDiscount: _discount,
    params: _taxParams,
  );

  double get _subTotal => _taxResult.subTotal;
  double get _totalCgst => _taxResult.totalCgst;
  double get _totalSgst => _taxResult.totalSgst;
  double get _totalIgst => _taxResult.totalIgst;
  double get _totalVat => _taxResult.taxSummary
      .where((c) => c.label.toLowerCase().contains('vat'))
      .fold<double>(0, (sum, c) => sum + c.amount);
  double get _total => _taxResult.totalAmount;

  @override
  Widget build(BuildContext context) {
    final products = ref.watch(productProvider);
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isVat = _taxParams.regime == TaxRegime.vat;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createPurchase),
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              onPressed: _savePurchase,
              child: Text(
                l10n.save,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Supplier
                _buildSectionTitle(l10n.supplier),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _supplierController,
                  decoration: InputDecoration(
                    labelText: l10n.supplierName,
                    prefixIcon: const Icon(Icons.business_rounded),
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _supplierGstinController,
                  decoration: InputDecoration(
                    labelText: l10n.supplierGstinOptional,
                    prefixIcon: const Icon(Icons.numbers),
                  ),
                ),

                const SizedBox(height: 20),

                // Date
                _buildDatePicker(
                  label: l10n.purchaseDate,
                  date: _purchaseDate,
                  onTap: () => _pickDate(
                    context,
                    (d) => setState(() => _purchaseDate = d),
                  ),
                ),

                if (_taxParams.regime != TaxRegime.vat) ...[
                  const SizedBox(height: 12),
                  _buildSectionTitle(l10n.gstType),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<GstType>(
                    value: _gstType,
                    decoration: InputDecoration(
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    items: GstType.values.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(switch (type) {
                          GstType.cgstSgst => l10n.cgstSgst,
                          GstType.igst => l10n.igst,
                          GstType.none => l10n.noGst,
                        }),
                      );
                    }).toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _gstType = v);
                    },
                  ),
                  const SizedBox(height: 12),
                ] else
                  const SizedBox(height: 12),
                TextFormField(
                  controller: _placeOfSupplyController,
                  decoration: InputDecoration(
                    labelText: l10n.placeOfSupply,
                    hintText: l10n.optional,
                    prefixIcon: const Icon(Icons.location_on_outlined),
                    border: const OutlineInputBorder(),
                  ),
                  textCapitalization: TextCapitalization.words,
                ),

                const SizedBox(height: 20),
                _buildSectionTitle(l10n.items),
                const SizedBox(height: 8),

                if (_items.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      border: Border.all(color: theme.dividerColor),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        l10n.noItemsAdded,
                        style: Theme.of(context).textTheme.bodySmall!,
                      ),
                    ),
                  )
                else
                  Column(
                    children: _items.asMap().entries.map((entry) {
                      final index = entry.key;
                      final item = entry.value;
                      final product = item['product'] as ProductModel;
                      final qty = (item['quantity'] as num).toDouble();
                      final rate = (item['rate'] as num).toDouble();
                      final line = TaxCalculator.calculateLine(
                        product: product,
                        quantity: qty,
                        rate: rate,
                        itemDiscount: 0,
                        params: _taxParams,
                      );

                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          title: Text(
                            product.name,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${qty.toStringAsFixed(product.unit == 'PCS' ? 0 : 2)} ${product.unit} × ${_formatAmount(rate)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _formatAmount(line.totalAmount),
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  if (_taxParams.regime != TaxRegime.none)
                                    Text(
                                      '${TaxLabels.regimeTax(l10n, isVat: isVat)}: ${_formatAmount(line.taxAmount)}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.labelSmall!,
                                    ),
                                ],
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.danger,
                                ),
                                onPressed: () =>
                                    setState(() => _items.removeAt(index)),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => _showAddItemDialog(products),
                    icon: const Icon(Icons.add_rounded),
                    label: Text(l10n.addItemLabel),
                  ),
                ),

                const SizedBox(height: 20),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.notes,
                    hintText: l10n.optionalNotes,
                  ),
                  maxLines: 2,
                ),

                const SizedBox(height: 20),
                TextFormField(
                  initialValue: _discount.toString(),
                  decoration: InputDecoration(
                    labelText: '${l10n.discount} (${countryConfig.currencySymbol})',
                    prefixIcon: const Icon(Icons.discount_rounded),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (v) =>
                      setState(() => _discount = double.tryParse(v) ?? 0),
                ),

                const SizedBox(height: 80),
              ],
            ),
          ),

          if (_items.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildSummaryRow(l10n.subTotal, _subTotal),
                    if (_taxParams.regime == TaxRegime.vat && _totalVat > 0)
                      _buildSummaryRow(TaxLabels.component(l10n, 'VAT'), _totalVat)
                    else if (_gstType == GstType.cgstSgst) ...[
                      _buildSummaryRow(TaxLabels.component(l10n, 'CGST'), _totalCgst),
                      _buildSummaryRow(TaxLabels.component(l10n, 'SGST'), _totalSgst),
                    ] else if (_gstType == GstType.igst)
                      _buildSummaryRow(TaxLabels.component(l10n, 'IGST'), _totalIgst),
                    if (_discount > 0)
                      _buildSummaryRow(l10n.discount, -_discount),
                    const Divider(),
                    _buildSummaryRow(l10n.totalLabel, _total, isBold: true),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _savePurchase,
                        child: Text(
                          '${l10n.save} - ${_formatAmount(_total)}',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.bodySmall!.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).textTheme.bodyMedium?.color,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).dividerColor),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall!.copyWith(
                color: Theme.of(context).textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  '${date.day}/${date.month}/${date.year}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _formatAmount(double amount) => CurrencyFormatter.format(
        amount,
        countryCode: ref.read(companyProvider)?.countryCode,
      );

  Widget _buildSummaryRow(String label, double value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isBold ? context.cText : context.cTextSecondary,
            ),
          ),
          Text(
            _formatAmount(value),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: isBold ? AppColors.primary : context.cText,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate(
    BuildContext context,
    Function(DateTime) onSelect,
  ) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) onSelect(picked);
  }

  Future<void> _showAddItemDialog(List<ProductModel> products) async {
    final selectedProduct = await Navigator.push<ProductModel>(
      context,
      MaterialPageRoute(builder: (_) => const ProductPickerScreen()),
    );

    if (selectedProduct == null || !mounted) return;

    final qtyController = TextEditingController(text: '1');
    final rateController = TextEditingController(
      text: selectedProduct.purchasePrice.toString(),
    );

    if (!mounted) return;
    final l10n = AppLocalizations.of(context)!;
    final company = ref.read(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(selectedProduct.name),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${l10n.stock}: ${selectedProduct.stockQuantity.toStringAsFixed(selectedProduct.stockQuantity == selectedProduct.stockQuantity.toInt() ? 0 : 1)} ${selectedProduct.unit}',
                style: Theme.of(context).textTheme.bodyMedium!,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: qtyController,
                decoration: InputDecoration(
                  labelText: l10n.quantity,
                  prefixIcon: const Icon(Icons.numbers),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: rateController,
                decoration: InputDecoration(
                  labelText: l10n.purchaseRate,
                  prefixText: '${countryConfig.currencySymbol} ',
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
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
            onPressed: () {
              final qty = double.tryParse(qtyController.text) ?? 1;
              final rate =
                  double.tryParse(rateController.text) ??
                  selectedProduct.purchasePrice;

              setState(() {
                _items.add({
                  'product': selectedProduct,
                  'quantity': qty,
                  'rate': rate,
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

  Future<void> _savePurchase() async {
    final l10n = AppLocalizations.of(context)!;
    if (_supplierController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pleaseEnterSupplierName)));
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pleaseAddAtLeastOneItem)));
      return;
    }

    try {
      await ref
          .read(purchaseProvider.notifier)
          .createPurchase(
            supplierName: _supplierController.text.trim(),
            supplierGstin: _supplierGstinController.text.trim().isEmpty
                ? null
                : _supplierGstinController.text.trim(),
            items: _items,
            discount: _discount,
            notes: _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
            isGstInvoice: _gstType != GstType.none,
            placeOfSupply: _placeOfSupplyController.text.trim().isEmpty
                ? null
                : _placeOfSupplyController.text.trim(),
            gstType: _gstType,
          );

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.purchaseRecorded)));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
