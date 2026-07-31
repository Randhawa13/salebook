import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../generated/app_localizations.dart';
import '../../../data/models/expense_model.dart';
import '../../../domain/providers/expense_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/filter_dropdown.dart';
import 'add_expense_screen.dart';

class ExpenseListScreen extends ConsumerStatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  ConsumerState<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends ConsumerState<ExpenseListScreen> {
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final expenses = ref.watch(filteredExpensesProvider);
    final total = ref.watch(expenseTotalProvider);
    final categories = ref.watch(expenseProvider.notifier).getCategories();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.expenses),
        actions: [
          IconButton(
            icon: Icon(
              _showFilters ? Icons.filter_list_off_rounded : Icons.filter_list_rounded,
            ),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          ),
        ],
      ),
      body: Column(
        children: [
          // Total expense card
          Card(
            margin: const EdgeInsets.all(AppSpacing.lg),
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.totalExpenses,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    CurrencyFormatter.format(total),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${expenses.length} expense${expenses.length != 1 ? 's' : ''}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer.withValues(
                        alpha: 0.8,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showFilters) _buildFilterPanel(categories, theme),
          Expanded(
            child: expenses.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.money_off_rounded,
                    title: l10n.noMatchFilters,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                    ),
                    itemCount: expenses.length,
                    itemBuilder: (context, index) =>
                        _ExpenseCard(expense: expenses[index]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.expense),
      ),
    );
  }

  Widget _buildFilterPanel(List<String> categories, ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    final categoryFilter = ref.watch(expenseFilterProvider);
    final dateFilter = ref.watch(expenseDateFilterProvider);
    final minAmount = ref.watch(expenseMinAmountProvider);
    final maxAmount = ref.watch(expenseMaxAmountProvider);
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final currencySymbol = countryConfig.currencySymbol;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (categories.isNotEmpty)
                Expanded(
                  child: FilterDropdown(
                    label: l10n.category,
                    value: categoryFilter,
                    items: ['All', ...categories],
                    onChanged: (v) =>
                        ref.read(expenseFilterProvider.notifier).state = v!,
                  ),
                )
              else
                const Expanded(child: SizedBox()),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilterDropdown(
                  label: l10n.date,
                  value: dateFilter,
                  items: const ['All', 'Today', 'This Week', 'This Month'],
                  onChanged: (v) =>
                      ref.read(expenseDateFilterProvider.notifier).state = v!,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: minAmount?.toString() ?? '',
                  decoration: InputDecoration(
                    labelText: l10n.minAmount(currencySymbol),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (v) =>
                      ref.read(expenseMinAmountProvider.notifier).state =
                          double.tryParse(v),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: TextFormField(
                  initialValue: maxAmount?.toString() ?? '',
                  decoration: InputDecoration(
                    labelText: l10n.maxAmount(currencySymbol),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (v) =>
                      ref.read(expenseMaxAmountProvider.notifier).state =
                          double.tryParse(v),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                ref.read(expenseFilterProvider.notifier).state = 'All';
                ref.read(expenseDateFilterProvider.notifier).state = 'All';
                ref.read(expenseMinAmountProvider.notifier).state = null;
                ref.read(expenseMaxAmountProvider.notifier).state = null;
              },
              icon: const Icon(Icons.clear_rounded, size: 16),
              label: Text(l10n.clear),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseCard extends ConsumerWidget {
  final ExpenseModel expense;

  const _ExpenseCard({required this.expense});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final isVat = (company?.taxRegime ?? CountryRegistry.getConfig(company?.countryCode).defaultTaxRegime) == TaxRegime.vat;
    final hasGst = expense.isGstExpense && (expense.gstAmount ?? 0) > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddExpenseScreen(expense: expense)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(Icons.arrow_upward_rounded, color: AppColors.danger),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.title,
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      expense.category,
                      style: Theme.of(context).textTheme.bodySmall!,
                    ),
                    if (expense.vendorName != null)
                      Text(
                        expense.vendorName!,
                        style: Theme.of(context).textTheme.labelSmall!,
                      ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.format(
                      expense.amount + (hasGst ? expense.gstAmount! : 0),
                    ),
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    DateFormatter.dayMonthYear(expense.date),
                    style: Theme.of(context).textTheme.labelSmall!,
                  ),
                  if (hasGst)
                    Text(
                      '${TaxLabels.regimeTax(l10n, isVat: isVat)}: ${CurrencyFormatter.format(expense.gstAmount!)}',
                      style: Theme.of(context).textTheme.labelSmall!,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
