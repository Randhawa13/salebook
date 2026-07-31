import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/country/country_config.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/country_flag.dart';
import '../../../core/country/tax_regime.dart';
import '../../../data/models/company_model.dart';
import '../../../domain/providers/auth_provider.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../generated/app_localizations.dart';
import '../../../routes/app_router.dart';

class SetupCompanyScreen extends ConsumerStatefulWidget {
  const SetupCompanyScreen({super.key});

  @override
  ConsumerState<SetupCompanyScreen> createState() => _SetupCompanyScreenState();
}

class _SetupCompanyScreenState extends ConsumerState<SetupCompanyScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  final _gstinController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _taxRegistrationController = TextEditingController();
  final _regionController = TextEditingController();
  String? _logoPath;
  bool _isSaving = false;
  late CountryConfig _countryConfig;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider)?.displayName;
    final email = ref.read(authProvider)?.email;
    _nameController = TextEditingController(text: user ?? '');
    _emailController = TextEditingController(text: email ?? '');
    _countryConfig = CountryRegistry.configs.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _gstinController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _taxRegistrationController.dispose();
    _regionController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _logoPath = picked.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final now = DateTime.now();
    final region = _regionController.text.trim();
    final company = CompanyModel(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      email: _emailController.text.trim().isEmpty
          ? null
          : _emailController.text.trim(),
      gstin: _countryConfig.countryCode == 'IN' && _gstinController.text.trim().isNotEmpty
          ? _gstinController.text.trim()
          : null,
      taxRegistrationNumber: _countryConfig.countryCode != 'IN' &&
              _taxRegistrationController.text.trim().isNotEmpty
          ? _taxRegistrationController.text.trim()
          : null,
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      address: _addressController.text.trim().isEmpty
          ? null
          : _addressController.text.trim(),
      state: _countryConfig.usesStates && region.isNotEmpty ? region : null,
      emirate: _countryConfig.usesEmirates && region.isNotEmpty ? region : null,
      logoPath: _logoPath,
      createdAt: now,
      updatedAt: now,
      countryCode: _countryConfig.countryCode,
      taxRegimeCode: _countryConfig.defaultTaxRegime.code,
      currencyCode: _countryConfig.currencyCode,
      currencySymbol: _countryConfig.currencySymbol,
    );

    await ref.read(companyProvider.notifier).saveCompany(company);

    if (mounted) {
      Navigator.pushReplacementNamed(context, AppRouter.dashboard);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.setupCompany),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.setupCompanySubtitle,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: GestureDetector(
                  onTap: _pickLogo,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.3),
                      ),
                      image: _logoPath != null
                          ? DecorationImage(
                              image: FileImage(File(_logoPath!)),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: _logoPath == null
                        ? const Icon(
                            Icons.add_photo_alternate_rounded,
                            color: AppColors.primary,
                            size: 40,
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton(
                  onPressed: _pickLogo,
                  child: Text(_logoPath == null ? l10n.addLogo : l10n.changeLogo),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: l10n.businessName,
                  prefixIcon: const Icon(Icons.business_rounded),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return l10n.requiredField;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: l10n.email,
                  prefixIcon: const Icon(Icons.email_rounded),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: l10n.phone,
                  prefixIcon: const Icon(Icons.phone_rounded),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<CountryConfig>(
                value: _countryConfig,
                decoration: InputDecoration(
                  labelText: l10n.country,
                  prefixIcon: const Icon(Icons.public_rounded),
                ),
                items: CountryRegistry.configs.map((config) {
                  return DropdownMenuItem(
                    value: config,
                    child: Row(
                      children: [
                        Text(countryFlag(config.countryCode),
                            style: const TextStyle(fontSize: 18)),
                        const SizedBox(width: 8),
                        Flexible(child: Text(config.name)),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (config) {
                  if (config == null) return;
                  setState(() {
                    _countryConfig = config;
                    _gstinController.clear();
                    _taxRegistrationController.clear();
                    _regionController.clear();
                  });
                },
              ),
              const SizedBox(height: 16),
              if (_countryConfig.countryCode == 'IN')
                TextFormField(
                  controller: _gstinController,
                  decoration: InputDecoration(
                    labelText: l10n.gstin,
                    prefixIcon: const Icon(Icons.confirmation_number_rounded),
                  ),
                  textCapitalization: TextCapitalization.characters,
                )
              else
                TextFormField(
                  controller: _taxRegistrationController,
                  decoration: InputDecoration(
                    labelText: _countryConfig.taxRegistrationLabel,
                    prefixIcon: const Icon(Icons.confirmation_number_rounded),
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
              if (_countryConfig.regions.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _regionController.text.isEmpty
                      ? null
                      : _regionController.text,
                  decoration: InputDecoration(
                    labelText: _countryConfig.usesEmirates
                        ? l10n.emirate
                        : l10n.state,
                    prefixIcon: const Icon(Icons.map_rounded),
                  ),
                  items: _countryConfig.regions.map((region) {
                    return DropdownMenuItem(value: region, child: Text(region));
                  }).toList(),
                  onChanged: (value) {
                    _regionController.text = value ?? '';
                  },
                ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: _isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded),
                label: Text(l10n.saveAndContinue),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
