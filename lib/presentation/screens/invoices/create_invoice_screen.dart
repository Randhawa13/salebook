import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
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
import '../../../data/models/customer_model.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../generated/app_localizations.dart';
import '../products/barcode_scanner_screen.dart';
import '../products/product_picker_screen.dart';

class CreateInvoiceScreen extends ConsumerStatefulWidget {
  final bool isQuotation;

  const CreateInvoiceScreen({super.key, this.isQuotation = false});

  @override
  ConsumerState<CreateInvoiceScreen> createState() =>
      _CreateInvoiceScreenState();
}

class _CreateInvoiceScreenState extends ConsumerState<CreateInvoiceScreen> {
  final List<Map<String, dynamic>> _items = [];

  CustomerModel? _selectedCustomer;
  bool _isAddingNewCustomer = false;
  final _newCustomerNameController = TextEditingController();
  final _newCustomerPhoneController = TextEditingController();

  DateTime _invoiceDate = DateTime.now();
  DateTime? _dueDate;
  double _discount = 0;
  double _discountPercent = 0;
  String _discountType = 'rupees'; // 'rupees' or 'percent'
  final _notesController = TextEditingController();
  final _placeOfSupplyController = TextEditingController();
  GstType _gstType = GstType.cgstSgst;

  @override
  void dispose() {
    _notesController.dispose();
    _placeOfSupplyController.dispose();
    _newCustomerNameController.dispose();
    _newCustomerPhoneController.dispose();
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

  double get _grossSubTotal => _items.fold(0.0, (sum, item) {
    final qty = (item['quantity'] as num).toDouble();
    final rate = (item['rate'] as num).toDouble();
    return sum + (qty * rate);
  });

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
    final customers = ref.watch(customerProvider);
    final products = ref.watch(productProvider);
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final l10n = AppLocalizations.of(context)!;
    final isVat = _taxParams.regime == TaxRegime.vat;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isQuotation ? l10n.createQuotation : l10n.createInvoice,
        ),
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              onPressed: _saveInvoice,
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
                // Customer Selection
                _buildSectionTitle(l10n.customer),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text(l10n.selectExisting),
                        selected: !_isAddingNewCustomer,
                        onSelected: (_) =>
                            setState(() => _isAddingNewCustomer = false),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: Text(l10n.addNew),
                        selected: _isAddingNewCustomer,
                        onSelected: (_) {
                          setState(() {
                            _isAddingNewCustomer = true;
                            _selectedCustomer = null;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_isAddingNewCustomer) ...[
                  TextFormField(
                    controller: _newCustomerNameController,
                    decoration: InputDecoration(
                      labelText: l10n.customerName,
                      prefixIcon: const Icon(Icons.person_rounded),
                      border: const OutlineInputBorder(),
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _newCustomerPhoneController,
                    decoration: InputDecoration(
                      labelText: l10n.phoneNumber,
                      prefixIcon: const Icon(Icons.phone_rounded),
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.phone,
                  ),
                ] else ...[
                  InkWell(
                    onTap: () => _showCustomerPicker(customers),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        border: Border.all(color: context.cBorder),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.person_rounded, color: context.cTextMuted),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _selectedCustomer?.name ??
                                      l10n.selectCustomer,
                                  style: Theme.of(context).textTheme.bodyMedium!
                                      .copyWith(
                                        fontWeight: _selectedCustomer != null
                                            ? FontWeight.w600
                                            : null,
                                        color: _selectedCustomer != null
                                            ? context.cText
                                            : context.cTextMuted,
                                      ),
                                ),
                                if (_selectedCustomer?.phone != null)
                                  Text(
                                    _selectedCustomer!.phone!,
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodySmall!,
                                  ),
                              ],
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: context.cTextMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                // Date & GST Toggle
                Row(
                  children: [
                    Expanded(
                      child: _buildDatePicker(
                        label: widget.isQuotation
                            ? l10n.quotationDate
                            : l10n.invoiceDate,
                        date: _invoiceDate,
                        onTap: () => _pickDate(
                          context,
                          (d) => setState(() => _invoiceDate = d),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildDatePicker(
                        label: '${l10n.dueDateLabel} (${l10n.optional})',
                        date: _dueDate,
                        onTap: () => _pickDate(
                          context,
                          (d) => setState(() => _dueDate = d),
                        ),
                      ),
                    ),
                  ],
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

                // Items List
                if (_items.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      border: Border.all(color: context.cBorder),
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
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showAddItemDialog(products),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(l10n.addItemLabel),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanBarcode(products),
                        icon: const Icon(Icons.qr_code_scanner_rounded),
                        label: Text(l10n.scanLabel),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                TextFormField(
                  controller: _notesController,
                  decoration: InputDecoration(
                    labelText: l10n.notes,
                    hintText: l10n.optionalNotesCustomer,
                  ),
                  maxLines: 2,
                ),

                const SizedBox(height: 20),
                _buildSectionTitle(l10n.discount),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: Text(l10n.rupeesLabel(countryConfig.currencySymbol)),
                        selected: _discountType == 'rupees',
                        onSelected: (_) => setState(() {
                          _discountType = 'rupees';
                          _discountPercent = 0;
                        }),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('% Percent'),
                        selected: _discountType == 'percent',
                        onSelected: (_) => setState(() {
                          _discountType = 'percent';
                          _discount = 0;
                        }),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (_discountType == 'rupees')
                  TextFormField(
                    initialValue: _discount > 0 ? _discount.toString() : '',
                    decoration: InputDecoration(
                      labelText: l10n.discountAmount(countryConfig.currencySymbol),
                      prefixIcon: const Icon(Icons.discount_rounded),
                      prefixText: '${countryConfig.currencySymbol} ',
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (v) =>
                        setState(() => _discount = double.tryParse(v) ?? 0),
                  )
                else
                  TextFormField(
                    initialValue: _discountPercent > 0
                        ? _discountPercent.toString()
                        : '',
                    decoration: InputDecoration(
                      labelText: l10n.discountPercentage,
                      prefixIcon: const Icon(Icons.percent_rounded),
                      suffixText: '%',
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (v) {
                      final percent = double.tryParse(v) ?? 0;
                      setState(() {
                        _discountPercent = percent;
                        _discount = (_grossSubTotal * percent / 100);
                      });
                    },
                  ),
                if (_discountType == 'percent' && _discount > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 4),
                    child: Text(
                      'Discount value: ${_formatAmount(_discount)}',
                      style: Theme.of(context).textTheme.bodySmall!,
                    ),
                  ),

                const SizedBox(height: 80),
              ],
            ),
          ),

          // Bottom Summary Bar
          if (_items.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.cSurface,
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
                      _buildSummaryRow(
                        _discountType == 'percent'
                            ? '${l10n.discount} ($_discountPercent%)'
                            : l10n.discount,
                        -_discount,
                      ),
                    const Divider(),
                    _buildSummaryRow(l10n.totalLabel, _total, isBold: true),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveInvoice,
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
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: context.cBorder),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.labelSmall!),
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
                  date != null
                      ? '${date.day}/${date.month}/${date.year}'
                      : 'Select',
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

  String _formatAmount(double amount) => CurrencyFormatter.format(
        amount,
        countryCode: ref.read(companyProvider)?.countryCode,
      );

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

  void _showCustomerPicker(List<CustomerModel> customers) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.selectCustomer,
                style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.builder(
                itemCount: customers.length,
                itemBuilder: (_, index) {
                  final c = customers[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Text(
                        c.name[0].toUpperCase(),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    title: Text(c.name),
                    subtitle: c.phone != null ? Text(c.phone!) : null,
                    onTap: () {
                      setState(() {
                        _selectedCustomer = c;
                        _placeOfSupplyController.text = c.state ?? '';
                      });
                      Navigator.pop(context);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddItemDialog(List<ProductModel> products) async {
    final selectedProduct = await Navigator.push<ProductModel>(
      context,
      MaterialPageRoute(builder: (_) => const ProductPickerScreen()),
    );

    if (selectedProduct == null || !mounted) return;

    final qtyController = TextEditingController(text: '1');
    final rateController = TextEditingController(
      text: selectedProduct.salePrice.toString(),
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
                  labelText: l10n.rate,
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
                  selectedProduct.salePrice;

              if (qty > selectedProduct.stockQuantity) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      l10n.onlyAvailable(selectedProduct.stockQuantity),
                    ),
                  ),
                );
                return;
              }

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

  Future<void> _saveInvoice() async {
    final l10n = AppLocalizations.of(context)!;
    CustomerModel? customer = _selectedCustomer;

    if (_isAddingNewCustomer) {
      final name = _newCustomerNameController.text.trim();
      if (name.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.pleaseEnterCustomerName)));
        return;
      }
      final now = DateTime.now();
      final newCustomer = CustomerModel(
        id: const Uuid().v4(),
        name: name,
        phone: _newCustomerPhoneController.text.trim().isEmpty
            ? null
            : _newCustomerPhoneController.text.trim(),
        createdAt: now,
        updatedAt: now,
      );
      await ref.read(customerProvider.notifier).addCustomer(newCustomer);
      customer = newCustomer;
    }

    if (customer == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pleaseSelectCustomer)));
      return;
    }

    if (_items.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.pleaseAddAtLeastOneItem)));
      return;
    }

    // Check for duplicate invoice today
    final allInvoices = ref.read(invoiceProvider);
    final today = DateTime.now();
    final duplicate = allInvoices
        .where(
          (i) =>
              i.customerId == customer!.id &&
              i.date.day == today.day &&
              i.date.month == today.month &&
              i.date.year == today.year &&
              (i.totalAmount - _total).abs() < 1,
        )
        .firstOrNull;

    if (duplicate != null) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(l10n.duplicateInvoiceTitle),
          content: Text(l10n.duplicateInvoice(duplicate.invoiceNumber)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.createAnyway),
            ),
          ],
        ),
      );
      if (proceed != true) return;
    }

    try {
      await ref
          .read(invoiceProvider.notifier)
          .createInvoice(
            customerId: customer.id,
            customerName: customer.name,
            customerGstin: customer.gstin,
            customer: customer,
            items: _items,
            discount: _discount,
            dueDate: _dueDate,
            notes: _notesController.text.trim().isEmpty
                ? null
                : _notesController.text.trim(),
            isGstInvoice: _gstType != GstType.none,
            invoiceType: widget.isQuotation ? 'Quotation' : l10n.taxInvoice,
            placeOfSupply: _placeOfSupplyController.text.trim().isEmpty
                ? null
                : _placeOfSupplyController.text.trim(),
            gstType: _gstType,
          );

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${l10n.error}: $e')),
        );
      }
    }
  }

  Future<void> _scanBarcode(List<ProductModel> products) async {
    final l10n = AppLocalizations.of(context)!;
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (barcode == null) return;

    final product = products.cast<ProductModel?>().firstWhere(
      (p) => p?.barcode == barcode,
      orElse: () => null,
    );

    if (product == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.noProductFoundBarcode(barcode))),
        );
      }
      return;
    }

    if (product.stockQuantity <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.productOutOfStock(product.name))),
        );
      }
      return;
    }

    setState(() {
      _items.add({
        'product': product,
        'quantity': 1.0,
        'rate': product.salePrice,
      });
    });

    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.added(product.name))));
    }
  }
}
