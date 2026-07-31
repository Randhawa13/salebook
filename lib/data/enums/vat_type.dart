/// VAT treatment types for UAE and other VAT-based regimes.
///
/// Enum values and [label] are stable English identifiers used for storage and
/// aggregation. UI code should map these to localized strings via l10n keys
/// (`inclusive`, `exclusive`) where available.
enum VatType {
  inclusive,
  exclusive,
  zeroRated,
  exempt,
}

extension VatTypeExtension on VatType {
  /// Stable English label used for persistence and matching. Do not use this
  /// directly for user-facing display; localize at the call site.
  String get label {
    switch (this) {
      case VatType.inclusive:
        return 'VAT Inclusive';
      case VatType.exclusive:
        return 'VAT Exclusive';
      case VatType.zeroRated:
        return 'Zero Rated';
      case VatType.exempt:
        return 'Exempt';
    }
  }

  String get code {
    switch (this) {
      case VatType.inclusive:
        return 'inclusive';
      case VatType.exclusive:
        return 'exclusive';
      case VatType.zeroRated:
        return 'zero_rated';
      case VatType.exempt:
        return 'exempt';
    }
  }

  static VatType fromCode(String? code) {
    switch (code) {
      case 'exclusive':
        return VatType.exclusive;
      case 'zero_rated':
        return VatType.zeroRated;
      case 'exempt':
        return VatType.exempt;
      case 'inclusive':
      default:
        return VatType.inclusive;
    }
  }
}
