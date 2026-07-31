/// Supported tax regimes.
///
/// [gst] - Indian Goods & Services Tax (CGST/SGST/IGST).
/// [vat] - Value Added Tax, used by UAE and many other countries.
/// [none] - No tax applied.
enum TaxRegime {
  gst,
  vat,
  none,
}

extension TaxRegimeExtension on TaxRegime {
  String get code {
    switch (this) {
      case TaxRegime.gst:
        return 'gst';
      case TaxRegime.vat:
        return 'vat';
      case TaxRegime.none:
        return 'none';
    }
  }

  String get label {
    switch (this) {
      case TaxRegime.gst:
        return 'GST';
      case TaxRegime.vat:
        return 'VAT';
      case TaxRegime.none:
        return 'No Tax';
    }
  }

  static TaxRegime fromCode(String? code) {
    switch (code) {
      case 'vat':
        return TaxRegime.vat;
      case 'none':
        return TaxRegime.none;
      case 'gst':
      default:
        return TaxRegime.gst;
    }
  }
}
