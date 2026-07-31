import 'dart:convert';
import 'dart:developer';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/utils/currency_converter.dart';

/// Fetches exchange rates from a free (no API key) endpoint and caches them
/// locally so conversions keep working offline.
///
/// Rates are stored as "units of <currency> per 1 INR" which is exactly the
/// format returned by the chosen API (base = INR).
class ExchangeRateService {
  ExchangeRateService._();
  static final ExchangeRateService instance = ExchangeRateService._();

  static const String _baseCurrency = 'INR';
  static const String _cacheKey = 'fx_rates_cache';
  static const String _cacheTimestampKey = 'fx_rates_cached_at';

  /// How long a cached rate table is considered fresh before we try to
  /// re-fetch. Offline users keep using the stale cache beyond this.
  static const Duration _freshFor = Duration(hours: 24);

  final http.Client _client = http.Client();

  /// Ensures [CurrencyConverter] holds the best available rates:
  /// live (if online and cache is stale), fresh cache, stale cache, or the
  /// built-in defaults as a last resort. Safe to call on every country switch.
  Future<void> ensureRatesLoaded({bool forceRefresh = false}) async {
    final cached = await _loadCache();
    final fresh = cached != null && _isFresh(cached.timestamp);

    if (!forceRefresh && fresh) {
      CurrencyConverter.applyRates(cached!.rates, source: RateSource.cached);
      return;
    }

    // Try to refresh from the network.
    if (await _isOnline()) {
      final live = await _fetchLive();
      if (live != null) {
        await _saveCache(live, DateTime.now());
        CurrencyConverter.applyRates(live, source: RateSource.live);
        return;
      }
    }

    // Offline or fetch failed -> fall back to (stale) cache or defaults.
    if (cached != null) {
      CurrencyConverter.applyRates(cached.rates, source: RateSource.cached);
    } else {
      CurrencyConverter.applyRates(null, source: RateSource.defaultRates);
    }
  }

  /// Returns true if the device currently has a network connection.
  Future<bool> _isOnline() async {
    try {
      final results = await Connectivity().checkConnectivity();
      return results.any((r) => r != ConnectivityResult.none);
    } catch (_) {
      return false;
    }
  }

  /// When the cached rate table was last refreshed, or null if never cached.
  Future<DateTime?> lastUpdated() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final ts = prefs.getInt(_cacheTimestampKey);
      if (ts == null) return null;
      return DateTime.fromMillisecondsSinceEpoch(ts);
    } catch (_) {
      return null;
    }
  }

  /// Fetches live "units per INR" rates from the free open.er-api.com
  /// endpoint (no API key required). Returns null on any failure.
  Future<Map<String, double>?> _fetchLive() async {
    try {
      final response = await _client
          .get(
            Uri.parse('https://open.er-api.com/v6/latest/$_baseCurrency'),
            headers: {'Accept': 'application/json'},
          )
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) return null;

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      if (body['result'] != 'success') return null;

      final raw = body['rates'];
      if (raw is! Map) return null;

      final rates = <String, double>{};
      raw.forEach((key, value) {
        final parsed = (value as num?)?.toDouble();
        if (parsed != null && parsed > 0) {
          rates[key.toString().toUpperCase()] = parsed;
        }
      });

      // Make sure the base currency is always present.
      rates[_baseCurrency] = 1.0;
      return rates;
    } catch (e, s) {
      log('ExchangeRateService fetch failed: $e', stackTrace: s);
      return null;
    }
  }

  bool _isFresh(DateTime timestamp) {
    return DateTime.now().difference(timestamp) < _freshFor;
  }

  Future<({Map<String, double> rates, DateTime timestamp})?> _loadCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      final ts = prefs.getInt(_cacheTimestampKey);
      if (raw == null || ts == null) return null;

      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final rates = <String, double>{};
      decoded.forEach((key, value) {
        final parsed = (value as num?)?.toDouble();
        if (parsed != null && parsed > 0) {
          rates[key.toString().toUpperCase()] = parsed;
        }
      });
      if (rates.isEmpty) return null;

      return (
        rates: rates,
        timestamp: DateTime.fromMillisecondsSinceEpoch(ts),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _saveCache(Map<String, double> rates, DateTime timestamp) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_cacheKey, jsonEncode(rates));
      await prefs.setInt(
        _cacheTimestampKey,
        timestamp.millisecondsSinceEpoch,
      );
    } catch (_) {
      // Caching is best-effort; ignore storage failures.
    }
  }
}
