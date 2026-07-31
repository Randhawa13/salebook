import 'package:intl/intl.dart';

import '../country/country_registry.dart';

/// Formats monetary amounts using the configured country currency.
///
/// The formatter defaults to the company currency when no explicit currency is
/// provided. This keeps existing call sites working while supporting multiple
/// countries.
class CurrencyFormatter {
  CurrencyFormatter._();

  static final NumberFormat _decimalFormat = NumberFormat('#,##0.00');

  static String? _currentCountryCode;

  /// Sets the country code to use when [format]/[formatCompact] are called
  /// without an explicit [countryCode]. Providers should update this whenever
  /// the active company changes.
  static set currentCountryCode(String? code) => _currentCountryCode = code;

  static String? get currentCountryCode => _currentCountryCode;

  static String? get _defaultCountryCode => _currentCountryCode;

  /// Formats [amount] with the currency symbol, e.g. AED 1,234.50 or ₹1,234.50.
  ///
  /// [countryCode] and [currencySymbol] are optional. If omitted, the company
  /// country config is used.
  static String format(
    double amount, {
    String? countryCode,
    String? currencySymbol,
  }) {
    final effectiveCountryCode = countryCode ?? _defaultCountryCode;
    final symbol = _resolveSymbol(countryCode: effectiveCountryCode, currencySymbol: currencySymbol);
    final config = CountryRegistry.getConfig(effectiveCountryCode);
    final formatter = NumberFormat.currency(
      locale: config.locale,
      symbol: symbol,
      decimalDigits: config.decimalDigits,
    );
    return formatter.format(amount);
  }

  /// Formats [amount] in compact form, e.g. AED 1.2K.
  static String formatCompact(
    double amount, {
    String? countryCode,
    String? currencySymbol,
  }) {
    final effectiveCountryCode = countryCode ?? _defaultCountryCode;
    final symbol = _resolveSymbol(countryCode: effectiveCountryCode, currencySymbol: currencySymbol);
    final config = CountryRegistry.getConfig(effectiveCountryCode);
    final formatter = NumberFormat.compactCurrency(
      locale: config.locale,
      symbol: symbol,
      decimalDigits: config.decimalDigits,
    );
    return formatter.format(amount);
  }

  /// Formats [amount] without any currency symbol.
  static String formatWithoutSymbol(double amount) {
    return _decimalFormat.format(amount);
  }

  /// Formats [amount] as a whole number without decimals or symbol.
  static String formatInteger(double amount) {
    return NumberFormat('#,##0').format(amount);
  }

  /// Parses a user-entered amount string, stripping currency symbols.
  static double parse(String value) {
    final clean = value.replaceAll(RegExp(r'[^0-9.]'), '');
    return double.tryParse(clean) ?? 0.0;
  }

  static String _resolveSymbol({String? countryCode, String? currencySymbol}) {
    if (currencySymbol != null && currencySymbol.isNotEmpty) {
      return currencySymbol;
    }
    return CountryRegistry.getConfig(countryCode).currencySymbol;
  }
}
