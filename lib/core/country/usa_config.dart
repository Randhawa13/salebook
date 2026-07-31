import 'country_config.dart';
import 'tax_regime.dart';

/// United States business configuration. Sales tax is state/county level, so
/// the default rate is 0 and is set per product.
const usaConfig = CountryConfig(
  countryCode: 'US',
  name: 'United States',
  currencyCode: 'USD',
  currencySymbol: '\$',
  decimalDigits: 2,
  defaultTaxRegime: TaxRegime.vat,
  defaultTaxRate: 0.0,
  supportedTaxRegimes: [TaxRegime.vat, TaxRegime.none],
  taxRegistrationLabel: 'Tax ID (EIN)',
  taxName: 'Sales Tax',
  usesStates: true,
  regions: [
    'Alabama', 'Alaska', 'Arizona', 'Arkansas', 'California', 'Colorado',
    'Connecticut', 'Delaware', 'District of Columbia', 'Florida', 'Georgia',
    'Hawaii', 'Idaho', 'Illinois', 'Indiana', 'Iowa', 'Kansas', 'Kentucky',
    'Louisiana', 'Maine', 'Maryland', 'Massachusetts', 'Michigan',
    'Minnesota', 'Mississippi', 'Missouri', 'Montana', 'Nebraska', 'Nevada',
    'New Hampshire', 'New Jersey', 'New Mexico', 'New York',
    'North Carolina', 'North Dakota', 'Ohio', 'Oklahoma', 'Oregon',
    'Pennsylvania', 'Rhode Island', 'South Carolina', 'South Dakota',
    'Tennessee', 'Texas', 'Utah', 'Vermont', 'Virginia', 'Washington',
    'West Virginia', 'Wisconsin', 'Wyoming',
  ],
  locale: 'en_US',
);
