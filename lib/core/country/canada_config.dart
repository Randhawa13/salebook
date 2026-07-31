import 'country_config.dart';
import 'tax_regime.dart';

/// Canada business configuration.
const canadaConfig = CountryConfig(
  countryCode: 'CA',
  name: 'Canada',
  currencyCode: 'CAD',
  currencySymbol: 'CA\$',
  decimalDigits: 2,
  defaultTaxRegime: TaxRegime.vat,
  defaultTaxRate: 5.0,
  supportedTaxRegimes: [TaxRegime.vat, TaxRegime.none],
  taxRegistrationLabel: 'Business Number',
  taxName: 'GST/HST',
  usesStates: true,
  regions: [
    'Alberta',
    'British Columbia',
    'Manitoba',
    'New Brunswick',
    'Newfoundland and Labrador',
    'Northwest Territories',
    'Nova Scotia',
    'Nunavut',
    'Ontario',
    'Prince Edward Island',
    'Quebec',
    'Saskatchewan',
    'Yukon',
  ],
  locale: 'en_CA',
);
