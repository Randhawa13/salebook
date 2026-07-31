import 'dart:async';
import 'dart:convert';
import 'package:crypto/crypto.dart';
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
import '../../data/models/invoice_model.dart';
import '../../data/models/invoice_item_model.dart';
import '../../data/models/product_model.dart';
import '../services/reminder_service.dart';
import '../services/audit_log_service.dart';

final invoiceProvider = StateNotifierProvider<InvoiceNotifier, List<InvoiceModel>>((ref) {
  return InvoiceNotifier();
});

// Filter state providers
final invoicePaymentFilterProvider = StateProvider<String>((ref) => 'All');
final invoiceDateFilterProvider = StateProvider<String>((ref) => 'All');
final invoiceCustomerFilterProvider = StateProvider<String?>((ref) => null);
final invoiceTypeFilterProvider = StateProvider<String?>((ref) => null);
final invoiceMinAmountProvider = StateProvider<double?>((ref) => null);
final invoiceMaxAmountProvider = StateProvider<double?>((ref) => null);
final invoiceSortProvider = StateProvider<String>((ref) => 'date_desc');

// Legacy filter provider (for backward compat)
final invoiceFilterProvider = StateProvider<String>((ref) => 'All');

final filteredInvoicesProvider = Provider<List<InvoiceModel>>((ref) {
  final invoices = ref.watch(invoiceProvider);
  final paymentFilter = ref.watch(invoicePaymentFilterProvider);
  final dateFilter = ref.watch(invoiceDateFilterProvider);
  final customerFilter = ref.watch(invoiceCustomerFilterProvider);
  final typeFilter = ref.watch(invoiceTypeFilterProvider);
  final minAmount = ref.watch(invoiceMinAmountProvider);
  final maxAmount = ref.watch(invoiceMaxAmountProvider);
  final sort = ref.watch(invoiceSortProvider);
  final legacyFilter = ref.watch(invoiceFilterProvider);

  var result = List<InvoiceModel>.from(invoices);

  // Legacy payment filter (from app bar popup)
  if (legacyFilter != 'All') {
    switch (legacyFilter) {
      case 'Paid':
        result = result.where((i) => i.paymentStatus == 'Paid').toList();
        break;
      case 'Unpaid':
        result = result.where((i) => i.paymentStatus == 'Unpaid').toList();
        break;
      case 'Overdue':
        result = result.where((i) => i.isOverdue).toList();
        break;
    }
  }

  // Payment status filter
  if (paymentFilter != 'All') {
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
      case 'Overdue':
        result = result.where((i) => i.isOverdue).toList();
        break;
    }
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

  // Customer filter
  if (customerFilter != null && customerFilter.isNotEmpty) {
    result = result.where((i) => i.customerId == customerFilter).toList();
  }

  // Invoice type filter
  if (typeFilter != null && typeFilter.isNotEmpty) {
    result = result.where((i) => i.invoiceType == typeFilter).toList();
  }

  // Amount range filter
  if (minAmount != null) {
    result = result.where((i) => i.totalAmount >= minAmount).toList();
  }
  if (maxAmount != null) {
    result = result.where((i) => i.totalAmount <= maxAmount).toList();
  }

  // Sort
  switch (sort) {
    case 'date_desc':
      result.sort((a, b) => b.date.compareTo(a.date));
      break;
    case 'date_asc':
      result.sort((a, b) => a.date.compareTo(b.date));
      break;
    case 'amount_desc':
      result.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));
      break;
    case 'amount_asc':
      result.sort((a, b) => a.totalAmount.compareTo(b.totalAmount));
      break;
    case 'customer_asc':
      result.sort((a, b) => a.customerName.compareTo(b.customerName));
      break;
  }

  return result;
});

class InvoiceNotifier extends StateNotifier<List<InvoiceModel>> {
  final _db = DatabaseService();
  final _auditLog = AuditLogService();

  InvoiceNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadInvoices();
  }

  void loadInvoices() {
    if (!mounted) return;
    state = _db.invoiceBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  String _computeHash(InvoiceModel invoice) {
    final data = '${invoice.invoiceNumber}|${invoice.customerId}|${invoice.totalAmount.toStringAsFixed(2)}|${invoice.items.length}|${invoice.createdAt.millisecondsSinceEpoch}';
    return sha256.convert(utf8.encode(data)).toString();
  }

  bool verifyInvoiceHash(InvoiceModel invoice) {
    if (invoice.recordHash == null || invoice.recordHash!.isEmpty) return true;
    return invoice.recordHash == _computeHash(invoice);
  }

  List<InvoiceModel> getTamperedInvoices() {
    return state.where((i) => !verifyInvoiceHash(i)).toList();
  }

  Future<void> createInvoice({
    required String customerId,
    required String customerName,
    String? customerGstin,
    required List<Map<String, dynamic>> items,
    double discount = 0,
    DateTime? dueDate,
    String? notes,
    bool isGstInvoice = true,
    String invoiceType = 'Tax Invoice',
    String? placeOfSupply,
    GstType gstType = GstType.cgstSgst,
    CustomerModel? customer,
  }) async {
    final String prefix = invoiceType == 'Tax Invoice' ? 'INV' :
                          invoiceType == 'Proforma Invoice' ? 'PI' :
                          invoiceType == 'Quotation' ? 'QT' : 'INV';

    final company = _db.companyBox.isNotEmpty
        ? _db.companyBox.values.first as CompanyModel?
        : null;
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final regime = company?.taxRegime ?? countryConfig.defaultTaxRegime;

    // Auto-detect GST type from company/customer state when possible.
    GstType effectiveGstType = gstType;
    if (regime == TaxRegime.gst &&
        company != null &&
        customer != null &&
        company.state != null &&
        customer.state != null) {
      final companyState = company.state!.trim().toLowerCase();
      final customerState = customer.state!.trim().toLowerCase();
      effectiveGstType = companyState == customerState
          ? GstType.cgstSgst
          : GstType.igst;
    }

    final taxParams = TaxParams(
      regime: regime,
      gstType: effectiveGstType,
      vatType: VatType.exclusive,
    );

    final taxResult = TaxCalculator.calculateInvoice(
      items: items,
      invoiceDiscount: discount,
      params: taxParams,
    );

    final invoiceItems = taxResult.lines
        .map((line) => line.toInvoiceItemModel())
        .toList();

    final now = DateTime.now();
    final invoice = InvoiceModel(
      id: const Uuid().v4(),
      invoiceNumber: _db.generateInvoiceNumber(prefix),
      customerId: customerId,
      customerName: customerName,
      customerGstin: customerGstin,
      date: now,
      dueDate: dueDate,
      items: invoiceItems,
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
      isGstInvoice: regime == TaxRegime.gst && effectiveGstType != GstType.none,
      createdAt: now,
      invoiceType: invoiceType,
      isLocked: true,
      lockedAt: now,
      placeOfSupply: placeOfSupply,
      gstType: effectiveGstType.name,
      totalVat: taxResult.taxSummary
          .where((c) => c.label.toLowerCase().contains('vat'))
          .fold<double>(0, (sum, c) => sum + c.amount),
      countryCode: company?.countryCode ?? countryConfig.countryCode,
      currencyCode: company?.currencyCode ?? countryConfig.currencyCode,
      taxRegimeCode: regime.code,
    );

    // Compute and store hash
    invoice.recordHash = _computeHash(invoice);

    await _db.invoiceBox.put(invoice.id, invoice);

    // Audit log
    await _auditLog.logInvoiceCreated(invoice);

    // Schedule payment reminder
    if (invoice.dueDate != null) {
      ReminderService().scheduleInvoiceReminder(invoice);
    }

    // Reduce stock using the persisted Hive object.
    for (final item in items) {
      final product = item['product'] as ProductModel;
      final qty = (item['quantity'] as num).toDouble();
      final persisted = _db.productBox.get(product.id);
      if (persisted != null) {
        persisted.stockQuantity -= qty;
        if (persisted.stockQuantity < 0) persisted.stockQuantity = 0;
        await persisted.save();
      }
    }

    // Alert the user if any line item pushed a product to/below its threshold.
    unawaited(ReminderService().checkAndNotifyLowStock());

    // Update customer balance
    final customerRecord = _db.customerBox.get(customerId);
    if (customerRecord != null) {
      customerRecord.balance += invoice.totalAmount;
      await customerRecord.save();
    }

    // Notify the user of their current outstanding (pending/unpaid) payments.
    unawaited(ReminderService().notifyOutstandingSummary(
      createdInvoiceNumber: invoice.invoiceNumber,
    ));

    loadInvoices();
  }

  Future<void> markAsPaid(String invoiceId, double amount) async {
    final invoice = _db.invoiceBox.get(invoiceId);
    if (invoice == null) return;

    invoice.amountPaid += amount;

    if (invoice.amountPaid >= invoice.totalAmount) {
      invoice.paymentStatus = 'Paid';
    } else if (invoice.amountPaid > 0) {
      invoice.paymentStatus = 'Partial';
    }

    await invoice.save();

    // Audit log
    await _auditLog.logInvoicePayment(invoice, amount);

    // Cancel reminders if fully paid
    if (invoice.paymentStatus == 'Paid') {
      ReminderService().cancelInvoiceReminders(invoice.id);
    }

    // Update customer balance
    final customer = _db.customerBox.get(invoice.customerId);
    if (customer != null) {
      customer.balance -= amount;
      await customer.save();
    }

    loadInvoices();
  }

  Future<InvoiceModel?> convertToInvoice(InvoiceModel quotation) async {
    final invoice = InvoiceModel(
      id: const Uuid().v4(),
      invoiceNumber: _db.generateInvoiceNumber('INV'),
      customerId: quotation.customerId,
      customerName: quotation.customerName,
      customerGstin: quotation.customerGstin,
      date: DateTime.now(),
      dueDate: quotation.dueDate,
      items: quotation.items.map((i) => InvoiceItemModel(
        productId: i.productId,
        productName: i.productName,
        quantity: i.quantity,
        rate: i.rate,
        gstRate: i.gstRate,
        amount: i.amount,
        cgst: i.cgst,
        sgst: i.sgst,
        igst: i.igst,
        totalAmount: i.totalAmount,
        hsnCode: i.hsnCode,
        discount: i.discount,
        vatAmount: i.vatAmount,
        vatRate: i.vatRate,
        taxAmount: i.taxAmount,
        taxRate: i.taxRate,
      )).toList(),
      subTotal: quotation.subTotal,
      totalCgst: quotation.totalCgst,
      totalSgst: quotation.totalSgst,
      totalIgst: quotation.totalIgst,
      totalAmount: quotation.totalAmount,
      discount: quotation.discount,
      roundOff: quotation.roundOff,
      paymentStatus: 'Unpaid',
      amountPaid: 0,
      notes: quotation.notes,
      isGstInvoice: quotation.isGstInvoice,
      createdAt: DateTime.now(),
      invoiceType: 'Tax Invoice',
      isLocked: true,
      lockedAt: DateTime.now(),
      placeOfSupply: quotation.placeOfSupply,
      gstType: quotation.gstType,
    );

    invoice.recordHash = _computeHash(invoice);

    await _db.invoiceBox.put(invoice.id, invoice);

    // Audit log
    await _auditLog.logInvoiceCreated(invoice);

    // Reduce stock
    for (final item in invoice.items) {
      final product = _db.productBox.get(item.productId);
      if (product != null) {
        product.stockQuantity -= item.quantity;
        if (product.stockQuantity < 0) product.stockQuantity = 0;
        await product.save();
      }
    }

    // Alert the user if any line item pushed a product to/below its threshold.
    unawaited(ReminderService().checkAndNotifyLowStock());

    // Update customer balance
    final customer = _db.customerBox.get(invoice.customerId);
    if (customer != null) {
      customer.balance += invoice.totalAmount;
      await customer.save();
    }

    loadInvoices();
    return invoice;
  }

  Future<void> deleteInvoice(String invoiceId) async {
    final invoice = _db.invoiceBox.get(invoiceId);
    if (invoice == null) return;

    // Audit log BEFORE deletion
    await _auditLog.logInvoiceDeleted(invoice);

    // Cancel reminders
    ReminderService().cancelInvoiceReminders(invoice.id);

    // Restore stock
    for (final item in invoice.items) {
      final product = _db.productBox.get(item.productId);
      if (product != null) {
        product.stockQuantity += item.quantity;
        await product.save();
      }
    }

    // Adjust customer balance by the unpaid portion only.
    final customer = _db.customerBox.get(invoice.customerId);
    if (customer != null) {
      final remaining = invoice.totalAmount - invoice.amountPaid;
      customer.balance -= remaining;
      await customer.save();
    }

    await _db.invoiceBox.delete(invoiceId);
    loadInvoices();
  }

  double getTotalSales() {
    return state.fold(0.0, (sum, i) => sum + i.totalAmount);
  }

  double getTotalReceivable() {
    return state
        .where((i) => i.paymentStatus != 'Paid')
        .fold(0.0, (sum, i) => sum + (i.totalAmount - i.amountPaid));
  }

  double getTotalCollected() {
    return state.fold(0.0, (sum, i) => sum + i.amountPaid);
  }

  int getUnpaidCount() {
    return state.where((i) => i.paymentStatus != 'Paid').length;
  }

  int getOverdueCount() {
    return state.where((i) => i.isOverdue).length;
  }
}
