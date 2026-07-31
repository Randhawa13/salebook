import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../data/local/database_service.dart';
import '../../data/models/stock_adjustment_model.dart';

final stockAdjustmentProvider = StateNotifierProvider<StockAdjustmentNotifier, List<StockAdjustmentModel>>((ref) {
  return StockAdjustmentNotifier();
});

class StockAdjustmentNotifier extends StateNotifier<List<StockAdjustmentModel>> {
  final _db = DatabaseService();

  StockAdjustmentNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadAdjustments();
  }

  void loadAdjustments() {
    if (!mounted) return;
    state = _db.stockAdjustmentBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> addAdjustment({
    required String productId,
    required double quantity,
    required String type,
    required String reason,
  }) async {
    final product = _db.productBox.get(productId);
    if (product == null) return;

    final stockBefore = product.stockQuantity;
    final stockAfter = type == 'Increase'
        ? stockBefore + quantity
        : stockBefore - quantity;

    if (stockAfter < 0) {
      throw Exception('Stock cannot be negative');
    }

    product.stockQuantity = stockAfter;
    await product.save();

    final adjustment = StockAdjustmentModel(
      id: const Uuid().v4(),
      productId: productId,
      productName: product.name,
      quantity: quantity,
      type: type,
      reason: reason,
      date: DateTime.now(),
      stockBefore: stockBefore,
      stockAfter: stockAfter,
      createdAt: DateTime.now(),
    );

    await _db.stockAdjustmentBox.put(adjustment.id, adjustment);
    loadAdjustments();
  }

  Future<void> deleteAdjustment(String id) async {
    final adjustment = _db.stockAdjustmentBox.get(id);
    if (adjustment == null) return;

    // Revert stock change
    final product = _db.productBox.get(adjustment.productId);
    if (product != null) {
      if (adjustment.type == 'Increase') {
        product.stockQuantity -= adjustment.quantity;
      } else {
        product.stockQuantity += adjustment.quantity;
      }
      if (product.stockQuantity < 0) product.stockQuantity = 0;
      await product.save();
    }

    await _db.stockAdjustmentBox.delete(id);
    loadAdjustments();
  }
}
