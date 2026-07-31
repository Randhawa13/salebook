import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/models/customer_model.dart';
import '../../../data/models/invoice_model.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../screens/invoices/invoice_detail_screen.dart';
import '../../../generated/app_localizations.dart';

class CustomerLedgerScreen extends ConsumerWidget {
  final CustomerModel customer;

  const CustomerLedgerScreen({super.key, required this.customer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final allInvoices = ref.watch(invoiceProvider);
    final customerInvoices =
        allInvoices.where((i) => i.customerId == customer.id).toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    final theme = Theme.of(context);

    double totalSales = 0;
    double totalPaid = 0;
    double totalDue = 0;
    for (final inv in customerInvoices) {
      totalSales += inv.totalAmount;
      totalPaid += inv.amountPaid;
      totalDue += inv.remainingAmount;
    }

    return Scaffold(
      appBar: AppBar(title: Text('${customer.name} - ${l10n.ledger}')),
      body: Column(
        children: [
          // Summary Cards
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryBox(
                        label: l10n.totalSales,
                        value: totalSales,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryBox(
                        label: l10n.totalPaid,
                        value: totalPaid,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryBox(
                        label: l10n.balanceDue,
                        value: totalDue,
                        color: totalDue > 0
                            ? AppColors.danger
                            : AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _SummaryBox(
                        label: l10n.invoices,
                        value: customerInvoices.length.toDouble(),
                        color: AppColors.info,
                        isCount: true,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(),
          // Ledger List
          Expanded(
            child: customerInvoices.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          size: 64,
                          color: theme.dividerColor,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.noTransactions,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : _LedgerList(invoices: customerInvoices),
          ),
        ],
      ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final bool isCount;

  const _SummaryBox({
    required this.label,
    required this.value,
    required this.color,
    this.isCount = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isCount
                ? value.toStringAsFixed(0)
                : CurrencyFormatter.format(value),
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerList extends StatelessWidget {
  final List<InvoiceModel> invoices;

  const _LedgerList({required this.invoices});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    double runningBalance = 0;
    final ledgerItems = <_LedgerItem>[];

    for (final inv in invoices) {
      // Invoice entry (adds to balance)
      runningBalance += inv.totalAmount;
      ledgerItems.add(
        _LedgerItem(
          date: inv.date,
          description: '${l10n.invoiceShort} ${inv.invoiceNumber}',
          debit: inv.totalAmount,
          credit: 0,
          balance: runningBalance,
          type: 'invoice',
          invoice: inv,
        ),
      );

      // Payment entry (reduces balance)
      if (inv.amountPaid > 0) {
        runningBalance -= inv.amountPaid;
        ledgerItems.add(
          _LedgerItem(
            date: inv.date,
            description: l10n.paymentReceived,
            debit: 0,
            credit: inv.amountPaid,
            balance: runningBalance,
            type: 'payment',
            invoice: inv,
          ),
        );
      }
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: ledgerItems.length,
      itemBuilder: (context, index) {
        final item = ledgerItems[index];
        return _LedgerCard(item: item);
      },
    );
  }
}

class _LedgerItem {
  final DateTime date;
  final String description;
  final double debit;
  final double credit;
  final double balance;
  final String type;
  final InvoiceModel invoice;

  _LedgerItem({
    required this.date,
    required this.description,
    required this.debit,
    required this.credit,
    required this.balance,
    required this.type,
    required this.invoice,
  });
}

class _LedgerCard extends StatelessWidget {
  final _LedgerItem item;

  const _LedgerCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final isInvoice = item.type == 'invoice';

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: isInvoice
            ? () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => InvoiceDetailScreen(invoice: item.invoice),
                ),
              )
            : null,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isInvoice
                      ? AppColors.danger.withValues(alpha: 0.1)
                      : AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isInvoice ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                  color: isInvoice ? AppColors.danger : AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.description,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      DateFormatter.dayMonthYear(item.date),
                      style: Theme.of(context).textTheme.labelSmall!,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (item.debit > 0)
                    Text(
                      '+ ${CurrencyFormatter.format(item.debit)}',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.danger,
                      ),
                    ),
                  if (item.credit > 0)
                    Text(
                      '- ${CurrencyFormatter.format(item.credit)}',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: theme.dividerColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${l10n.balance}: ${CurrencyFormatter.format(item.balance)}',
                      style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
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
}
