import 'dart:math';

import '../../data/enums/gst_type.dart';
import '../../data/enums/vat_type.dart';
import '../../data/models/invoice_item_model.dart';
import '../../data/models/product_model.dart';
import '../country/tax_regime.dart';

/// A single tax component (label + amount) for regime-agnostic display.
class TaxComponent {
  final String label;
  final double amount;
  final double rate;

  const TaxComponent({
    required this.label,
    required this.amount,
    required this.rate,
  });

  Map<String, dynamic> toJson() => {
        'label': label,
        'amount': amount,
        'rate': rate,
      };

  factory TaxComponent.fromJson(Map<String, dynamic> json) => TaxComponent(
        label: json['label'] as String? ?? '',
        amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
        rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      );
}

/// Result of tax calculation for a single invoice/purchase/credit-note line.
class CalculatedLine {
  final ProductModel product;
  final double quantity;
  final double rate;
  final double grossAmount;
  final double itemDiscount;
  final double taxableAmount;
  final double taxAmount;
  final double totalAmount;

  // Indian GST-specific (kept for backward compatibility).
  final double cgst;
  final double sgst;
  final double igst;

  // Regime-agnostic tax breakdown.
  final List<TaxComponent> taxBreakdown;

  const CalculatedLine({
    required this.product,
    required this.quantity,
    required this.rate,
    required this.grossAmount,
    required this.itemDiscount,
    required this.taxableAmount,
    required this.taxAmount,
    required this.totalAmount,
    this.cgst = 0.0,
    this.sgst = 0.0,
    this.igst = 0.0,
    this.taxBreakdown = const [],
  });

  InvoiceItemModel toInvoiceItemModel() => InvoiceItemModel(
        productId: product.id,
        productName: product.name,
        quantity: quantity,
        rate: rate,
        gstRate: product.gstRate,
        vatRate: product.vatRate,
        amount: taxableAmount,
        cgst: cgst,
        sgst: sgst,
        igst: igst,
        taxAmount: taxAmount,
        taxRate: _effectiveTaxRate,
        totalAmount: totalAmount,
        hsnCode: product.hsnCode,
        discount: itemDiscount,
      );

  double get _effectiveTaxRate {
    if (taxableAmount <= 0) return 0.0;
    return (taxAmount / taxableAmount) * 100;
  }
}

/// Result of tax calculation for an entire invoice/purchase/credit-note.
class CalculatedInvoice {
  final List<CalculatedLine> lines;
  final double subTotal;
  final double totalTax;
  final double totalAmount;
  final double roundOff;

  // Indian GST-specific totals (kept for backward compatibility).
  final double totalCgst;
  final double totalSgst;
  final double totalIgst;

  // Regime-agnostic tax summary.
  final List<TaxComponent> taxSummary;

  const CalculatedInvoice({
    required this.lines,
    required this.subTotal,
    required this.totalTax,
    required this.totalAmount,
    required this.roundOff,
    this.totalCgst = 0.0,
    this.totalSgst = 0.0,
    this.totalIgst = 0.0,
    this.taxSummary = const [],
  });
}

/// Tax parameters used to drive the calculation.
class TaxParams {
  final TaxRegime regime;
  final GstType gstType;
  final VatType vatType;

  const TaxParams({
    required this.regime,
    this.gstType = GstType.cgstSgst,
    this.vatType = VatType.exclusive,
  });
}

/// Centralized tax calculator supporting Indian GST and UAE VAT.
///
/// Internal tax component labels (`CGST`, `SGST`, `IGST`, `VAT`) are stable
/// English identifiers so totals can be aggregated by label. UI code should
/// localize these identifiers via [TaxLabels.component].
class TaxCalculator {
  TaxCalculator._();

  /// Calculates a single line given the pre-discount gross and tax params.
  static CalculatedLine calculateLine({
    required ProductModel product,
    required double quantity,
    required double rate,
    required double itemDiscount,
    required TaxParams params,
  }) {
    final grossAmount = quantity * rate;
    var taxableAmount = grossAmount - itemDiscount;
    if (taxableAmount < 0) taxableAmount = 0;

    switch (params.regime) {
      case TaxRegime.gst:
        return _calculateGstLine(
          product: product,
          quantity: quantity,
          rate: rate,
          grossAmount: grossAmount,
          itemDiscount: itemDiscount,
          taxableAmount: taxableAmount,
          gstType: params.gstType,
        );
      case TaxRegime.vat:
        return _calculateVatLine(
          product: product,
          quantity: quantity,
          rate: rate,
          grossAmount: grossAmount,
          itemDiscount: itemDiscount,
          taxableAmount: taxableAmount,
          vatType: params.vatType,
        );
      case TaxRegime.none:
        return CalculatedLine(
          product: product,
          quantity: quantity,
          rate: rate,
          grossAmount: grossAmount,
          itemDiscount: itemDiscount,
          taxableAmount: taxableAmount,
          taxAmount: 0.0,
          totalAmount: taxableAmount,
          taxBreakdown: const [],
        );
    }
  }

