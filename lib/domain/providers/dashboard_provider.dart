import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'customer_provider.dart';
import 'product_provider.dart';
import 'invoice_provider.dart';
import 'purchase_provider.dart';
import 'expense_provider.dart';

final dashboardProvider = Provider<DashboardStats>((ref) {
  final customers = ref.watch(customerProvider);
  final products = ref.watch(productProvider);
  final invoices = ref.watch(invoiceProvider);
  final purchases = ref.watch(purchaseProvider);
  final expenses = ref.watch(expenseProvider);

  final invoiceNotifier = ref.read(invoiceProvider.notifier);
  final customerNotifier = ref.read(customerProvider.notifier);
  final productNotifier = ref.read(productProvider.notifier);
  final purchaseNotifier = ref.read(purchaseProvider.notifier);
  final expenseNotifier = ref.read(expenseProvider.notifier);

  final totalSales = invoiceNotifier.getTotalSales();
  final totalPurchases = purchaseNotifier.getTotalPurchases();
  final totalExpenses = expenseNotifier.getTotalExpenses();

  return DashboardStats(
    totalSales: totalSales,
    totalReceivable: invoiceNotifier.getTotalReceivable(),
    totalCollected: invoiceNotifier.getTotalCollected(),
    unpaidCount: invoiceNotifier.getUnpaidCount(),
    overdueCount: invoiceNotifier.getOverdueCount(),
    customerCount: customerNotifier.customerCount,
    productCount: productNotifier.productCount,
    totalStockValue: productNotifier.totalStockValue,
    lowStockCount: products.where((p) => p.stockQuantity <= p.lowStockAlert).length,
    totalPurchases: totalPurchases,
    totalExpenses: totalExpenses,
    netProfit: totalSales - totalPurchases - totalExpenses,
  );
});

class DashboardStats {
  final double totalSales;
  final double totalReceivable;
  final double totalCollected;
  final int unpaidCount;
  final int overdueCount;
  final int customerCount;
  final int productCount;
  final double totalStockValue;
  final int lowStockCount;
  final double totalPurchases;
  final double totalExpenses;
  final double netProfit;

  DashboardStats({
    required this.totalSales,
    required this.totalReceivable,
    required this.totalCollected,
    required this.unpaidCount,
    required this.overdueCount,
    required this.customerCount,
    required this.productCount,
    required this.totalStockValue,
    required this.lowStockCount,
    required this.totalPurchases,
    required this.totalExpenses,
    required this.netProfit,
  });
}
