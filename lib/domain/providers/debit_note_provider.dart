import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/country/country_registry.dart';
import '../../core/country/tax_regime.dart';
import '../../core/utils/tax_calculator.dart';
import '../../data/models/company_model.dart';
import '../../data/enums/gst_type.dart';
import '../../data/enums/vat_type.dart';
import '../../data/local/database_service.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/debit_note_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/purchase_invoice_model.dart';

final debitNoteProvider = StateNotifierProvider<DebitNoteNotifier, List<DebitNoteModel>>((ref) {
  return DebitNoteNotifier();
});

class DebitNoteNotifier extends StateNotifier<List<DebitNoteModel>> {
  final _db = DatabaseService();

  DebitNoteNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadDebitNotes();
  }

  void loadDebitNotes() {
    if (!mounted) return;
    state = _db.debitNoteBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> createDebitNote({
    required PurchaseInvoiceModel purchase,
    required List<Map<String, dynamic>> items,
    String? reason,
  }) async {
    final gstType = GstType.values.byName(purchase.gstType ?? 'cgstSgst');
    final company = _db.companyBox.isNotEmpty
        ? _db.companyBox.values.first as CompanyModel?
        : null;
    final regime = company?.taxRegime ??
        CountryRegistry.getConfig(company?.countryCode).defaultTaxRegime;

    final noteItems = items.map((item) {
      final product = item['product'] as ProductModel?;
      if (product == null) throw ArgumentError('Debit note item is missing a product');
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

    final debitNote = DebitNoteModel(
      id: const Uuid().v4(),
      debitNoteNumber: 'DN-${const Uuid().v4().split('-').first}',
      originalPurchaseId: purchase.id,
      originalPurchaseNumber: purchase.invoiceNumber,
      supplierName: purchase.supplierName,
      date: DateTime.now(),
      items: noteItems,
      subTotal: subTotal,
      totalCgst: totalCgst,
      totalSgst: totalSgst,
      totalIgst: totalIgst,
      totalAmount: total,
      reason: reason,
      createdAt: DateTime.now(),
      gstType: purchase.gstType,
      totalVat: totalVat,
      countryCode: company?.countryCode ??
          CountryRegistry.getConfig(company?.countryCode).countryCode,
      currencyCode: company?.currencyCode ??
          CountryRegistry.getConfig(company?.countryCode).currencyCode,
      taxRegimeCode: company?.taxRegimeCode ??
          CountryRegistry.getConfig(company?.countryCode)
              .defaultTaxRegime
              .code,
    );

    await _db.debitNoteBox.put(debitNote.id, debitNote);

    // Decrease stock for returned items
    for (final item in items) {
      final product = item['product'] as ProductModel?;
      if (product == null) continue;
      final persisted = _db.productBox.get(product.id);
      if (persisted != null) {
        persisted.stockQuantity -= (item['quantity'] as num).toDouble();
        if (persisted.stockQuantity < 0) persisted.stockQuantity = 0;
        await persisted.save();
      }
    }

    // Reduce supplier payable (increase balance).
    final supplier = _findSupplier(purchase.supplierName, purchase.supplierGstin);
    if (supplier != null) {
      supplier.balance += total;
      await supplier.save();
    }

    loadDebitNotes();
  }

  Future<void> deleteDebitNote(String id) async {
    final note = _db.debitNoteBox.get(id);
    if (note == null) {
      await _db.debitNoteBox.delete(id);
      loadDebitNotes();
      return;
    }

    // Reverse stock decrease
    for (final item in note.items) {
      final product = _db.productBox.get(item.productId);
      if (product != null) {
        product.stockQuantity += item.quantity;
        await product.save();
      }
    }

    // Reverse supplier balance change
    final supplier = _findSupplier(note.supplierName, null);
    if (supplier != null) {
      supplier.balance -= note.totalAmount;
      await supplier.save();
    }

    await _db.debitNoteBox.delete(id);
    loadDebitNotes();
  }

  CustomerModel? _findSupplier(String name, String? gstin) {
    for (final c in _db.customerBox.values) {
      if (!c.isSupplier) continue;
      if (c.name == name && (gstin == null || c.gstin == gstin)) return c;
    }
    for (final c in _db.customerBox.values) {
      if (c.isSupplier && c.name == name) return c;
    }
    return null;
  }
}
