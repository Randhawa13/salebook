import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/purchase_provider.dart';
import '../../../domain/providers/expense_provider.dart';
import '../../../generated/app_localizations.dart';

class BalanceSheetScreen extends ConsumerWidget {
  const BalanceSheetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final products = ref.watch(productProvider);
    final invoices = ref.watch(invoiceProvider);
    final purchases = ref.watch(purchaseProvider);
    final expenses = ref.watch(expenseProvider);

    // Assets
    final stockValue = products.fold(
      0.0,
      (sum, p) => sum + (p.stockQuantity * p.purchasePrice),
    );
    final receivables = invoices
        .where((i) => i.paymentStatus != 'Paid')
        .fold(0.0, (sum, i) => sum + (i.totalAmount - i.amountPaid));
    final totalCollected = invoices.fold(0.0, (sum, i) => sum + i.amountPaid);
    final totalPurchasePayments = purchases.fold(
      0.0,
      (sum, p) => sum + p.amountPaid,
    );
    final totalExpenses = expenses.fold(0.0, (sum, e) => sum + e.amount);
    final cash = totalCollected - totalPurchasePayments - totalExpenses;

    final totalAssets = stockValue + receivables + cash;

    // Liabilities
    final payables = purchases
        .where((p) => p.paymentStatus != 'Paid')
        .fold(0.0, (sum, p) => sum + (p.totalAmount - p.amountPaid));

    final totalLiabilities = payables;

    // Equity
    final equity = totalAssets - totalLiabilities;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.balanceSheet)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Card
            Card(
              elevation: 0,
              color: theme.colorScheme.primaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      l10n.netWorth,
                      style: theme.textTheme.labelSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.8,
                        ),
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      CurrencyFormatter.format(equity),
                      style: theme.textTheme.headlineMedium!.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      equity >= 0 ? l10n.businessInProfit : l10n.businessInLoss,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: theme.colorScheme.onPrimaryContainer.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Assets Section
            _buildSectionHeader(theme, l10n.assets, AppColors.success),
            const SizedBox(height: 12),
            _buildLineItem(
              theme,
              l10n.stockInventory,
              stockValue,
              Icons.inventory_2,
            ),
            _buildLineItem(
              theme,
              l10n.accountsReceivable,
              receivables,
              Icons.account_balance_wallet_rounded,
            ),
            _buildLineItem(
              theme,
              l10n.cashAndBank,
              cash,
              Icons.account_balance_rounded,
            ),
            const Divider(height: 24),
            _buildTotalLine(
              theme,
              l10n.totalAssets,
              totalAssets,
              AppColors.success,
            ),

            const SizedBox(height: 24),

            // Liabilities Section
            _buildSectionHeader(theme, l10n.liabilities, AppColors.danger),
            const SizedBox(height: 12),
            _buildLineItem(
              theme,
              l10n.accountsPayable,
              payables,
              Icons.shopping_cart_rounded,
            ),
            const Divider(height: 24),
            _buildTotalLine(
              theme,
              l10n.totalLiabilities,
              totalLiabilities,
              AppColors.danger,
            ),

            const SizedBox(height: 24),

            // Equity Section
            _buildSectionHeader(theme, l10n.ownersEquity, AppColors.info),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.totalAssets,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(totalAssets),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.lessTotalLiabilities),
                      Text(
                        '- ${CurrencyFormatter.format(totalLiabilities)}',
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        l10n.ownersEquity,
                        style: theme.textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(equity),
                        style: theme.textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: equity >= 0
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Accounting Equation
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                children: [
                  Text(
                    l10n.accountingEquation,
                    style: theme.textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.assetsEqualsLiabilitiesPlusEquity,
                    style: theme.textTheme.bodyMedium!,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${CurrencyFormatter.formatInteger(totalAssets)} = ${CurrencyFormatter.formatInteger(totalLiabilities)} + ${CurrencyFormatter.formatInteger(equity)}',
                    style: theme.textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, Color color) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildLineItem(
    ThemeData theme,
    String label,
    double value,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            CurrencyFormatter.format(value),
            style: theme.textTheme.bodyLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalLine(
    ThemeData theme,
    String label,
    double value,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          const SizedBox(width: 32),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.titleLarge!.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          Text(
            CurrencyFormatter.format(value),
            style: theme.textTheme.titleLarge!.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
