import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/database_service.dart';
import '../../data/models/customer_model.dart';
import '../services/audit_log_service.dart';

final customerProvider = StateNotifierProvider<CustomerNotifier, List<CustomerModel>>((ref) {
  return CustomerNotifier();
});

final customerSearchProvider = StateProvider<String>((ref) => '');

// New filter providers
final customerBalanceFilterProvider = StateProvider<String>((ref) => 'All');
final customerSortProvider = StateProvider<String>((ref) => 'newest');

final filteredCustomersProvider = Provider<List<CustomerModel>>((ref) {
  final customers = ref.watch(customerProvider);
  final query = ref.watch(customerSearchProvider).toLowerCase();
  final balanceFilter = ref.watch(customerBalanceFilterProvider);
  final sort = ref.watch(customerSortProvider);

  var result = List<CustomerModel>.from(customers);

  // Search filter
  if (query.isNotEmpty) {
    result = result.where((c) {
      return c.name.toLowerCase().contains(query) ||
          (c.phone?.contains(query) ?? false) ||
          (c.gstin?.toLowerCase().contains(query) ?? false);
    }).toList();
  }

  // Balance filter
  switch (balanceFilter) {
    case 'Has Dues':
      result = result.where((c) => c.balance > 0).toList();
      break;
    case 'Zero Balance':
      result = result.where((c) => c.balance == 0).toList();
      break;
    case 'Advance':
      result = result.where((c) => c.balance < 0).toList();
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
    case 'balance_high':
      result.sort((a, b) => b.balance.compareTo(a.balance));
      break;
    case 'balance_low':
      result.sort((a, b) => a.balance.compareTo(b.balance));
      break;
  }

  return result;
});

class CustomerNotifier extends StateNotifier<List<CustomerModel>> {
  final _db = DatabaseService();
  final _auditLog = AuditLogService();

  CustomerNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadCustomers();
  }

  void loadCustomers() {
    if (!mounted) return;
    state = _db.customerBox.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<void> addCustomer(CustomerModel customer) async {
    await _db.customerBox.put(customer.id, customer);
    loadCustomers();
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    await customer.save();
    loadCustomers();
  }

  Future<void> deleteCustomer(String id) async {
    final customer = _db.customerBox.get(id);
    if (customer != null) {
      await _auditLog.logCustomerDeleted(customer);
    }
    await _db.customerBox.delete(id);
    loadCustomers();
  }

  Future<void> updateBalance(String customerId, double amount) async {
    final customer = _db.customerBox.get(customerId);
    if (customer != null) {
      customer.balance += amount;
      await customer.save();
      loadCustomers();
    }
  }

  double getTotalReceivable() {
    return state.fold(0.0, (sum, c) => sum + (c.balance > 0 ? c.balance : 0));
  }

  double getTotalPayable() {
    return state.fold(0.0, (sum, c) => sum + (c.balance < 0 ? c.balance.abs() : 0));
  }

  int get customerCount => state.length;
}
