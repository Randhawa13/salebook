import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/invoice_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../generated/app_localizations.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/filter_dropdown.dart';
import '../../widgets/status_badge.dart';
import 'create_invoice_screen.dart';
import 'invoice_detail_screen.dart';

class InvoiceListScreen extends ConsumerStatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  ConsumerState<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends ConsumerState<InvoiceListScreen> {
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final invoices = ref.watch(filteredInvoicesProvider);
    final customers = ref.watch(customerProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.invoices),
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
          if (_showFilters) _buildFilterPanel(customers, theme, l10n),
          Expanded(
            child: invoices.isEmpty
                ? EmptyStateWidget(
                    icon: Icons.receipt_rounded,
                    title: l10n.noMatchFilters,
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: invoices.length,
                    itemBuilder: (context, index) {
                      return _InvoiceCard(invoice: invoices[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreateInvoiceScreen()),
        ),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildFilterPanel(
    List<dynamic> customers,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    final paymentFilter = ref.watch(invoicePaymentFilterProvider);
    final dateFilter = ref.watch(invoiceDateFilterProvider);
    final customerFilter = ref.watch(invoiceCustomerFilterProvider);
    final typeFilter = ref.watch(invoiceTypeFilterProvider);
    final sort = ref.watch(invoiceSortProvider);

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
                  label: l10n.status,
                  value: paymentFilter,
                  items: const ['All', 'Paid', 'Unpaid', 'Partial', 'Overdue'],
                  onChanged: (v) =>
                      ref.read(invoicePaymentFilterProvider.notifier).state =
                          v!,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilterDropdown(
                  label: l10n.date,
                  value: dateFilter,
                  items: const ['All', 'Today', 'This Week', 'This Month'],
                  onChanged: (v) =>
                      ref.read(invoiceDateFilterProvider.notifier).state = v!,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: FilterDropdown(
                  label: l10n.customer,
                  value: customerFilter ?? 'All',
                  items: ['All', ...customers.map((c) => c.name as String)],
                  onChanged: (v) {
                    if (v == 'All') {
                      ref.read(invoiceCustomerFilterProvider.notifier).state =
                          null;
                    } else {
                      final c = customers.firstWhere((c) => c.name == v);
                      ref.read(invoiceCustomerFilterProvider.notifier).state =
                          c.id;
                    }
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilterDropdown(
                  label: l10n.type,
                  value: typeFilter ?? 'All',
                  items: const [
                    'All',
                    'Tax Invoice',
                    'Quotation',
                    'Proforma Invoice',
                  ],
                  onChanged: (v) {
                    ref.read(invoiceTypeFilterProvider.notifier).state =
                        v == 'All' ? null : v;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: FilterDropdown(
                  label: l10n.sort,
                  value: sort,
                  items: const [
                    'date_desc',
                    'date_asc',
                    'amount_desc',
                    'amount_asc',
                    'customer_asc',
                  ],
                  displayMap: const {
                    'date_desc': 'Newest First',
                    'date_asc': 'Oldest First',
                    'amount_desc': 'Amount High',
                    'amount_asc': 'Amount Low',
                    'customer_asc': 'Customer A-Z',
                  },
                  onChanged: (v) =>
                      ref.read(invoiceSortProvider.notifier).state = v!,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TextButton.icon(
                onPressed: () {
                  ref.read(invoicePaymentFilterProvider.notifier).state = 'All';
                  ref.read(invoiceDateFilterProvider.notifier).state = 'All';
                  ref.read(invoiceCustomerFilterProvider.notifier).state = null;
                  ref.read(invoiceTypeFilterProvider.notifier).state = null;
                  ref.read(invoiceMinAmountProvider.notifier).state = null;
                  ref.read(invoiceMaxAmountProvider.notifier).state = null;
                  ref.read(invoiceSortProvider.notifier).state = 'date_desc';
                },
                icon: const Icon(Icons.clear_rounded, size: 16),
                label: Text(l10n.clear),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InvoiceCard extends ConsumerWidget {
  final InvoiceModel invoice;

  const _InvoiceCard({required this.invoice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => InvoiceDetailScreen(invoice: invoice),
          ),
        ),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invoice.invoiceNumber,
                          style: Theme.of(context).textTheme.titleLarge!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          DateFormatter.dayMonthYear(invoice.date),
                          style: Theme.of(context).textTheme.bodySmall!,
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(
                    status: invoice.paymentStatus,
                    color: _statusColor,
                  ),
                ],
              ),
              const Divider(height: AppSpacing.xxl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          invoice.customerName,
                          style: Theme.of(context).textTheme.bodyMedium!
                              .copyWith(fontWeight: FontWeight.w500),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (invoice.dueDate != null)
                          Text(
                            '${l10n.due}: ${DateFormatter.dayMonthYear(invoice.dueDate!)}',
                            style: Theme.of(context).textTheme.labelSmall!
                                .copyWith(
                                  color: invoice.isOverdue
                                      ? AppColors.danger
                                      : context.cTextMuted,
                                ),
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.format(invoice.totalAmount),
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (invoice.paymentStatus != 'Paid')
                        Text(
                          '${l10n.due}: ${CurrencyFormatter.format(invoice.remainingAmount)}',
                          style: Theme.of(context).textTheme.labelSmall!
                              .copyWith(color: AppColors.danger),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  if (invoice.paymentStatus != 'Paid')
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _showPaymentDialog(context, ref),
                        icon: const Icon(Icons.payment_rounded, size: 18),
                        label: Text(l10n.markPaid),
                      ),
                    ),
                  if (invoice.paymentStatus != 'Paid')
                    const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => InvoiceDetailScreen(invoice: invoice),
                        ),
                      ),
                      icon: const Icon(Icons.share_rounded, size: 18),
                      label: Text(l10n.shareLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color get _statusColor {
    switch (invoice.paymentStatus) {
      case 'Paid':
        return AppColors.success;
      case 'Partial':
        return AppColors.warning;
      default:
        return invoice.isOverdue ? AppColors.danger : AppColors.info;
    }
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final controller = TextEditingController(
      text: invoice.remainingAmount.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.receivePayment),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            labelText: l10n.amount,
            prefixText: '${countryConfig.currencySymbol} ',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text) ?? 0;
              if (amount > 0) {
                ref
                    .read(invoiceProvider.notifier)
                    .markAsPaid(invoice.id, amount);
              }
              Navigator.pop(context);
            },
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
