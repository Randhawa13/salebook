import 'country_config.dart';
import 'tax_regime.dart';

/// Europe (EU) business configuration.
///
/// EU member states share a common VAT regime and (for most) the Euro
/// currency, so they are represented as a single region here. The specific
/// country is captured via the [regions] picker.
const europeConfig = CountryConfig(
  countryCode: 'EU',
  name: 'Europe',
  currencyCode: 'EUR',
  currencySymbol: '€',
  decimalDigits: 2,
  defaultTaxRegime: TaxRegime.vat,
  defaultTaxRate: 20.0,
  supportedTaxRegimes: [TaxRegime.vat, TaxRegime.none],
  taxRegistrationLabel: 'VAT Number',
  taxName: 'VAT',
  usesStates: true,
  regions: [
    'Austria', 'Belgium', 'Bulgaria', 'Croatia', 'Cyprus', 'Czechia',
    'Denmark', 'Estonia', 'Finland', 'France', 'Germany', 'Greece',
    'Hungary', 'Ireland', 'Italy', 'Latvia', 'Lithuania', 'Luxembourg',
    'Malta', 'Netherlands', 'Poland', 'Portugal', 'Romania', 'Slovakia',
    'Slovenia', 'Spain', 'Sweden',
  ],
  locale: 'en_IE',
);
