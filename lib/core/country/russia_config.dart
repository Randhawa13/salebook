import 'country_config.dart';
import 'tax_regime.dart';

/// Russia business configuration (VAT 20%).
const russiaConfig = CountryConfig(
  countryCode: 'RU',
  name: 'Russia',
  currencyCode: 'RUB',
  currencySymbol: '₽',
  decimalDigits: 2,
  defaultTaxRegime: TaxRegime.vat,
  defaultTaxRate: 20.0,
  supportedTaxRegimes: [TaxRegime.vat, TaxRegime.none],
  taxRegistrationLabel: 'INN',
  taxName: 'VAT',
  usesStates: true,
  regions: [
    'Moscow', 'Saint Petersburg', 'Sevastopol', 'Moscow Oblast',
    'Leningrad Oblast', 'Krasnodar Krai', 'Stavropol Krai',
    'Sverdlovsk Oblast', 'Novosibirsk Oblast', 'Nizhny Novgorod Oblast',
    'Samara Oblast', 'Rostov Oblast', 'Tatarstan', 'Bashkortostan',
    'Chelyabinsk Oblast', 'Voronezh Oblast', 'Krasnoyarsk Krai',
    'Primorsky Krai', 'Volgograd Oblast', 'Tula Oblast',
  ],
  locale: 'ru_RU',
);
