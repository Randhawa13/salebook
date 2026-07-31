/// Indian GST supply types.
///
/// Enum values and [label] are stable English identifiers used for storage and
/// aggregation. UI code should map these to localized strings via l10n keys
/// (`cgstSgst`, `igst`, `noGst`) or [TaxLabels.component] where appropriate.
enum GstType {
  cgstSgst, // Intra-state (CGST + SGST)
  igst,     // Inter-state (IGST)
  none,     // No GST (unregistered)
}

extension GstTypeExtension on GstType {
  /// Stable English label used for persistence and matching. Do not use this
  /// directly for user-facing display; localize at the call site.
  String get label {
    switch (this) {
      case GstType.cgstSgst:
        return 'CGST + SGST';
      case GstType.igst:
        return 'IGST';
      case GstType.none:
        return 'No GST';
    }
  }

  static GstType fromString(String type) {
    switch (type) {
      case 'IGST':
        return GstType.igst;
      case 'No GST':
        return GstType.none;
      default:
        return GstType.cgstSgst;
    }
  }
}
