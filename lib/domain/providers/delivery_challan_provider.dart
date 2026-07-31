import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/local/database_service.dart';
import '../../data/models/delivery_challan_model.dart';
import '../../data/models/invoice_item_model.dart';
import '../../data/models/product_model.dart';

final deliveryChallanProvider = StateNotifierProvider<DeliveryChallanNotifier, List<DeliveryChallanModel>>((ref) {
  return DeliveryChallanNotifier();
});

class DeliveryChallanNotifier extends StateNotifier<List<DeliveryChallanModel>> {
  final _db = DatabaseService();

  DeliveryChallanNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadChallans();
  }

  void loadChallans() {
    if (!mounted) return;
    state = _db.deliveryChallanBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> createChallan({
    required String customerId,
    required String customerName,
    required List<Map<String, dynamic>> items,
    String? vehicleNumber,
    String? driverName,
    String? deliveryAddress,
  }) async {
    final challanItems = items.map((item) {
      final product = item['product'] as ProductModel?;
      if (product == null) throw ArgumentError('Challan item is missing a product');
      final qty = (item['quantity'] as num).toDouble();
      return InvoiceItemModel(
        productId: product.id,
        productName: product.name,
        quantity: qty,
        rate: 0,
        gstRate: 0,
        amount: 0,
        cgst: 0,
        sgst: 0,
        igst: 0,
        totalAmount: 0,
        hsnCode: product.hsnCode,
      );
    }).toList();

    final challan = DeliveryChallanModel(
      id: const Uuid().v4(),
      challanNumber: 'DC-${const Uuid().v4().split('-').first}',
      customerId: customerId,
      customerName: customerName,
      date: DateTime.now(),
      items: challanItems,
      vehicleNumber: vehicleNumber,
      driverName: driverName,
      deliveryAddress: deliveryAddress,
      status: 'Open',
      createdAt: DateTime.now(),
    );

    await _db.deliveryChallanBox.put(challan.id, challan);
    loadChallans();
  }

  Future<void> convertToInvoice(String challanId, String invoiceId) async {
    final challan = _db.deliveryChallanBox.get(challanId);
    if (challan == null) return;

    challan.status = 'Converted';
    challan.invoiceId = invoiceId;
    await challan.save();
    loadChallans();
  }

  Future<void> deleteChallan(String id) async {
    await _db.deliveryChallanBox.delete(id);
    loadChallans();
  }
}
