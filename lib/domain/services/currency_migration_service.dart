import '../../core/utils/currency_converter.dart';
import '../../data/local/database_service.dart';
import '../../data/models/invoice_item_model.dart';

/// Result of a currency migration.
class CurrencyMigrationResult {
  final String fromCurrency;
  final String toCurrency;
  final double rate;
  final int recordsConverted;

  const CurrencyMigrationResult({
    required this.fromCurrency,
    required this.toCurrency,
    required this.rate,
    required this.recordsConverted,
  });
}

/// Re-prices every monetary field across the local database when the active
/// currency changes (e.g. switching the company from India/INR to UAE/AED).
///
/// Only money fields are converted; quantities (stock, item qty) and
/// percentage rates (GST/VAT %) are left untouched.
class CurrencyMigrationService {
  CurrencyMigrationService._();
  static final CurrencyMigrationService instance = CurrencyMigrationService._();

  final _db = DatabaseService();

  /// Converts all stored monetary amounts from [fromCurrency] to [toCurrency].
  /// Returns a no-op result when both currencies are identical.
  Future<CurrencyMigrationResult> migrate(
    String fromCurrency,
    String toCurrency,
  ) async {
    final rate = CurrencyConverter.rate(fromCurrency, toCurrency);
    if (fromCurrency == toCurrency) {
      return CurrencyMigrationResult(
        fromCurrency: fromCurrency,
        toCurrency: toCurrency,
        rate: 1.0,
        recordsConverted: 0,
      );
    }

    double c(double v) => CurrencyConverter.convert(v, fromCurrency, toCurrency);

    var count = 0;

    // Products: purchase + sale price.
    for (final p in _db.productBox.values) {
      p.purchasePrice = c(p.purchasePrice);
      p.salePrice = c(p.salePrice);
      await p.save();
      count++;
    }

    // Customers: running balance.
    for (final cust in _db.customerBox.values) {
      cust.balance = c(cust.balance);
      await cust.save();
      count++;
    }

    // Sales invoices + their line items.
    for (final inv in _db.invoiceBox.values) {
      inv.subTotal = c(inv.subTotal);
      inv.totalCgst = c(inv.totalCgst);
      inv.totalSgst = c(inv.totalSgst);
      inv.totalIgst = c(inv.totalIgst);
      inv.totalVat = c(inv.totalVat);
      inv.discount = c(inv.discount);
      inv.roundOff = c(inv.roundOff);
      inv.totalAmount = c(inv.totalAmount);
      inv.amountPaid = c(inv.amountPaid);
      for (final item in inv.items) {
        _convertItem(item, c);
      }
      await inv.save();
      count++;
    }

    // Purchase invoices + line items.
    for (final pur in _db.purchaseInvoiceBox.values) {
      pur.subTotal = c(pur.subTotal);
      pur.totalCgst = c(pur.totalCgst);
      pur.totalSgst = c(pur.totalSgst);
      pur.totalIgst = c(pur.totalIgst);
      pur.totalVat = c(pur.totalVat);
      pur.discount = c(pur.discount);
      pur.roundOff = c(pur.roundOff);
      pur.totalAmount = c(pur.totalAmount);
      pur.amountPaid = c(pur.amountPaid);
      for (final item in pur.items) {
        _convertItem(item, c);
      }
      await pur.save();
      count++;
    }

    // Credit notes.
    for (final note in _db.creditNoteBox.values) {
      note.subTotal = c(note.subTotal);
      note.totalCgst = c(note.totalCgst);
      note.totalSgst = c(note.totalSgst);
      note.totalIgst = c(note.totalIgst ?? 0);
      note.totalVat = c(note.totalVat);
      note.totalAmount = c(note.totalAmount);
      for (final item in note.items) {
        _convertItem(item, c);
      }
      await note.save();
      count++;
    }

    // Debit notes.
    for (final note in _db.debitNoteBox.values) {
      note.subTotal = c(note.subTotal);
      note.totalCgst = c(note.totalCgst);
      note.totalSgst = c(note.totalSgst);
      note.totalIgst = c(note.totalIgst ?? 0);
      note.totalVat = c(note.totalVat);
      note.totalAmount = c(note.totalAmount);
      for (final item in note.items) {
        _convertItem(item, c);
      }
      await note.save();
      count++;
    }

    // Expenses.
    for (final e in _db.expenseBox.values) {
      e.amount = c(e.amount);
      if (e.gstAmount != null) {
        e.gstAmount = c(e.gstAmount!);
      }
      await e.save();
      count++;
    }

    // Delivery challans carry no monetary value (rate = 0) and stock
    // adjustments are quantity-only, so they are intentionally skipped.

    return CurrencyMigrationResult(
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      rate: rate,
      recordsConverted: count,
    );
  }

  void _convertItem(InvoiceItemModel item, double Function(double) c) {
    item.rate = c(item.rate);
    item.amount = c(item.amount);
    item.cgst = c(item.cgst);
    item.sgst = c(item.sgst);
    item.igst = c(item.igst);
    item.totalAmount = c(item.totalAmount);
    item.discount = c(item.discount);
    item.vatAmount = c(item.vatAmount);
    item.taxAmount = c(item.taxAmount);
  }
}
