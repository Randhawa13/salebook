import 'country_config.dart';
import 'tax_regime.dart';

/// Japan business configuration (consumption tax 10%).
const japanConfig = CountryConfig(
  countryCode: 'JP',
  name: 'Japan',
  currencyCode: 'JPY',
  currencySymbol: '¥',
  decimalDigits: 0,
  defaultTaxRegime: TaxRegime.vat,
  defaultTaxRate: 10.0,
  supportedTaxRegimes: [TaxRegime.vat, TaxRegime.none],
  taxRegistrationLabel: 'Corporate Number',
  taxName: 'Consumption Tax',
  usesStates: true,
  regions: [
    'Hokkaido', 'Aomori', 'Iwate', 'Miyagi', 'Akita', 'Yamagata', 'Fukushima',
    'Ibaraki', 'Tochigi', 'Gunma', 'Saitama', 'Chiba', 'Tokyo', 'Kanagawa',
    'Niigata', 'Toyama', 'Ishikawa', 'Fukui', 'Yamanashi', 'Nagano', 'Gifu',
    'Shizuoka', 'Aichi', 'Mie', 'Shiga', 'Kyoto', 'Osaka', 'Hyogo', 'Nara',
    'Wakayama', 'Tottori', 'Shimane', 'Okayama', 'Hiroshima', 'Yamaguchi',
    'Tokushima', 'Kagawa', 'Ehime', 'Kochi', 'Fukuoka', 'Saga', 'Nagasaki',
    'Kumamoto', 'Oita', 'Miyazaki', 'Kagoshima', 'Okinawa',
  ],
  locale: 'ja_JP',
);
