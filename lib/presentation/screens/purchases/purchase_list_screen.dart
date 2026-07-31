import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../generated/app_localizations.dart';

import '../../../domain/providers/purchase_provider.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/filter_dropdown.dart';
import 'create_purchase_screen.dart';
import 'purchase_detail_screen.dart';

class PurchaseListScreen extends ConsumerStatefulWidget {
  const PurchaseListScreen({super.key});

  @override
  ConsumerState<PurchaseListScreen> createState() => _PurchaseListScreenState();
}

class _PurchaseListScreenState extends ConsumerState<PurchaseListScreen> {
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final purchases = ref.watch(filteredPurchasesProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.purchaseInvoices),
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
          if (_showFilters) _buildFilterPanel(theme),
          Expanded(child: _PurchaseListView(purchases: purchases)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CreatePurchaseScreen()),
        ),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.purchase),
      ),
    );
  }

  Widget _buildFilterPanel(ThemeData theme) {
    final l10n = AppLocalizations.of(context)!;
    final paymentFilter = ref.watch(purchasePaymentFilterProvider);
    final dateFilter = ref.watch(purchaseDateFilterProvider);
    final supplierQuery = ref.watch(purchaseSupplierSearchProvider);
    final controller = TextEditingController(text: supplierQuery);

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
                  items: const ['All', 'Paid', 'Unpaid', 'Partial'],
                  onChanged: (v) =>
                      ref.read(purchasePaymentFilterProvider.notifier).state =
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
                      ref.read(purchaseDateFilterProvider.notifier).state = v!,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextFormField(
            controller: controller,
            decoration: InputDecoration(
              labelText: l10n.searchSupplier,
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: supplierQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded),
                      onPressed: () {
                        ref
                                .read(purchaseSupplierSearchProvider.notifier)
                                .state =
                            '';
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
            ),
            onChanged: (v) =>
                ref.read(purchaseSupplierSearchProvider.notifier).state = v,
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                ref.read(purchasePaymentFilterProvider.notifier).state = 'All';
                ref.read(purchaseDateFilterProvider.notifier).state = 'All';
                ref.read(purchaseSupplierSearchProvider.notifier).state = '';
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

class _PurchaseListView extends StatelessWidget {
  final List<dynamic> purchases;

  const _PurchaseListView({required this.purchases});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (purchases.isEmpty) {
      return EmptyStateWidget(
        icon: Icons.shopping_cart_rounded,
        title: l10n.noMatchFilters,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: purchases.length,
      itemBuilder: (context, index) {
        final purchase = purchases[index];
        return Card(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PurchaseDetailScreen(purchase: purchase),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: purchase.paymentStatus == 'Paid'
                              ? AppColors.success.withValues(alpha: 0.1)
                              : purchase.paymentStatus == 'Partial'
                              ? AppColors.warning.withValues(alpha: 0.1)
                              : AppColors.danger.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Text(
                          purchase.paymentStatus.toUpperCase(),
                          style: Theme.of(context).textTheme.labelSmall!
                              .copyWith(
                                fontWeight: FontWeight.bold,
                                color: purchase.paymentStatus == 'Paid'
                                    ? AppColors.success
                                    : purchase.paymentStatus == 'Partial'
                                    ? AppColors.warning
                                    : AppColors.danger,
                              ),
                        ),
                      ),
                      Text(
                        CurrencyFormatter.format(purchase.totalAmount),
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    purchase.invoiceNumber,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    purchase.supplierName,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_rounded,
                        size: 14,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${purchase.date.day}/${purchase.date.month}/${purchase.date.year}',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(width: AppSpacing.lg),
                      Icon(
                        Icons.shopping_bag_rounded,
                        size: 14,
                        color: theme.textTheme.bodySmall?.color,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${purchase.items.length} item${purchase.items.length > 1 ? 's' : ''}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
