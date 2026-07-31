import 'country_config.dart';
import 'tax_regime.dart';

/// United Arab Emirates business configuration.
const uaeConfig = CountryConfig(
  countryCode: 'AE',
  name: 'United Arab Emirates',
  currencyCode: 'AED',
  currencySymbol: 'AED',
  alternateCurrencySymbol: 'د.إ',
  decimalDigits: 2,
  defaultTaxRegime: TaxRegime.vat,
  defaultTaxRate: 5.0,
  supportedTaxRegimes: [TaxRegime.vat, TaxRegime.none],
  taxRegistrationLabel: 'TRN',
  taxName: 'VAT',
  taxRegistrationPattern: null, // TRN format varies; keep flexible
  taxRegistrationError: 'Enter a valid TRN',
  tradeLicenseLabel: 'Trade License Number',
  usesStates: false,
  usesEmirates: true,
  regions: [
    'Abu Dhabi',
    'Dubai',
    'Sharjah',
    'Ajman',
    'Umm Al Quwain',
    'Ras Al Khaimah',
    'Fujairah',
  ],
  locale: 'en_AE',
  supportsPaymentQr: true,
);
