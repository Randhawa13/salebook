import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/country/country_registry.dart';
import '../../core/country/tax_regime.dart';
import '../../core/utils/tax_calculator.dart';
import '../../data/enums/gst_type.dart';
import '../../data/enums/vat_type.dart';
import '../../data/local/database_service.dart';
import '../../data/models/company_model.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/purchase_invoice_model.dart';
import '../services/audit_log_service.dart';

final purchaseProvider = StateNotifierProvider<PurchaseNotifier, List<PurchaseInvoiceModel>>((ref) {
  return PurchaseNotifier();
});

// New filter providers
final purchasePaymentFilterProvider = StateProvider<String>((ref) => 'All');
final purchaseDateFilterProvider = StateProvider<String>((ref) => 'All');
final purchaseSupplierSearchProvider = StateProvider<String>((ref) => '');

final filteredPurchasesProvider = Provider<List<PurchaseInvoiceModel>>((ref) {
  final purchases = ref.watch(purchaseProvider);
  final paymentFilter = ref.watch(purchasePaymentFilterProvider);
  final dateFilter = ref.watch(purchaseDateFilterProvider);
  final supplierQuery = ref.watch(purchaseSupplierSearchProvider).toLowerCase();

  var result = List<PurchaseInvoiceModel>.from(purchases);

  // Payment status filter
  switch (paymentFilter) {
    case 'Paid':
      result = result.where((i) => i.paymentStatus == 'Paid').toList();
      break;
    case 'Unpaid':
      result = result.where((i) => i.paymentStatus == 'Unpaid').toList();
      break;
    case 'Partial':
      result = result.where((i) => i.paymentStatus == 'Partial').toList();
      break;
  }

  // Date filter
  final now = DateTime.now();
  switch (dateFilter) {
    case 'Today':
      result = result.where((i) =>
        i.date.year == now.year && i.date.month == now.month && i.date.day == now.day
      ).toList();
      break;
    case 'This Week':
      final weekAgo = now.subtract(const Duration(days: 7));
      result = result.where((i) => i.date.isAfter(weekAgo)).toList();
      break;
    case 'This Month':
      result = result.where((i) =>
        i.date.year == now.year && i.date.month == now.month
      ).toList();
      break;
  }

  // Supplier search
  if (supplierQuery.isNotEmpty) {
    result = result.where((i) =>
      i.supplierName.toLowerCase().contains(supplierQuery)
    ).toList();
  }

  result.sort((a, b) => b.date.compareTo(a.date));
  return result;
});

class PurchaseNotifier extends StateNotifier<List<PurchaseInvoiceModel>> {
  final _db = DatabaseService();
  final _auditLog = AuditLogService();

  PurchaseNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadPurchases();
  }

  void loadPurchases() {
    if (!mounted) return;
    state = _db.purchaseInvoiceBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> createPurchase({
    required String supplierName,
    String? supplierGstin,
    required List<Map<String, dynamic>> items,
    double discount = 0,
    String? notes,
    bool isGstInvoice = true,
    String? placeOfSupply,
    GstType gstType = GstType.cgstSgst,
  }) async {
    final company = _db.companyBox.isNotEmpty
        ? _db.companyBox.values.first as CompanyModel?
        : null;
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final regime = company?.taxRegime ?? countryConfig.defaultTaxRegime;

    final taxResult = TaxCalculator.calculateInvoice(
      items: items,
      invoiceDiscount: discount,
      params: TaxParams(
        regime: regime,
        gstType: gstType,
        vatType: VatType.exclusive,
      ),
    );

    final purchaseItems = taxResult.lines
        .map((line) => line.toInvoiceItemModel())
        .toList();

    final purchase = PurchaseInvoiceModel(
      id: const Uuid().v4(),
      invoiceNumber: _db.generatePurchaseNumber(),
      supplierName: supplierName,
      supplierGstin: supplierGstin,
      date: DateTime.now(),
      items: purchaseItems,
      subTotal: taxResult.subTotal,
      totalCgst: taxResult.totalCgst,
      totalSgst: taxResult.totalSgst,
      totalIgst: taxResult.totalIgst,
      totalAmount: taxResult.totalAmount,
      discount: discount,
      roundOff: taxResult.roundOff,
      paymentStatus: 'Unpaid',
      amountPaid: 0,
      notes: notes,
      isGstInvoice: regime == TaxRegime.gst && gstType != GstType.none,
      createdAt: DateTime.now(),
      placeOfSupply: placeOfSupply,
      gstType: gstType.name,
      totalVat: taxResult.taxSummary
          .where((c) => c.label.toLowerCase().contains('vat'))
          .fold<double>(0, (sum, c) => sum + c.amount),
      countryCode: company?.countryCode ?? countryConfig.countryCode,
      currencyCode: company?.currencyCode ?? countryConfig.currencyCode,
      taxRegimeCode: regime.code,
    );

    await _db.purchaseInvoiceBox.put(purchase.id, purchase);

    // Increase stock using the persisted Hive object.
    for (final item in items) {
      final product = item['product'] as ProductModel;
      final qty = (item['quantity'] as num).toDouble();
      final persisted = _db.productBox.get(product.id);
      if (persisted != null) {
        persisted.stockQuantity += qty;
        await persisted.save();
      }
    }

    // Update supplier balance (best-effort lookup by name/GSTIN).
    final supplier = _findSupplier(supplierName, supplierGstin);
    if (supplier != null) {
      supplier.balance -= purchase.totalAmount;
      await supplier.save();
    }

    loadPurchases();
  }

  Future<void> markAsPaid(String purchaseId, double amount) async {
    final purchase = _db.purchaseInvoiceBox.get(purchaseId);
    if (purchase == null) return;

    purchase.amountPaid += amount;

    if (purchase.amountPaid >= purchase.totalAmount) {
      purchase.paymentStatus = 'Paid';
    } else if (purchase.amountPaid > 0) {
      purchase.paymentStatus = 'Partial';
    }

    await purchase.save();

    // Update supplier balance.
    final supplier = _findSupplier(purchase.supplierName, purchase.supplierGstin);
    if (supplier != null) {
      supplier.balance += amount;
      await supplier.save();
    }

    loadPurchases();
  }

  Future<void> deletePurchase(String purchaseId) async {
    final purchase = _db.purchaseInvoiceBox.get(purchaseId);
    if (purchase == null) return;

    await _auditLog.logPurchaseDeleted(purchase);

    // Restore stock (reduce it back)
    for (final item in purchase.items) {
      final product = _db.productBox.get(item.productId);
      if (product != null) {
        product.stockQuantity -= item.quantity;
        if (product.stockQuantity < 0) product.stockQuantity = 0;
        await product.save();
      }
    }

    // Reverse supplier balance by the unpaid portion.
    final supplier = _findSupplier(purchase.supplierName, purchase.supplierGstin);
    if (supplier != null) {
      final remaining = purchase.totalAmount - purchase.amountPaid;
      supplier.balance += remaining;
      await supplier.save();
    }

    await _db.purchaseInvoiceBox.delete(purchaseId);
    loadPurchases();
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

  double getTotalPurchases() {
    return state.fold(0.0, (sum, i) => sum + i.totalAmount);
  }

  double getTotalPayable() {
    return state
        .where((i) => i.paymentStatus != 'Paid')
        .fold(0.0, (sum, i) => sum + (i.totalAmount - i.amountPaid));
  }

  double getTotalPaid() {
    return state.fold(0.0, (sum, i) => sum + i.amountPaid);
  }
}
