import 'tax_regime.dart';

/// Configuration for a supported country / business region.
///
/// This class is designed to be data-driven so adding a new country in the
/// future only requires creating a new instance and registering it in
/// [CountryRegistry].
class CountryConfig {
  /// ISO 3166-1 alpha-2 country code, e.g. 'IN', 'AE'.
  final String countryCode;

  /// Human-readable country name.
  final String name;

  /// Default currency code (ISO 4217), e.g. 'INR', 'AED'.
  final String currencyCode;

  /// Primary currency symbol, e.g. '₹', 'AED'.
  final String currencySymbol;

  /// Optional alternative currency symbol, e.g. 'د.إ' for AED.
  final String? alternateCurrencySymbol;

  /// Number of decimal digits used for amounts in this country.
  final int decimalDigits;

  /// Default tax regime for the country.
  final TaxRegime defaultTaxRegime;

  /// Default tax rate percentage for the country (e.g. 5 for UAE VAT).
  final double defaultTaxRate;

  /// Supported tax regimes in this country.
  final List<TaxRegime> supportedTaxRegimes;

  /// Label for the tax registration number, e.g. 'GSTIN' or 'TRN'.
  final String taxRegistrationLabel;

  /// Localized/legal name of the tax regime in this country, e.g. 'GST',
  /// 'VAT', 'Sales Tax', 'Consumption Tax'. Empty when no tax applies.
  final String taxName;

  /// Validator pattern for the tax registration number.
  /// If null, no format validation is applied.
  final RegExp? taxRegistrationPattern;

  /// Error message shown when the tax registration number is invalid.
  final String? taxRegistrationError;

  /// Label for the business identification/license number.
  final String? tradeLicenseLabel;

  /// Whether the country uses states/provinces.
  final bool usesStates;

  /// Whether the country uses emirates (UAE-specific).
  final bool usesEmirates;

  /// List of states/provinces/emirates for selection.
  final List<String> regions;

  /// Default locale used for number formatting, e.g. 'en_IN', 'en_AE'.
  final String locale;

  /// Whether QR codes on invoices should include payment links.
  final bool supportsPaymentQr;

  const CountryConfig({
    required this.countryCode,
    required this.name,
    required this.currencyCode,
    required this.currencySymbol,
    this.alternateCurrencySymbol,
    this.decimalDigits = 2,
    required this.defaultTaxRegime,
    this.defaultTaxRate = 0,
    required this.supportedTaxRegimes,
    required this.taxRegistrationLabel,
    this.taxName = '',
    this.taxRegistrationPattern,
    this.taxRegistrationError,
    this.tradeLicenseLabel,
    this.usesStates = false,
    this.usesEmirates = false,
    this.regions = const [],
    required this.locale,
    this.supportsPaymentQr = true,
  });
}
