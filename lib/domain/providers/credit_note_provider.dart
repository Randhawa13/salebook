import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/utils/tax_calculator.dart';
import '../../data/enums/gst_type.dart';
import '../../data/enums/vat_type.dart';
import '../../data/local/database_service.dart';
import '../../data/models/credit_note_model.dart';
import '../../data/models/invoice_model.dart';
import '../../data/models/product_model.dart';

final creditNoteProvider = StateNotifierProvider<CreditNoteNotifier, List<CreditNoteModel>>((ref) {
  return CreditNoteNotifier();
});

class CreditNoteNotifier extends StateNotifier<List<CreditNoteModel>> {
  final _db = DatabaseService();

  CreditNoteNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadCreditNotes();
  }

  void loadCreditNotes() {
    if (!mounted) return;
    state = _db.creditNoteBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> createCreditNote({
    required InvoiceModel invoice,
    required List<Map<String, dynamic>> items,
    String? reason,
  }) async {
    final gstType = GstType.values.byName(invoice.gstType ?? 'cgstSgst');
    final regime = invoice.taxRegime;

    final noteItems = items.map((item) {
      final product = item['product'] as ProductModel?;
      if (product == null) throw ArgumentError('Credit note item is missing a product');
      final qty = (item['quantity'] as num).toDouble();
      final rate = (item['rate'] as num).toDouble();

      return TaxCalculator.calculateLine(
        product: product,
        quantity: qty,
        rate: rate,
        itemDiscount: 0,
        params: TaxParams(
          regime: regime,
          gstType: gstType,
          vatType: VatType.exclusive,
        ),
      ).toInvoiceItemModel();
    }).toList();

    final subTotal = noteItems.fold(0.0, (sum, i) => sum + i.amount);
    final totalCgst = noteItems.fold(0.0, (sum, i) => sum + i.cgst);
    final totalSgst = noteItems.fold(0.0, (sum, i) => sum + i.sgst);
    final totalIgst = noteItems.fold(0.0, (sum, i) => sum + i.igst);
    final total = subTotal + totalCgst + totalSgst + totalIgst;

    final totalVat = noteItems.fold<double>(0, (sum, i) => sum + i.vatAmount);

    final creditNote = CreditNoteModel(
      id: const Uuid().v4(),
      creditNoteNumber: 'CN-${const Uuid().v4().split('-').first}',
      originalInvoiceId: invoice.id,
      originalInvoiceNumber: invoice.invoiceNumber,
      customerId: invoice.customerId,
      customerName: invoice.customerName,
      date: DateTime.now(),
      items: noteItems,
      subTotal: subTotal,
      totalCgst: totalCgst,
      totalSgst: totalSgst,
      totalIgst: totalIgst,
      totalAmount: total,
      reason: reason,
      createdAt: DateTime.now(),
      gstType: invoice.gstType,
      totalVat: totalVat,
      countryCode: invoice.countryCode,
      currencyCode: invoice.currencyCode,
      taxRegimeCode: invoice.taxRegimeCode,
    );

    await _db.creditNoteBox.put(creditNote.id, creditNote);

    // Increase stock for returned items
    for (final item in items) {
      final product = item['product'] as ProductModel?;
      if (product == null) continue;
      final persisted = _db.productBox.get(product.id);
      if (persisted != null) {
        persisted.stockQuantity += (item['quantity'] as num).toDouble();
        await persisted.save();
      }
    }

    // Reduce customer balance
    final customer = _db.customerBox.get(invoice.customerId);
    if (customer != null) {
      customer.balance -= total;
      await customer.save();
    }

    loadCreditNotes();
  }

  Future<void> deleteCreditNote(String id) async {
    final note = _db.creditNoteBox.get(id);
    if (note == null) {
      await _db.creditNoteBox.delete(id);
      loadCreditNotes();
      return;
    }

    // Reverse stock increase
    for (final item in note.items) {
      final product = _db.productBox.get(item.productId);
      if (product != null) {
        product.stockQuantity -= item.quantity;
        if (product.stockQuantity < 0) product.stockQuantity = 0;
        await product.save();
      }
    }

    // Reverse customer balance reduction
    final customer = _db.customerBox.get(note.customerId);
    if (customer != null) {
      customer.balance += note.totalAmount;
      await customer.save();
    }

    await _db.creditNoteBox.delete(id);
    loadCreditNotes();
  }
}
