/// Currency conversion helper used when a user switches country/currency.
///
/// Rates are expressed as "units of <currency> per 1 INR" (an INR -> X rate).
/// The active rate table starts from sensible offline defaults and can be
/// replaced at runtime with live/cached rates from [ExchangeRateService]
/// via [applyRates].
class CurrencyConverter {
  CurrencyConverter._();

  /// Offline fallback: units of each currency per 1 INR.
  /// Approximate values; replaced by live/cached rates when available.
  static const Map<String, double> _defaultRateFromInr = {
    'INR': 1.0,
    'AED': 0.04405, // 1 AED ~= 22.7 INR
    'USD': 0.01200, // 1 USD ~= 83 INR
    'EUR': 0.01110, // 1 EUR ~= 90 INR
    'GBP': 0.00950, // 1 GBP ~= 105 INR
    'JPY': 1.87000, // 1 JPY ~= 0.53 INR
    'CAD': 0.01640, // 1 CAD ~= 61 INR
    'HKD': 0.09400, // 1 HKD ~= 10.6 INR
    'RUB': 1.05000, // 1 RUB ~= 0.95 INR
    'MYR': 0.05100, // 1 MYR ~= 19.6 INR
  };

  /// The currently active rate table. Starts as a copy of the defaults and is
  /// updated by [applyRates] when fresh data is available.
  static Map<String, double> _rateFromInr = Map.of(_defaultRateFromInr);

  /// Where the active rates came from (for display/debug).
  static RateSource rateSource = RateSource.defaultRates;

  /// Replaces the active rate table. Pass `null` to reset to defaults.
  /// Currencies missing from [rates] keep their default fallback value.
  static void applyRates(
    Map<String, double>? rates, {
    RateSource source = RateSource.defaultRates,
  }) {
    final merged = Map<String, double>.of(_defaultRateFromInr);
    if (rates != null) {
      rates.forEach((key, value) {
        if (value > 0) merged[key] = value;
      });
    }
    _rateFromInr = merged;
    rateSource = source;
  }

  /// Exchange rate to multiply an amount by when going from [from] to [to].
  static double rate(String from, String to) {
    final f = _rateFromInr[from] ?? 1.0;
    final t = _rateFromInr[to] ?? 1.0;
    if (f == 0) return 1.0;
    return t / f;
  }

  /// Converts [amount] from currency [from] to [to].
  static double convert(double amount, String from, String to) {
    if (from == to) return amount;
    return amount * rate(from, to);
  }

  /// Whether conversion is supported between the two currencies.
  static bool isSupported(String from, String to) {
    return from != to &&
        _rateFromInr.containsKey(from) &&
        _rateFromInr.containsKey(to);
  }
}

/// Origin of the currently active exchange rates.
enum RateSource { live, cached, defaultRates }
