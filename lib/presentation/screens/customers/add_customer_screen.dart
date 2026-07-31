import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/customer_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../generated/app_localizations.dart';

class AddCustomerScreen extends ConsumerStatefulWidget {
  final CustomerModel? customer;

  const AddCustomerScreen({super.key, this.customer});

  @override
  ConsumerState<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends ConsumerState<AddCustomerScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  late final TextEditingController _gstinController;
  late final TextEditingController _taxRegistrationController;
  late final TextEditingController _stateController;
  late final TextEditingController _emirateController;
  late final TextEditingController _cityController;
  late final TextEditingController _pincodeController;
  late bool _isSupplier;

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _nameController = TextEditingController(text: c?.name);
    _phoneController = TextEditingController(text: c?.phone);
    _emailController = TextEditingController(text: c?.email);
    _addressController = TextEditingController(text: c?.address);
    _gstinController = TextEditingController(text: c?.gstin);
    _taxRegistrationController = TextEditingController(
      text: c?.taxRegistrationNumber,
    );
    _stateController = TextEditingController(text: c?.state);
    _emirateController = TextEditingController(text: c?.emirate);
    _cityController = TextEditingController(text: c?.city);
    _pincodeController = TextEditingController(text: c?.pincode);
    _isSupplier = c?.isSupplier ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _gstinController.dispose();
    _taxRegistrationController.dispose();
    _stateController.dispose();
    _emirateController.dispose();
    _cityController.dispose();
    _pincodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isEditing = widget.customer != null;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editCustomer : l10n.addCustomer),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: AppStrings.customerName,
                prefixIcon: Icon(Icons.person_rounded),
              ),
              validator: (v) => Validators.required(v, 'Name'),
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              decoration: InputDecoration(
                labelText: l10n.phone,
                prefixIcon: const Icon(Icons.phone_rounded),
              ),
              keyboardType: TextInputType.phone,
              maxLength: 10,
              validator: Validators.phone,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(
                labelText: l10n.email,
                prefixIcon: const Icon(Icons.email_rounded),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            if (countryConfig.countryCode == 'IN')
              TextFormField(
                controller: _gstinController,
                decoration: InputDecoration(
                  labelText: l10n.gstin,
                  prefixIcon: const Icon(Icons.numbers),
                  hintText: '${countryConfig.taxRegistrationLabel} (optional)',
                ),
                textCapitalization: TextCapitalization.characters,
                validator: Validators.gstin,
              )
            else
              TextFormField(
                controller: _taxRegistrationController,
                decoration: InputDecoration(
                  labelText: countryConfig.taxRegistrationLabel,
                  prefixIcon: const Icon(Icons.numbers),
                ),
                textCapitalization: TextCapitalization.characters,
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _addressController,
              decoration: InputDecoration(
                labelText: l10n.address,
                prefixIcon: const Icon(Icons.location_on_rounded),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _cityController,
                    decoration: InputDecoration(
                      labelText: l10n.city,
                      prefixIcon: const Icon(Icons.location_city_rounded),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: countryConfig.regions.isNotEmpty
                      ? DropdownButtonFormField<String>(
                          value: countryConfig.usesStates
                              ? _stateController.text.isEmpty
                                  ? null
                                  : _stateController.text
                              : _emirateController.text.isEmpty
                                  ? null
                                  : _emirateController.text,
                          decoration: InputDecoration(
                            labelText: countryConfig.usesEmirates
                                ? l10n.emirate
                                : l10n.state,
                            prefixIcon: const Icon(Icons.map_rounded),
                          ),
                          items: countryConfig.regions.map((region) {
                            return DropdownMenuItem(
                              value: region,
                              child: Text(region),
                            );
                          }).toList(),
                          onChanged: (value) {
                            if (countryConfig.usesStates) {
                              _stateController.text = value ?? '';
                            } else {
                              _emirateController.text = value ?? '';
                            }
                          },
                        )
                      : TextFormField(
                          controller: _stateController,
                          decoration: InputDecoration(
                            labelText: l10n.state,
                            prefixIcon: const Icon(Icons.map_rounded),
                          ),
                        ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _pincodeController,
              decoration: InputDecoration(
                labelText: l10n.pincode,
                prefixIcon: const Icon(Icons.pin_drop_rounded),
              ),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text(l10n.thisIsASupplier),
              subtitle: Text(l10n.markIfSupplier),
              value: _isSupplier,
              onChanged: (v) => setState(() => _isSupplier = v),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _save,
                child: Text(isEditing ? l10n.update : l10n.save),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final company = ref.read(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final now = DateTime.now();
    final customer = CustomerModel(
      id: widget.customer?.id ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      gstin: countryConfig.countryCode == 'IN' &&
              _gstinController.text.trim().isNotEmpty
          ? _gstinController.text.trim().toUpperCase()
          : null,
      taxRegistrationNumber: countryConfig.countryCode != 'IN' &&
              _taxRegistrationController.text.trim().isNotEmpty
          ? _taxRegistrationController.text.trim().toUpperCase()
          : null,
      state: countryConfig.usesStates && _stateController.text.trim().isNotEmpty
          ? _stateController.text.trim()
          : null,
      emirate: countryConfig.usesEmirates &&
              _emirateController.text.trim().isNotEmpty
          ? _emirateController.text.trim()
          : null,
      city: _cityController.text.trim().isEmpty
          ? null
          : _cityController.text.trim(),
      pincode: _pincodeController.text.trim().isEmpty
          ? null
          : _pincodeController.text.trim(),
      isSupplier: _isSupplier,
      balance: widget.customer?.balance ?? 0,
      createdAt: widget.customer?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      if (widget.customer != null) {
        await ref.read(customerProvider.notifier).updateCustomer(customer);
      } else {
        await ref.read(customerProvider.notifier).addCustomer(customer);
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }
}
