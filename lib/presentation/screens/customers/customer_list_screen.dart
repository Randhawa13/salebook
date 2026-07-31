import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/filter_dropdown.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/customer_model.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../generated/app_localizations.dart';
import 'add_customer_screen.dart';
import 'customer_ledger_screen.dart';

class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final customers = ref.watch(filteredCustomersProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.customers),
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
          if (_showFilters) _buildFilterPanel(),
          Expanded(
            child: customers.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.people_rounded,
                    title: l10n.noMatchFilters,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: customers.length,
                    itemBuilder: (context, index) {
                      final customer = customers[index];
                      return _CustomerCard(
                        customer: customer,
                        onTap: () =>
                            _showCustomerOptions(context, ref, customer),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddCustomerScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildFilterPanel() {
    final l10n = AppLocalizations.of(context)!;
    final balanceFilter = ref.watch(customerBalanceFilterProvider);
    final sort = ref.watch(customerSortProvider);
    final theme = Theme.of(context);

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
              Expanded(
                child: FilterDropdown(
                  label: l10n.balance,
                  value: balanceFilter,
                  items: const ['All', 'Has Dues', 'Zero Balance', 'Advance'],
                  onChanged: (v) =>
                      ref.read(customerBalanceFilterProvider.notifier).state =
                          v!,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilterDropdown(
                  label: l10n.sort,
                  value: sort,
                  items: const [
                    'newest',
                    'name_asc',
                    'balance_high',
                    'balance_low',
                  ],
                  displayMap: const {
                    'newest': 'Newest',
                    'name_asc': 'Name A-Z',
                    'balance_high': 'Balance High',
                    'balance_low': 'Balance Low',
                  },
                  onChanged: (v) =>
                      ref.read(customerSortProvider.notifier).state = v!,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                ref.read(customerBalanceFilterProvider.notifier).state = 'All';
                ref.read(customerSortProvider.notifier).state = 'newest';
                ref.read(customerSearchProvider.notifier).state = '';
              },
              icon: const Icon(Icons.clear_rounded, size: 16),
              label: Text(l10n.clear),
            ),
          ),
        ],
      ),
    );
  }

  void _showCustomerOptions(
    BuildContext context,
    WidgetRef ref,
    CustomerModel customer,
  ) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.primary,
              ),
              title: Text(l10n.viewLedger),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CustomerLedgerScreen(customer: customer),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: Text(l10n.edit),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddCustomerScreen(customer: customer),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_rounded, color: AppColors.danger),
              title: Text(
                l10n.delete,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium!.copyWith(color: AppColors.danger),
              ),
              onTap: () {
                Navigator.pop(context);
                ref.read(customerProvider.notifier).deleteCustomer(customer.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomerCard extends StatelessWidget {
  final CustomerModel customer;
  final VoidCallback onTap;

  const _CustomerCard({required this.customer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final hasBalance = customer.balance != 0;
    final isReceivable = customer.balance > 0;
    final taxLabel = CountryRegistry.getConfig(
      customer.countryCode,
    ).taxRegistrationLabel;
    final taxNumber = customer.countryCode == 'IN'
        ? customer.gstin
        : customer.taxRegistrationNumber;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary.withValues(alpha: 0.1),
          child: Text(
            customer.name.initials,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
        ),
        title: Text(
          customer.name,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (customer.phone != null)
              Text(
                customer.phone!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            if (taxNumber != null)
              Text(
                '$taxLabel: $taxNumber',
                style: Theme.of(context).textTheme.labelSmall!,
              ),
          ],
        ),
        trailing: hasBalance
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.format(customer.balance.abs()),
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isReceivable
                          ? AppColors.danger
                          : AppColors.success,
                    ),
                  ),
                  Text(
                    isReceivable ? l10n.receivable : l10n.payable,
                    style: Theme.of(context).textTheme.labelSmall!.copyWith(
                      color: isReceivable
                          ? AppColors.danger
                          : AppColors.success,
                    ),
                  ),
                ],
              )
            : null,
      ),
    );
  }
}
