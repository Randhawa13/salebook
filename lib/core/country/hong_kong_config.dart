import 'country_config.dart';
import 'tax_regime.dart';

/// Hong Kong business configuration. Hong Kong has no GST/VAT.
const hongKongConfig = CountryConfig(
  countryCode: 'HK',
  name: 'Hong Kong',
  currencyCode: 'HKD',
  currencySymbol: 'HK\$',
  decimalDigits: 2,
  defaultTaxRegime: TaxRegime.none,
  defaultTaxRate: 0.0,
  supportedTaxRegimes: [TaxRegime.none],
  taxRegistrationLabel: 'Business Registration No.',
  taxName: '',
  usesStates: false,
  regions: [
    'Hong Kong Island',
    'Kowloon',
    'New Territories',
  ],
  locale: 'en_HK',
);
