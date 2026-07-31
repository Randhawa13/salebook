import 'country_config.dart';
import 'tax_regime.dart';

/// United Kingdom business configuration (VAT 20%).
const ukConfig = CountryConfig(
  countryCode: 'GB',
  name: 'United Kingdom',
  currencyCode: 'GBP',
  currencySymbol: '£',
  decimalDigits: 2,
  defaultTaxRegime: TaxRegime.vat,
  defaultTaxRate: 20.0,
  supportedTaxRegimes: [TaxRegime.vat, TaxRegime.none],
  taxRegistrationLabel: 'VAT Number',
  taxName: 'VAT',
  usesStates: true,
  regions: [
    'England',
    'Scotland',
    'Wales',
    'Northern Ireland',
  ],
  locale: 'en_GB',
);
