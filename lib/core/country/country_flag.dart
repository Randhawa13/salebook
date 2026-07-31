/// Returns the flag emoji for an ISO 3166-1 alpha-2 country code.
///
/// Falls back to a generic globe emoji when the country is unknown so the UI
/// never renders a blank flag.
String countryFlag(String? countryCode) {
  const flags = <String, String>{
    'IN': '🇮🇳',
    'AE': '🇦🇪',
    'CA': '🇨🇦',
    'US': '🇺🇸',
    'JP': '🇯🇵',
    'HK': '🇭🇰',
    'EU': '🇪🇺',
    'GB': '🇬🇧',
    'RU': '🇷🇺',
    'MY': '🇲🇾',
  };
  return flags[countryCode?.toUpperCase()] ?? '🌍';
}
