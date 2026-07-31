import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../data/models/customer_model.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../customers/customer_ledger_screen.dart';
import '../../../generated/app_localizations.dart';

class PartyOutstandingScreen extends ConsumerWidget {
  const PartyOutstandingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customers = ref.watch(customerProvider);
    final invoices = ref.watch(invoiceProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    // Calculate outstanding per customer
    final partyData = customers
        .map((c) {
          final customerInvoices = invoices
              .where((i) => i.customerId == c.id)
              .toList();
          final totalSales = customerInvoices.fold(
            0.0,
            (sum, i) => sum + i.totalAmount,
          );
          final totalPaid = customerInvoices.fold(
            0.0,
            (sum, i) => sum + i.amountPaid,
          );
          final balance = totalSales - totalPaid;
          return (
            customer: c,
            totalSales: totalSales,
            totalPaid: totalPaid,
            balance: balance,
          );
        })
        .where((p) => p.balance > 0)
        .toList();

    partyData.sort((a, b) => b.balance.compareTo(a.balance));

    final totalOutstanding = partyData.fold(0.0, (sum, p) => sum + p.balance);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.partyOutstanding)),
      body: Column(
        children: [
          // Total outstanding card
          Card(
            margin: const EdgeInsets.all(16),
            color: theme.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.totalOutstanding,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(totalOutstanding),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${partyData.length} party${partyData.length != 1 ? 'ies' : ''} due',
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
          // List
          Expanded(
            child: partyData.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.check_circle_rounded,
                          size: 64,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l10n.allClearNoOutstanding,
                          style: theme.textTheme.titleMedium,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: partyData.length,
                    itemBuilder: (context, index) {
                      final p = partyData[index];
                      return _PartyCard(
                        customer: p.customer,
                        balance: p.balance,
                        totalSales: p.totalSales,
                        totalPaid: p.totalPaid,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _PartyCard extends StatelessWidget {
  final CustomerModel customer;
  final double balance;
  final double totalSales;
  final double totalPaid;

  const _PartyCard({
    required this.customer,
    required this.balance,
    required this.totalSales,
    required this.totalPaid,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CustomerLedgerScreen(customer: customer),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.danger.withValues(alpha: 0.1),
                    child: Text(
                      customer.name.substring(0, 1).toUpperCase(),
                      style: theme.textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.danger,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          customer.name,
                          style: theme.textTheme.titleLarge!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (customer.phone != null)
                          Text(
                            customer.phone!,
                            style: theme.textTheme.bodySmall!,
                          ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        CurrencyFormatter.format(balance),
                        style: theme.textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.danger,
                        ),
                      ),
                      Text(l10n.due, style: theme.textTheme.labelSmall!),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildStatChip(l10n.totalLabel, totalSales, theme),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: _buildStatChip(l10n.paid, totalPaid, theme)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildStatChip(
                      l10n.due,
                      balance,
                      theme,
                      isDanger: true,
                    ),
                  ),
                ],
              ),
              if (customer.phone != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _makeCall(customer.phone!),
                        icon: const Icon(Icons.phone_rounded, size: 16),
                        label: Text(l10n.call),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openWhatsApp(customer.phone!),
                        icon: const Icon(
                          Icons.chat_rounded,
                          size: 16,
                          color: Color(0xFF25D366),
                        ),
                        label: Text(
                          l10n.whatsapp,
                          style: theme.textTheme.bodyMedium!.copyWith(
                            color: Color(0xFF25D366),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatChip(
    String label,
    double value,
    ThemeData theme, {
    bool isDanger = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: isDanger
            ? AppColors.danger.withValues(alpha: 0.08)
            : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Column(
        children: [
          Text(label, style: theme.textTheme.labelSmall!),
          Text(
            CurrencyFormatter.format(value),
            style: theme.textTheme.bodySmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: isDanger
                  ? AppColors.danger
                  : theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _makeCall(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openWhatsApp(String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'[^\d+]'), '');
    final uri = Uri.parse('https://wa.me/$cleaned');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
