import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/database_service.dart';
import '../../data/models/product_model.dart';
import '../services/audit_log_service.dart';

final productProvider = StateNotifierProvider<ProductNotifier, List<ProductModel>>((ref) {
  return ProductNotifier();
});

final productSearchProvider = StateProvider<String>((ref) => '');

// New filter providers
final productCategoryFilterProvider = StateProvider<String?>((ref) => null);
final productStockFilterProvider = StateProvider<String>((ref) => 'All');
final productSortProvider = StateProvider<String>((ref) => 'newest');

final filteredProductsProvider = Provider<List<ProductModel>>((ref) {
  final products = ref.watch(productProvider);
  final query = ref.watch(productSearchProvider).toLowerCase();
  final categoryFilter = ref.watch(productCategoryFilterProvider);
  final stockFilter = ref.watch(productStockFilterProvider);
  final sort = ref.watch(productSortProvider);

  var result = List<ProductModel>.from(products);

  // Search filter
  if (query.isNotEmpty) {
    result = result.where((p) {
      return p.name.toLowerCase().contains(query) ||
          (p.barcode?.contains(query) ?? false) ||
          (p.hsnCode?.contains(query) ?? false);
    }).toList();
  }

  // Category filter
  if (categoryFilter != null && categoryFilter.isNotEmpty) {
    result = result.where((p) => p.category == categoryFilter).toList();
  }

  // Stock status filter
  switch (stockFilter) {
    case 'In Stock':
      result = result.where((p) => p.stockQuantity > 0).toList();
      break;
    case 'Out of Stock':
      result = result.where((p) => p.stockQuantity <= 0).toList();
      break;
    case 'Expired':
      result = result.where((p) =>
        p.expiryDate != null && p.expiryDate!.isBefore(DateTime.now())
      ).toList();
      break;
  }

  // Sort
  switch (sort) {
    case 'newest':
      result.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      break;
    case 'name_asc':
      result.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      break;
    case 'price_low':
      result.sort((a, b) => a.salePrice.compareTo(b.salePrice));
      break;
    case 'price_high':
      result.sort((a, b) => b.salePrice.compareTo(a.salePrice));
      break;
    case 'stock_low':
      result.sort((a, b) => a.stockQuantity.compareTo(b.stockQuantity));
      break;
    case 'stock_high':
      result.sort((a, b) => b.stockQuantity.compareTo(a.stockQuantity));
      break;
  }

  return result;
});

final lowStockProductsProvider = Provider<List<ProductModel>>((ref) {
  final products = ref.watch(productProvider);
  return products.where((p) => p.stockQuantity <= p.lowStockAlert).toList();
});

class ProductNotifier extends StateNotifier<List<ProductModel>> {
  final _db = DatabaseService();
  final _auditLog = AuditLogService();

  ProductNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadProducts();
  }

  void loadProducts() {
    if (!mounted) return;
    state = _db.productBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> addProduct(ProductModel product) async {
    await _db.productBox.put(product.id, product);
    loadProducts();
  }

  Future<void> updateProduct(ProductModel product) async {
    await product.save();
    loadProducts();
  }

  Future<void> deleteProduct(String id) async {
    final product = _db.productBox.get(id);
    if (product != null) {
      await _auditLog.logProductDeleted(product);
    }
    await _db.productBox.delete(id);
    loadProducts();
  }

  Future<void> updateStock(String productId, double quantity) async {
    final product = _db.productBox.get(productId);
    if (product != null) {
      product.stockQuantity += quantity;
      await product.save();
      loadProducts();
    }
  }

  Future<void> reduceStock(String productId, double quantity) async {
    final product = _db.productBox.get(productId);
    if (product != null) {
      product.stockQuantity -= quantity;
      if (product.stockQuantity < 0) product.stockQuantity = 0;
      await product.save();
      loadProducts();
    }
  }

  List<String> getCategories() {
    return state.map((p) => p.category).where((c) => c != null && c.isNotEmpty).toSet().cast<String>().toList();
  }

  int get productCount => state.length;

  double get totalStockValue {
    return state.fold(0.0, (sum, p) => sum + (p.salePrice * p.stockQuantity));
  }
}
