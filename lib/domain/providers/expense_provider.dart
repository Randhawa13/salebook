import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/local/database_service.dart';
import '../../data/models/expense_model.dart';
import '../services/audit_log_service.dart';

final expenseProvider = StateNotifierProvider<ExpenseNotifier, List<ExpenseModel>>((ref) {
  return ExpenseNotifier();
});

final expenseFilterProvider = StateProvider<String>((ref) => 'All');

// New filter providers
final expenseDateFilterProvider = StateProvider<String>((ref) => 'All');
final expenseMinAmountProvider = StateProvider<double?>((ref) => null);
final expenseMaxAmountProvider = StateProvider<double?>((ref) => null);

final expenseTotalProvider = Provider<double>((ref) {
  final expenses = ref.watch(expenseProvider);
  return expenses.fold(0.0, (sum, e) => sum + e.amount + (e.gstAmount ?? 0));
});

final filteredExpensesProvider = Provider<List<ExpenseModel>>((ref) {
  final expenses = ref.watch(expenseProvider);
  final categoryFilter = ref.watch(expenseFilterProvider);
  final dateFilter = ref.watch(expenseDateFilterProvider);
  final minAmount = ref.watch(expenseMinAmountProvider);
  final maxAmount = ref.watch(expenseMaxAmountProvider);

  var result = List<ExpenseModel>.from(expenses);

  // Category filter
  if (categoryFilter != 'All') {
    result = result.where((e) => e.category == categoryFilter).toList();
  }

  // Date filter
  final now = DateTime.now();
  switch (dateFilter) {
    case 'Today':
      result = result.where((e) =>
        e.date.year == now.year && e.date.month == now.month && e.date.day == now.day
      ).toList();
      break;
    case 'This Week':
      final weekAgo = now.subtract(const Duration(days: 7));
      result = result.where((e) => e.date.isAfter(weekAgo)).toList();
      break;
    case 'This Month':
      result = result.where((e) =>
        e.date.year == now.year && e.date.month == now.month
      ).toList();
      break;
  }

  // Amount range filter
  if (minAmount != null) {
    result = result.where((e) => e.amount >= minAmount).toList();
  }
  if (maxAmount != null) {
    result = result.where((e) => e.amount <= maxAmount).toList();
  }

  result.sort((a, b) => b.date.compareTo(a.date));
  return result;
});

class ExpenseNotifier extends StateNotifier<List<ExpenseModel>> {
  final _db = DatabaseService();
  final _auditLog = AuditLogService();

  ExpenseNotifier() : super([]) {
    unawaited(_init());
  }

  Future<void> _init() async {
    await DatabaseService().init();
    if (!mounted) return;
    loadExpenses();
  }

  void loadExpenses() {
    if (!mounted) return;
    state = _db.expenseBox.values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  Future<void> addExpense(ExpenseModel expense) async {
    await _db.expenseBox.put(expense.id, expense);
    loadExpenses();
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    await expense.save();
    loadExpenses();
  }

  Future<void> deleteExpense(String id) async {
    final expense = _db.expenseBox.get(id);
    if (expense != null) {
      await _auditLog.logExpenseDeleted(expense);
    }
    await _db.expenseBox.delete(id);
    loadExpenses();
  }

  double getTotalExpenses() {
    return state.fold(0.0, (sum, e) => sum + e.amount + (e.gstAmount ?? 0));
  }

  double getTotalByCategory(String category) {
    return state
        .where((e) => e.category == category)
        .fold(0.0, (sum, e) => sum + e.amount + (e.gstAmount ?? 0));
  }

  List<String> getCategories() {
    return state
        .map((e) => e.category)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
  }
}
