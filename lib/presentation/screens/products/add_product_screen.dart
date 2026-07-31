import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../core/utils/tax_calculator.dart';
import '../../../core/utils/validators.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../data/local/database_service.dart';
import '../../../data/models/company_model.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../generated/app_localizations.dart';
import 'barcode_scanner_screen.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  final ProductModel? product;

  const AddProductScreen({super.key, this.product});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descController;
  late final TextEditingController _hsnController;
  late final TextEditingController _purchasePriceController;
  late final TextEditingController _salePriceController;
  late final TextEditingController _stockController;
  late final TextEditingController _unitController;
  late final TextEditingController _gstController;
  late final TextEditingController _barcodeController;
  late final TextEditingController _alertController;
  late final TextEditingController _batchController;
  DateTime? _expiryDate;

  final List<String> _units = [
    'PCS',
    'KG',
    'LTR',
    'MTR',
    'BOX',
    'SET',
    'PAIR',
    'PACK',
  ];
  TaxParams get _taxParams {
    final company = DatabaseService().companyBox.isNotEmpty
        ? DatabaseService().companyBox.values.first as CompanyModel?
        : null;
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final regime = company?.taxRegime ?? countryConfig.defaultTaxRegime;
    return TaxParams(regime: regime);
  }

  bool get _isGst => _taxParams.regime == TaxRegime.gst;

  /// Default tax rate for the active company's country (e.g. 19 for Germany,
  /// 10 for Japan, 18 for India). New products start at this rate.
  double get _defaultRate {
    final company = DatabaseService().companyBox.isNotEmpty
        ? DatabaseService().companyBox.values.first as CompanyModel?
        : null;
    return CountryRegistry.getConfig(company?.countryCode).defaultTaxRate;
  }

  /// Tax-rate options for the picker. Always includes the country default and
  /// the currently-entered value so the dropdown always has a valid selection.
  List<double> get _availableRates {
    final rates = <double>{
      0, 3, 5, 7, 8, 10, 12, 13, 18, 19, 20, 21, 22, 23, 25, 27, 28,
    };
    rates.add(_defaultRate);
    final entered = double.tryParse(_gstController.text);
    if (entered != null) rates.add(entered);
    return rates.toList()..sort();
  }

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name);
    _descController = TextEditingController(text: p?.description);
    _hsnController = TextEditingController(text: p?.hsnCode);
    _purchasePriceController = TextEditingController(
      text: p?.purchasePrice.toString(),
    );
    _salePriceController = TextEditingController(text: p?.salePrice.toString());
    _stockController = TextEditingController(text: p?.stockQuantity.toString());
    _unitController = TextEditingController(text: p?.unit ?? 'PCS');
    _gstController = TextEditingController(
      text: (_isGst
              ? (p?.gstRate ?? _defaultRate)
              : (p?.vatRate ?? _defaultRate))
          .toString(),
    );
    _barcodeController = TextEditingController(text: p?.barcode);
    _alertController = TextEditingController(
      text: (p?.lowStockAlert ?? 5).toString(),
    );
    _batchController = TextEditingController(text: p?.batchNumber);
    _expiryDate = p?.expiryDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _hsnController.dispose();
    _purchasePriceController.dispose();
    _salePriceController.dispose();
    _stockController.dispose();
    _unitController.dispose();
    _gstController.dispose();
    _barcodeController.dispose();
    _alertController.dispose();
    _batchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.product != null;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editProduct : AppStrings.addProduct),
      ),
      resizeToAvoidBottomInset: true,
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            16,
            16,
            16 + MediaQuery.of(context).viewInsets.bottom,
          ),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: AppStrings.productName,
                prefixIcon: Icon(Icons.label_rounded),
              ),
              validator: (v) => Validators.required(v, 'Product name'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(
                labelText: AppStrings.description,
                prefixIcon: Icon(Icons.description_rounded),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _hsnController,
              decoration: InputDecoration(
                labelText: l10n.hsnCode,
                prefixIcon: const Icon(Icons.numbers),
                hintText: l10n.optional,
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _purchasePriceController,
                    decoration: InputDecoration(
                      labelText: AppStrings.purchasePrice,
                      prefixIcon: Icon(Icons.arrow_downward_rounded),
                      prefixText: '${countryConfig.currencySymbol} ',
                    ),
                    keyboardType: TextInputType.number,
                    validator: Validators.amount,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _salePriceController,
                    decoration: InputDecoration(
                      labelText: AppStrings.salePrice,
                      prefixIcon: Icon(Icons.arrow_upward_rounded),
                      prefixText: '${countryConfig.currencySymbol} ',
                    ),
                    keyboardType: TextInputType.number,
                    validator: Validators.amount,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _stockController,
                    decoration: const InputDecoration(
                      labelText: AppStrings.stockQuantity,
                      prefixIcon: Icon(Icons.inventory_2_rounded),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) => Validators.positiveNumber(v, 'Stock'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    isExpanded: true,
                    value: _unitController.text,
                    decoration: const InputDecoration(
                      labelText: AppStrings.unit,
                      prefixIcon: Icon(Icons.straighten_rounded),
                    ),
                    items: _units
                        .map(
                          (u) => DropdownMenuItem(
                            value: u,
                            child: Text(u, overflow: TextOverflow.ellipsis),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => _unitController.text = v ?? 'PCS',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<double>(
                    value: double.tryParse(_gstController.text) ?? _defaultRate,
                    decoration: InputDecoration(
                      labelText: TaxLabels.rateLabel(l10n, isVat: !_isGst),
                      prefixIcon: const Icon(Icons.percent_rounded),
                    ),
                    items: _availableRates
                        .map(
                          (r) => DropdownMenuItem(
                            value: r,
                            child: Text('${r.toStringAsFixed(0)}%'),
                          ),
                        )
                        .toList(),
                    onChanged: (v) => _gstController.text = v.toString(),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _alertController,
                    decoration: const InputDecoration(
                      labelText: AppStrings.lowStockAlert,
                      prefixIcon: Icon(Icons.notifications_rounded),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _barcodeController,
              decoration: InputDecoration(
                labelText: AppStrings.barcode,
                prefixIcon: const Icon(Icons.qr_code_rounded),
                hintText: l10n.optional,
                suffixIcon: IconButton(
                  icon: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
                  onPressed: _scanBarcode,
                  tooltip: l10n.scanBarcode,
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _batchController,
              decoration: InputDecoration(
                labelText: l10n.batchNumber,
                prefixIcon: const Icon(Icons.batch_prediction_rounded),
                hintText: l10n.optional,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate:
                      _expiryDate ??
                      DateTime.now().add(const Duration(days: 365)),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2035),
                );
                if (picked != null) {
                  setState(() => _expiryDate = picked);
                }
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).dividerColor),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.expiryDate,
                          style: Theme.of(context).textTheme.labelSmall!
                              .copyWith(
                                color: Theme.of(
                                  context,
                                ).textTheme.bodySmall?.color,
                              ),
                        ),
                        Text(
                          _expiryDate != null
                              ? '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                              : l10n.notSet,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(isEditing ? l10n.update : AppStrings.save),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final now = DateTime.now();
    final product = ProductModel(
      id: widget.product?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      description: _descController.text.trim().isEmpty
          ? null
          : _descController.text.trim(),
      hsnCode: _hsnController.text.trim().isEmpty
          ? null
          : _hsnController.text.trim(),
      purchasePrice: double.parse(_purchasePriceController.text.trim()),
      salePrice: double.parse(_salePriceController.text.trim()),
      stockQuantity: double.parse(_stockController.text.trim()),
      unit: _unitController.text,
      gstRate: _isGst
          ? (double.tryParse(_gstController.text) ?? _defaultRate)
          : (widget.product?.gstRate ?? _defaultRate),
      vatRate: _isGst
          ? (widget.product?.vatRate ?? _defaultRate)
          : (double.tryParse(_gstController.text) ?? _defaultRate),
      barcode: _barcodeController.text.trim().isEmpty
          ? null
          : _barcodeController.text.trim(),
      lowStockAlert: double.tryParse(_alertController.text) ?? 5,
      batchNumber: _batchController.text.trim().isEmpty
          ? null
          : _batchController.text.trim(),
      expiryDate: _expiryDate,
      createdAt: widget.product?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (widget.product != null) {
        await ref.read(productProvider.notifier).updateProduct(product);
      } else {
        await ref.read(productProvider.notifier).addProduct(product);
      }
      if (mounted) Navigator.pop(context, product);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _scanBarcode() async {
    final result = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (result != null) {
      setState(() => _barcodeController.text = result);
    }
  }
}
