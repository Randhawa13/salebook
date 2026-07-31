import '../../generated/app_localizations.dart';

/// Helpers for displaying tax-related labels that vary by country/tax regime.
///
/// The active company's country tax name is published to [activeTaxName] by
/// [CompanyNotifier]; when set, the generic regime/VAT labels prefer it so a
/// Canadian invoice shows "GST/HST", a US invoice shows "Sales Tax", etc.,
/// instead of a hard-coded "VAT".
class TaxLabels {
  TaxLabels._();

  /// Tax name for the currently active company's country (e.g. 'GST', 'VAT',
  /// 'Sales Tax'). `null` until the company is loaded.
  static String? activeTaxName;

  /// Sets the active tax name from a country config tax name.
  static void setActiveTaxName(String? name) {
    activeTaxName = (name == null || name.isEmpty) ? null : name;
  }

  /// Localizes a tax component label produced by [TaxCalculator].
  ///
  /// Input labels are stable English identifiers (`CGST`, `SGST`, `IGST`, `VAT`)
  /// so totals can be aggregated correctly regardless of the current locale.
  static String component(AppLocalizations l, String label) {
    switch (label) {
      case 'CGST':
        return l.cgst;
      case 'SGST':
        return l.sgst;
      case 'IGST':
        return l.igst;
      case 'VAT':
        return activeTaxName ?? l.vat;
      case 'Tax':
      case 'TAX':
        return activeTaxName ?? l.tax;
      default:
        return label;
    }
  }

  /// Returns the generic tax name for the current regime.
  static String regimeTax(AppLocalizations l, {required bool isVat}) {
    return activeTaxName ?? (isVat ? l.vat : l.gst);
  }

  /// Returns the tax rate label for the current regime, country-aware.
  static String rateLabel(AppLocalizations l, {required bool isVat}) {
    if (activeTaxName != null) {
      return '$activeTaxName %';
    }
    return isVat ? l.vatRate : l.gstRate;
  }
}
