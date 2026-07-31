import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/company_model.dart';
import '../models/customer_model.dart';
import '../models/product_model.dart';
import '../models/invoice_model.dart';
import '../models/invoice_item_model.dart';
import '../models/expense_model.dart';
import '../models/category_model.dart';
import '../models/invoice_style.dart';
import '../models/purchase_invoice_model.dart';
import '../models/credit_note_model.dart';
import '../models/debit_note_model.dart';
import '../models/stock_adjustment_model.dart';
import '../models/delivery_challan_model.dart';
import '../models/audit_log_model.dart';
import '../models/sync_metadata.dart';
import 'backup_dirty_tracker.dart';
import 'sync_metadata_service.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  bool _initialized = false;
  Completer<void>? _initCompleter;

  late Box<CompanyModel> _companyBox;
  late Box<CustomerModel> _customerBox;
  late Box<ProductModel> _productBox;
  late Box<InvoiceModel> _invoiceBox;
  late Box<PurchaseInvoiceModel> _purchaseInvoiceBox;
  late Box<ExpenseModel> _expenseBox;
  late Box<CategoryModel> _categoryBox;
  late Box<CreditNoteModel> _creditNoteBox;
  late Box<DebitNoteModel> _debitNoteBox;
  late Box<StockAdjustmentModel> _stockAdjustmentBox;
  late Box<DeliveryChallanModel> _deliveryChallanBox;
  late Box<AuditLogModel> _auditLogBox;
  late Box<SyncMetadata> _syncMetadataBox;

  Future<void> init() async {
    if (_initialized) return;
    if (_initCompleter != null) return _initCompleter!.future;

    final completer = Completer<void>();
    _initCompleter = completer;

    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(CompanyModelAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(CustomerModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ProductModelAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(InvoiceItemModelAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(InvoiceModelAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(ExpenseModelAdapter());
    }
    if (!Hive.isAdapterRegistered(6)) {
      Hive.registerAdapter(CategoryModelAdapter());
    }
    if (!Hive.isAdapterRegistered(10)) {
      Hive.registerAdapter(InvoiceStyleAdapter());
    }
    if (!Hive.isAdapterRegistered(11)) {
      Hive.registerAdapter(PurchaseInvoiceModelAdapter());
    }
    if (!Hive.isAdapterRegistered(12)) {
      Hive.registerAdapter(CreditNoteModelAdapter());
    }
    if (!Hive.isAdapterRegistered(13)) {
      Hive.registerAdapter(DebitNoteModelAdapter());
    }
    if (!Hive.isAdapterRegistered(14)) {
      Hive.registerAdapter(StockAdjustmentModelAdapter());
    }
    if (!Hive.isAdapterRegistered(15)) {
      Hive.registerAdapter(DeliveryChallanModelAdapter());
    }
    if (!Hive.isAdapterRegistered(16)) {
      Hive.registerAdapter(AuditLogModelAdapter());
    }
    if (!Hive.isAdapterRegistered(17)) {
      Hive.registerAdapter(SyncMetadataAdapter());
    }

    // Open all boxes in parallel to reduce startup time.
    // Keep each future typed so Dart infers the correct Box<T> type.
    final companyBoxFuture = Hive.openBox<CompanyModel>('companies');
    final customerBoxFuture = Hive.openBox<CustomerModel>('customers');
    final productBoxFuture = Hive.openBox<ProductModel>('products');
    final invoiceBoxFuture = Hive.openBox<InvoiceModel>('invoices');
    final purchaseInvoiceBoxFuture = Hive.openBox<PurchaseInvoiceModel>(
      'purchaseInvoices',
    );
    final expenseBoxFuture = Hive.openBox<ExpenseModel>('expenses');
    final categoryBoxFuture = Hive.openBox<CategoryModel>('categories');
    final creditNoteBoxFuture = Hive.openBox<CreditNoteModel>('creditNotes');
    final debitNoteBoxFuture = Hive.openBox<DebitNoteModel>('debitNotes');
    final stockAdjustmentBoxFuture = Hive.openBox<StockAdjustmentModel>(
      'stockAdjustments',
    );
    final deliveryChallanBoxFuture = Hive.openBox<DeliveryChallanModel>(
      'deliveryChallans',
    );
    final auditLogBoxFuture = Hive.openBox<AuditLogModel>('auditLogs');
    final syncMetadataBoxFuture = Hive.openBox<SyncMetadata>('syncMetadata');

    await Future.wait([
      companyBoxFuture,
      customerBoxFuture,
      productBoxFuture,
      invoiceBoxFuture,
      purchaseInvoiceBoxFuture,
      expenseBoxFuture,
      categoryBoxFuture,
      creditNoteBoxFuture,
      debitNoteBoxFuture,
      stockAdjustmentBoxFuture,
      deliveryChallanBoxFuture,
      auditLogBoxFuture,
      syncMetadataBoxFuture,
    ]);

    _syncMetadataBox = await syncMetadataBoxFuture;
    SyncMetadataService.instance.init(_syncMetadataBox);

    _companyBox = await companyBoxFuture;
    _customerBox = await customerBoxFuture;
    _productBox = await productBoxFuture;
    _invoiceBox = await invoiceBoxFuture;
    _purchaseInvoiceBox = await purchaseInvoiceBoxFuture;
    _expenseBox = await expenseBoxFuture;
    _categoryBox = await categoryBoxFuture;
    _creditNoteBox = await creditNoteBoxFuture;
    _debitNoteBox = await debitNoteBoxFuture;
    _stockAdjustmentBox = await stockAdjustmentBoxFuture;
    _deliveryChallanBox = await deliveryChallanBoxFuture;
    _auditLogBox = await auditLogBoxFuture;

    // Seed default data in parallel when needed.
    final seedFutures = <Future<void>>[];
    if (_categoryBox.isEmpty) seedFutures.add(seedCategories());
    if (_companyBox.isEmpty) seedFutures.add(createDefaultCompany());
    if (seedFutures.isNotEmpty) {
      await Future.wait(seedFutures);
    }

    _initialized = true;
    _watchBoxes();
    completer.complete();
    _initCompleter = null;
  }

  void _watchBoxes() {
    final boxes = <Box<dynamic>, String>{
      _companyBox: 'companies',
      _customerBox: 'customers',
      _productBox: 'products',
      _invoiceBox: 'invoices',
      _purchaseInvoiceBox: 'purchaseInvoices',
      _expenseBox: 'expenses',
      _categoryBox: 'categories',
      _creditNoteBox: 'creditNotes',
      _debitNoteBox: 'debitNotes',
      _stockAdjustmentBox: 'stockAdjustments',
      _deliveryChallanBox: 'deliveryChallans',
      _auditLogBox: 'auditLogs',
    };

    for (final entry in boxes.entries) {
      final boxName = entry.value;
      entry.key.watch().listen((event) {
        BackupDirtyTracker.instance.markDirty(boxName);

        if (event.deleted) {
          final key = event.key?.toString();
          if (key != null && key.isNotEmpty) {
            SyncMetadataService.instance.recordDelete(boxName, key);
          }
        } else {
          final dynamic value = event.value;
          final String? docId = value?.id?.toString() ?? event.key?.toString();
          if (docId != null && docId.isNotEmpty) {
            SyncMetadataService.instance.recordUpsert(boxName, docId);
          }
        }
      });
    }
  }

  Future<void> seedCategories() async {
    final now = DateTime.now();
    final productCategories = [
      'Electronics',
      'Groceries',
      'Clothing',
      'Furniture',
      'Stationery',
      'Hardware',
      'Pharmacy',
      'Other',
    ];
    final expenseCategories = [
      'Rent',
      'Salary',
      'Utilities',
      'Transport',
      'Marketing',
      'Office Supplies',
      'Raw Materials',
      'Other',
    ];

    for (final name in productCategories) {
      final id = _generateId();
      await _categoryBox.put(
        id,
        CategoryModel(
          id: id,
          name: name,
          type: 'product',
          createdAt: now,
        ),
      );
    }

    for (final name in expenseCategories) {
      final id = _generateId();
      await _categoryBox.put(
        id,
        CategoryModel(
          id: id,
          name: name,
          type: 'expense',
          createdAt: now,
        ),
      );
    }
  }

  Future<void> createDefaultCompany() async {
    final now = DateTime.now();
    final id = _generateId();
    await _companyBox.put(
      id,
      CompanyModel(
        id: id,
        name: 'My Business',
        createdAt: now,
        updatedAt: now,
      ),
    );
  }

  // Boxes
  Box<CompanyModel> get companyBox => _companyBox;
  Box<CustomerModel> get customerBox => _customerBox;
  Box<ProductModel> get productBox => _productBox;
  Box<InvoiceModel> get invoiceBox => _invoiceBox;
  Box<PurchaseInvoiceModel> get purchaseInvoiceBox => _purchaseInvoiceBox;
  Box<ExpenseModel> get expenseBox => _expenseBox;
  Box<CategoryModel> get categoryBox => _categoryBox;
  Box<CreditNoteModel> get creditNoteBox => _creditNoteBox;
  Box<DebitNoteModel> get debitNoteBox => _debitNoteBox;
  Box<StockAdjustmentModel> get stockAdjustmentBox => _stockAdjustmentBox;
  Box<DeliveryChallanModel> get deliveryChallanBox => _deliveryChallanBox;
  Box<AuditLogModel> get auditLogBox => _auditLogBox;
  Box<SyncMetadata> get syncMetadataBox => _syncMetadataBox;

  // Helpers
  String _generateId() => const Uuid().v4();

  String generateInvoiceNumber(String prefix) {
    final now = DateTime.now();
    final year = now.year.toString().substring(2);
    final month = now.month.toString().padLeft(2, '0');
    final count = _invoiceBox.length + 1;
    return '$prefix-$year$month-${count.toString().padLeft(4, '0')}';
  }

  String generatePurchaseNumber() {
    final now = DateTime.now();
    final year = now.year.toString().substring(2);
    final month = now.month.toString().padLeft(2, '0');
    final count = _purchaseInvoiceBox.length + 1;
    return 'PUR-$year$month-${count.toString().padLeft(4, '0')}';
  }

  String generateCustomerCode() {
    final count = _customerBox.length + 1;
    return 'CUST-${count.toString().padLeft(4, '0')}';
  }

  String generateProductCode() {
    final count = _productBox.length + 1;
    return 'PROD-${count.toString().padLeft(4, '0')}';
  }

  // Backup / Export all data as JSON-like map
  Map<String, dynamic> exportAllData() {
    return {
      'companies': _companyBox.values
          .map((e) => {'id': e.id, 'name': e.name})
          .toList(),
      'customers': _customerBox.values
          .map((e) => {'id': e.id, 'name': e.name})
          .toList(),
      'products': _productBox.values
          .map((e) => {'id': e.id, 'name': e.name})
          .toList(),
      'invoices': _invoiceBox.values
          .map((e) => {'id': e.id, 'number': e.invoiceNumber})
          .toList(),
    };
  }

  Future<void> clearAll() async {
    await _companyBox.clear();
    await _customerBox.clear();
    await _productBox.clear();
    await _invoiceBox.clear();
    await _purchaseInvoiceBox.clear();
    await _expenseBox.clear();
    await _categoryBox.clear();
    await _creditNoteBox.clear();
    await _debitNoteBox.clear();
    await _stockAdjustmentBox.clear();
    await _deliveryChallanBox.clear();
    await _auditLogBox.clear();
    await _syncMetadataBox.clear();
  }

  Future<void> clearAllBoxes() async {
    await _companyBox.clear();
    await _customerBox.clear();
    await _productBox.clear();
    await _invoiceBox.clear();
    await _purchaseInvoiceBox.clear();
    await _expenseBox.clear();
    await _categoryBox.clear();
    await _creditNoteBox.clear();
    await _debitNoteBox.clear();
    await _stockAdjustmentBox.clear();
    await _deliveryChallanBox.clear();
    await _auditLogBox.clear();
    await _syncMetadataBox.clear();
  }
}
