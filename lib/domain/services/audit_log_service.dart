import 'dart:convert';
import 'dart:developer' as developer;
import 'package:uuid/uuid.dart';
import '../../data/local/database_service.dart';
import '../../data/models/audit_log_model.dart';
import '../../data/models/invoice_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/purchase_invoice_model.dart';
import '../../data/models/expense_model.dart';

class AuditLogService {
  static final AuditLogService _instance = AuditLogService._internal();
  factory AuditLogService() => _instance;
  AuditLogService._internal();

  final _db = DatabaseService();

  Future<void> log({
    required String action,
    required String entityType,
    required String entityId,
    String? entityName,
    String? oldValue,
    String? newValue,
    double? amount,
  }) async {
    try {
      final log = AuditLogModel(
        id: const Uuid().v4(),
        action: action,
        entityType: entityType,
        entityId: entityId,
        entityName: entityName,
        oldValue: oldValue,
        newValue: newValue,
        timestamp: DateTime.now(),
        amount: amount,
      );
      await _db.auditLogBox.put(log.id, log);
    } catch (e) {
      developer.log('Audit log error: $e');
    }
  }

  Future<void> logInvoiceCreated(InvoiceModel invoice) async {
    await log(
      action: 'CREATE_INVOICE',
      entityType: 'Invoice',
      entityId: invoice.id,
      entityName: invoice.invoiceNumber,
      newValue: _safeJson({
        'customer': invoice.customerName,
        'amount': invoice.totalAmount,
        'items': invoice.items.length,
      }),
      amount: invoice.totalAmount,
    );
  }

  Future<void> logInvoiceDeleted(InvoiceModel invoice) async {
    await log(
      action: 'DELETE_INVOICE',
      entityType: 'Invoice',
      entityId: invoice.id,
      entityName: invoice.invoiceNumber,
      oldValue: _safeJson({
        'customer': invoice.customerName,
        'amount': invoice.totalAmount,
        'paymentStatus': invoice.paymentStatus,
      }),
      amount: invoice.totalAmount,
    );
  }

  Future<void> logInvoicePayment(InvoiceModel invoice, double amount) async {
    await log(
      action: 'PAYMENT_RECEIVED',
      entityType: 'Invoice',
      entityId: invoice.id,
      entityName: invoice.invoiceNumber,
      newValue: _safeJson({
        'amountPaid': amount,
        'newStatus': invoice.paymentStatus,
        'remaining': invoice.remainingAmount,
      }),
      amount: amount,
    );
  }

  Future<void> logProductDeleted(ProductModel product) async {
    await log(
      action: 'DELETE_PRODUCT',
      entityType: 'Product',
      entityId: product.id,
      entityName: product.name,
      oldValue: _safeJson({
        'stock': product.stockQuantity,
        'price': product.salePrice,
      }),
    );
  }

  Future<void> logCustomerDeleted(CustomerModel customer) async {
    await log(
      action: 'DELETE_CUSTOMER',
      entityType: 'Customer',
      entityId: customer.id,
      entityName: customer.name,
      oldValue: _safeJson({
        'balance': customer.balance,
        'phone': customer.phone,
      }),
    );
  }

  Future<void> logPurchaseDeleted(PurchaseInvoiceModel purchase) async {
    await log(
      action: 'DELETE_PURCHASE',
      entityType: 'Purchase',
      entityId: purchase.id,
      entityName: purchase.invoiceNumber,
      oldValue: _safeJson({
        'supplier': purchase.supplierName,
        'amount': purchase.totalAmount,
      }),
      amount: purchase.totalAmount,
    );
  }

  Future<void> logExpenseDeleted(ExpenseModel expense) async {
    await log(
      action: 'DELETE_EXPENSE',
      entityType: 'Expense',
      entityId: expense.id,
      entityName: expense.title,
      oldValue: _safeJson({
        'category': expense.category,
        'amount': expense.amount,
      }),
      amount: expense.amount,
    );
  }

  Future<void> logDataCleared() async {
    await log(
      action: 'DATA_CLEARED',
      entityType: 'System',
      entityId: 'all',
      entityName: 'All Data',
    );
  }

  List<AuditLogModel> getLogs({String? entityType, int limit = 500}) {
    var logs = _db.auditLogBox.values.toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));

    if (entityType != null) {
      logs = logs.where((l) => l.entityType == entityType).toList();
    }

    if (logs.length > limit) {
      logs = logs.sublist(0, limit);
    }

    return logs;
  }

  String _safeJson(Map<String, dynamic> data) {
    try {
      return jsonEncode(data);
    } catch (_) {
      return '{}';
    }
  }
}
