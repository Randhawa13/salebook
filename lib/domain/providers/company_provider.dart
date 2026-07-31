import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/country/country_registry.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/tax_label_helper.dart';
import '../../data/local/database_service.dart';
import '../../data/models/company_model.dart';

final companyProvider = StateNotifierProvider<CompanyNotifier, CompanyModel?>((ref) {
  return CompanyNotifier();
});

class CompanyNotifier extends StateNotifier<CompanyModel?> {
  final _db = DatabaseService();

  CompanyNotifier() : super(null) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadCompany();
  }

  void loadCompany() {
    if (!mounted) return;
    if (_db.companyBox.isNotEmpty) {
      state = _db.companyBox.values.first;
    }
    _applyCountryToGlobals(state?.countryCode);
  }

  Future<void> updateCompany(CompanyModel company) async {
    await _db.companyBox.put(company.id, company);
    state = company;
    _applyCountryToGlobals(company.countryCode);
  }

  Future<void> saveCompany(CompanyModel company) async {
    if (state != null) {
      await state!.delete();
    }
    await _db.companyBox.put(company.id, company);
    state = company;
    _applyCountryToGlobals(company.countryCode);
  }

  /// Publishes the active country's currency and tax name to the global
  /// helpers so formatters and labels reflect the company's country law.
  void _applyCountryToGlobals(String? countryCode) {
    final config = CountryRegistry.getConfig(countryCode);
    CurrencyFormatter.currentCountryCode = countryCode;
    TaxLabels.setActiveTaxName(config.taxName);
  }
}
