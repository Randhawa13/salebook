import 'country_config.dart';
import 'tax_regime.dart';

/// Malaysia business configuration (SST - Sales & Service Tax).
const malaysiaConfig = CountryConfig(
  countryCode: 'MY',
  name: 'Malaysia',
  currencyCode: 'MYR',
  currencySymbol: 'RM',
  decimalDigits: 2,
  defaultTaxRegime: TaxRegime.vat,
  defaultTaxRate: 8.0,
  supportedTaxRegimes: [TaxRegime.vat, TaxRegime.none],
  taxRegistrationLabel: 'SST Number',
  taxName: 'SST',
  usesStates: true,
  regions: [
    'Johor', 'Kedah', 'Kelantan', 'Melaka', 'Negeri Sembilan', 'Pahang',
    'Penang', 'Perak', 'Perlis', 'Sabah', 'Sarawak', 'Selangor',
    'Terengganu', 'Kuala Lumpur', 'Labuan', 'Putrajaya',
  ],
  locale: 'en_MY',
);
