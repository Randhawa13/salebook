import 'country_config.dart';
import 'canada_config.dart';
import 'europe_config.dart';
import 'hong_kong_config.dart';
import 'india_config.dart';
import 'japan_config.dart';
import 'malaysia_config.dart';
import 'russia_config.dart';
import 'uae_config.dart';
import 'uk_config.dart';
import 'usa_config.dart';

/// Registry of all supported countries / business regions.
class CountryRegistry {
  CountryRegistry._();

  static final Map<String, CountryConfig> _configs = {
    indiaConfig.countryCode: indiaConfig,
    uaeConfig.countryCode: uaeConfig,
    canadaConfig.countryCode: canadaConfig,
    usaConfig.countryCode: usaConfig,
    japanConfig.countryCode: japanConfig,
    hongKongConfig.countryCode: hongKongConfig,
    europeConfig.countryCode: europeConfig,
    ukConfig.countryCode: ukConfig,
    russiaConfig.countryCode: russiaConfig,
    malaysiaConfig.countryCode: malaysiaConfig,
  };

  /// List of supported country configs.
  static List<CountryConfig> get configs => _configs.values.toList();

  /// Get config by ISO country code. Falls back to India if unknown.
  static CountryConfig getConfig(String? countryCode) {
    return _configs[countryCode] ?? indiaConfig;
  }

  /// Register a new country config (useful for future extensions).
  static void register(CountryConfig config) {
    _configs[config.countryCode] = config;
  }
}