  static CalculatedLine _calculateGstLine({
    required ProductModel product,
    required double quantity,
    required double rate,
    required double grossAmount,
    required double itemDiscount,
    required double taxableAmount,
    required GstType gstType,
  }) {
    final gstRate = gstType == GstType.none ? 0.0 : product.gstRate;
    final gstAmount = taxableAmount * (gstRate / 100);

    final cgst = gstType == GstType.cgstSgst ? gstAmount / 2 : 0.0;
    final sgst = gstType == GstType.cgstSgst ? gstAmount / 2 : 0.0;
    final igst = gstType == GstType.igst ? gstAmount : 0.0;

    final breakdown = <TaxComponent>[];
    if (cgst > 0) {
      breakdown.add(TaxComponent(label: 'CGST', amount: cgst, rate: gstRate / 2));
    }
    if (sgst > 0) {
      breakdown.add(TaxComponent(label: 'SGST', amount: sgst, rate: gstRate / 2));
    }
    if (igst > 0) {
      breakdown.add(TaxComponent(label: 'IGST', amount: igst, rate: gstRate));
    }

    return CalculatedLine(
      product: product,
      quantity: quantity,
      rate: rate,
      grossAmount: grossAmount,
      itemDiscount: itemDiscount,
      taxableAmount: taxableAmount,
      taxAmount: gstAmount,
      totalAmount: taxableAmount + gstAmount,
      cgst: cgst,
      sgst: sgst,
      igst: igst,
      taxBreakdown: breakdown,
    );
  }

  static CalculatedLine _calculateVatLine({
    required ProductModel product,
    required double quantity,
    required double rate,
    required double grossAmount,
    required double itemDiscount,
    required double taxableAmount,
    required VatType vatType,
  }) {
    final vatRate = vatType == VatType.zeroRated || vatType == VatType.exempt
        ? 0.0
        : product.vatRate;

    double taxAmount;
    double lineTotal;

    switch (vatType) {
      case VatType.inclusive:
        // VAT is included in the unit price.
        taxAmount = taxableAmount - (taxableAmount / (1 + vatRate / 100));
        lineTotal = taxableAmount;
        break;
      case VatType.exclusive:
      case VatType.zeroRated:
      case VatType.exempt:
        taxAmount = taxableAmount * (vatRate / 100);
        lineTotal = taxableAmount + taxAmount;
        break;
    }

    final breakdown = <TaxComponent>[];
    if (taxAmount > 0 || vatType == VatType.zeroRated || vatType == VatType.exempt) {
      breakdown.add(
        TaxComponent(
          label: 'VAT',
          amount: taxAmount,
          rate: vatRate,
        ),
      );
    }

    return CalculatedLine(
      product: product,
      quantity: quantity,
      rate: rate,
      grossAmount: grossAmount,
      itemDiscount: itemDiscount,
      taxableAmount: vatType == VatType.inclusive
          ? taxableAmount - taxAmount
          : taxableAmount,
      taxAmount: taxAmount,
      totalAmount: lineTotal,
      taxBreakdown: breakdown,
    );
  }

  /// Calculates an entire invoice from raw item inputs.
  ///
  /// [items] must be maps containing `product` (ProductModel), `quantity` (num),
  /// and `rate` (num). [invoiceDiscount] is an optional invoice-level discount
  /// that is distributed proportionally across items before tax.
  static CalculatedInvoice calculateInvoice({
    required List<Map<String, dynamic>> items,
    double invoiceDiscount = 0,
    required TaxParams params,
  }) {
    final rawLines = items.map((item) {
      final product = item['product'] as ProductModel;
      final qty = (item['quantity'] as num).toDouble();
      final rate = (item['rate'] as num).toDouble();
      return _RawLine(product: product, quantity: qty, rate: rate);
    }).toList();

    final grossTotal = rawLines.fold<double>(
      0,
      (sum, line) => sum + (line.quantity * line.rate),
    );

    var remainingDiscount = min(invoiceDiscount, grossTotal);
    final discountRatio = grossTotal > 0 ? remainingDiscount / grossTotal : 0.0;

    final lines = rawLines.map((raw) {
      final lineDiscount = (raw.quantity * raw.rate) * discountRatio;
      return calculateLine(
        product: raw.product,
        quantity: raw.quantity,
        rate: raw.rate,
        itemDiscount: lineDiscount,
        params: params,
      );
    }).toList();

    final subTotal = lines.fold<double>(0, (sum, l) => sum + l.taxableAmount);
    final totalTax = lines.fold<double>(0, (sum, l) => sum + l.taxAmount);
    final totalCgst = lines.fold<double>(0, (sum, l) => sum + l.cgst);
    final totalSgst = lines.fold<double>(0, (sum, l) => sum + l.sgst);
    final totalIgst = lines.fold<double>(0, (sum, l) => sum + l.igst);

    // Build regime-agnostic tax summary.
    final taxSummaryMap = <String, TaxComponent>{};
    for (final line in lines) {
      for (final component in line.taxBreakdown) {
        final existing = taxSummaryMap[component.label];
        if (existing == null) {
          taxSummaryMap[component.label] = component;
        } else {
          taxSummaryMap[component.label] = TaxComponent(
            label: component.label,
            amount: existing.amount + component.amount,
            rate: component.rate,
          );
        }
      }
    }

    final rawTotal = subTotal + totalTax;
    final totalAmount = rawTotal.roundToDouble();
    final roundOff = totalAmount - rawTotal;

    return CalculatedInvoice(
      lines: lines,
      subTotal: subTotal,
      totalTax: totalTax,
      totalAmount: totalAmount,
      roundOff: roundOff,
      totalCgst: totalCgst,
      totalSgst: totalSgst,
      totalIgst: totalIgst,
      taxSummary: taxSummaryMap.values.toList(),
    );
  }
}

class _RawLine {
  final ProductModel product;
  final double quantity;
  final double rate;

  const _RawLine({
    required this.product,
    required this.quantity,
    required this.rate,
  });
}
