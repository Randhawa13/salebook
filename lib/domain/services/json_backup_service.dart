import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/local/database_service.dart';
import '../../data/models/company_model.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/invoice_item_model.dart';
import '../../data/models/invoice_model.dart';
import '../../data/models/product_model.dart';

class JsonBackupService {
  JsonBackupService._();

  static Future<String> exportAllData() async {
    final db = DatabaseService();

    final exportData = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'companies': db.companyBox.values.map(_companyToJson).toList(),
      'customers': db.customerBox.values.map(_customerToJson).toList(),
      'products': db.productBox.values.map(_productToJson).toList(),
      'invoices': db.invoiceBox.values.map(_invoiceToJson).toList(),
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(exportData);
    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'salebook_backup_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(jsonString);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'SaleBook Data Backup',
    );

    return file.path;
  }

  static Future<void> importFromFile(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) throw Exception('File not found');

    final content = await file.readAsString();
    final data = jsonDecode(content) as Map<String, dynamic>;

    final db = DatabaseService();

    // Import companies
    if (data['companies'] != null) {
      await db.companyBox.clear();
      for (final item in data['companies'] as List) {
        final company = _jsonToCompany(item as Map<String, dynamic>);
        await db.companyBox.put(company.id, company);
      }
    }

    // Import customers
    if (data['customers'] != null) {
      await db.customerBox.clear();
      for (final item in data['customers'] as List) {
        final customer = _jsonToCustomer(item as Map<String, dynamic>);
        await db.customerBox.put(customer.id, customer);
      }
    }

    // Import products
    if (data['products'] != null) {
      await db.productBox.clear();
      for (final item in data['products'] as List) {
        final product = _jsonToProduct(item as Map<String, dynamic>);
        await db.productBox.put(product.id, product);
      }
    }

    // Import invoices
    if (data['invoices'] != null) {
      await db.invoiceBox.clear();
      for (final item in data['invoices'] as List) {
        final invoice = _jsonToInvoice(item as Map<String, dynamic>);
        await db.invoiceBox.put(invoice.id, invoice);
      }
    }
  }

  // --- To JSON ---
  static Map<String, dynamic> _companyToJson(CompanyModel c) => {
        'id': c.id, 'name': c.name, 'gstin': c.gstin, 'address': c.address,
        'phone': c.phone, 'email': c.email, 'upiId': c.upiId,
        'state': c.state, 'pincode': c.pincode,
      };

  static Map<String, dynamic> _customerToJson(CustomerModel c) => {
        'id': c.id, 'name': c.name, 'phone': c.phone, 'email': c.email,
        'address': c.address, 'gstin': c.gstin, 'balance': c.balance,
        'state': c.state, 'city': c.city, 'pincode': c.pincode,
        'isSupplier': c.isSupplier, 'createdAt': c.createdAt.toIso8601String(),
      };

  static Map<String, dynamic> _productToJson(ProductModel p) => {
        'id': p.id, 'name': p.name, 'description': p.description,
        'hsnCode': p.hsnCode, 'purchasePrice': p.purchasePrice,
        'salePrice': p.salePrice, 'stockQuantity': p.stockQuantity,
        'unit': p.unit, 'gstRate': p.gstRate, 'barcode': p.barcode,
        'lowStockAlert': p.lowStockAlert, 'category': p.category,
        'createdAt': p.createdAt.toIso8601String(),
      };

  static Map<String, dynamic> _invoiceToJson(InvoiceModel i) => {
        'id': i.id, 'invoiceNumber': i.invoiceNumber,
        'customerId': i.customerId, 'customerName': i.customerName,
        'customerGstin': i.customerGstin,
        'date': i.date.toIso8601String(),
        'dueDate': i.dueDate?.toIso8601String(),
        'items': i.items.map((item) => {
              'productId': item.productId, 'productName': item.productName,
              'quantity': item.quantity, 'rate': item.rate,
              'gstRate': item.gstRate, 'amount': item.amount,
              'cgst': item.cgst, 'sgst': item.sgst, 'igst': item.igst,
              'totalAmount': item.totalAmount, 'hsnCode': item.hsnCode,
            }).toList(),
        'subTotal': i.subTotal, 'totalCgst': i.totalCgst,
        'totalSgst': i.totalSgst, 'totalIgst': i.totalIgst,
        'totalAmount': i.totalAmount, 'discount': i.discount,
        'roundOff': i.roundOff, 'paymentStatus': i.paymentStatus,
        'amountPaid': i.amountPaid, 'notes': i.notes,
        'isGstInvoice': i.isGstInvoice,
        'createdAt': i.createdAt.toIso8601String(),
      };

  // --- From JSON ---
  static CompanyModel _jsonToCompany(Map<String, dynamic> j) => CompanyModel(
        id: j['id'] ?? '', name: j['name'] ?? '',
        gstin: j['gstin'], address: j['address'], phone: j['phone'],
        email: j['email'], upiId: j['upiId'], state: j['state'],
        pincode: j['pincode'], createdAt: DateTime.now(), updatedAt: DateTime.now(),
      );

  static CustomerModel _jsonToCustomer(Map<String, dynamic> j) => CustomerModel(
        id: j['id'] ?? '', name: j['name'] ?? '', phone: j['phone'],
        email: j['email'], address: j['address'], gstin: j['gstin'],
        balance: (j['balance'] ?? 0.0).toDouble(), state: j['state'],
        city: j['city'], pincode: j['pincode'], isSupplier: j['isSupplier'] ?? false,
        createdAt: j['createdAt'] != null ? DateTime.parse(j['createdAt']) : DateTime.now(),
        updatedAt: DateTime.now(),
      );

  static ProductModel _jsonToProduct(Map<String, dynamic> j) => ProductModel(
        id: j['id'] ?? '', name: j['name'] ?? '', description: j['description'],
        hsnCode: j['hsnCode'], purchasePrice: (j['purchasePrice'] ?? 0.0).toDouble(),
        salePrice: (j['salePrice'] ?? 0.0).toDouble(),
        stockQuantity: (j['stockQuantity'] ?? 0.0).toDouble(),
        unit: j['unit'] ?? 'PCS', gstRate: (j['gstRate'] ?? 18.0).toDouble(),
        barcode: j['barcode'], lowStockAlert: (j['lowStockAlert'] ?? 5.0).toDouble(),
        category: j['category'],
        createdAt: j['createdAt'] != null ? DateTime.parse(j['createdAt']) : DateTime.now(),
        updatedAt: DateTime.now(),
      );

  static InvoiceModel _jsonToInvoice(Map<String, dynamic> j) => InvoiceModel(
        id: j['id'] ?? '', invoiceNumber: j['invoiceNumber'] ?? '',
        customerId: j['customerId'] ?? '', customerName: j['customerName'] ?? '',
        customerGstin: j['customerGstin'],
        date: j['date'] != null ? DateTime.parse(j['date']) : DateTime.now(),
        dueDate: j['dueDate'] != null ? DateTime.parse(j['dueDate']) : null,
        items: (j['items'] as List? ?? []).map((item) => InvoiceItemModel(
              productId: item['productId'] ?? '', productName: item['productName'] ?? '',
              quantity: (item['quantity'] ?? 0.0).toDouble(), rate: (item['rate'] ?? 0.0).toDouble(),
              gstRate: (item['gstRate'] ?? 0.0).toDouble(), amount: (item['amount'] ?? 0.0).toDouble(),
              cgst: (item['cgst'] ?? 0.0).toDouble(), sgst: (item['sgst'] ?? 0.0).toDouble(),
              igst: (item['igst'] ?? 0.0).toDouble(), totalAmount: (item['totalAmount'] ?? 0.0).toDouble(),
              hsnCode: item['hsnCode'],
            )).toList(),
        subTotal: (j['subTotal'] ?? 0.0).toDouble(),
        totalCgst: (j['totalCgst'] ?? 0.0).toDouble(),
        totalSgst: (j['totalSgst'] ?? 0.0).toDouble(),
        totalIgst: (j['totalIgst'] ?? 0.0).toDouble(),
        totalAmount: (j['totalAmount'] ?? 0.0).toDouble(),
        discount: (j['discount'] ?? 0.0).toDouble(),
        roundOff: (j['roundOff'] ?? 0.0).toDouble(),
        paymentStatus: j['paymentStatus'] ?? 'Unpaid',
        amountPaid: (j['amountPaid'] ?? 0.0).toDouble(),
        notes: j['notes'], isGstInvoice: j['isGstInvoice'] ?? true,
        createdAt: j['createdAt'] != null ? DateTime.parse(j['createdAt']) : DateTime.now(),
        invoiceType: j['invoiceType'] ?? 'Tax Invoice',
        placeOfSupply: j['placeOfSupply'],
        gstType: j['gstType'] ?? 'cgstSgst',
      );
}
