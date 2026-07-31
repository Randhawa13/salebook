import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../widgets/empty_state_widget.dart';
import '../../widgets/filter_dropdown.dart';
import '../../../generated/app_localizations.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/company_provider.dart';
import 'add_product_screen.dart';
import 'barcode_scanner_screen.dart';

class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  bool _showFilters = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final products = ref.watch(filteredProductsProvider);
    final lowStock = ref.watch(lowStockProductsProvider);
    final categories = ref.watch(productProvider.notifier).getCategories();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(AppStrings.products),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.all),
              Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.lowStock),
                    if (lowStock.isNotEmpty) ...[
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.danger,
                          borderRadius: BorderRadius.circular(AppRadius.round),
                        ),
                        child: Text(
                          '${lowStock.length}',
                          style: Theme.of(
                            context,
                          ).textTheme.labelSmall!.copyWith(color: Colors.white),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.qr_code_scanner_rounded),
              onPressed: () => _scanAndFindProduct(context, ref),
            ),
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
            if (_showFilters) _buildFilterPanel(categories),
            Expanded(
              child: TabBarView(
                children: [
                  _ProductListView(products: products),
                  _ProductListView(products: lowStock, isLowStock: true),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddProductScreen()),
          ),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }

  Widget _buildFilterPanel(List<String> categories) {
    final categoryFilter = ref.watch(productCategoryFilterProvider);
    final stockFilter = ref.watch(productStockFilterProvider);
    final sort = ref.watch(productSortProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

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
                    value: categoryFilter ?? 'All',
                    items: ['All', ...categories],
                    onChanged: (v) =>
                        ref.read(productCategoryFilterProvider.notifier).state =
                            v == 'All' ? null : v,
                  ),
                )
              else
                const Expanded(child: SizedBox()),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilterDropdown(
                  label: l10n.stock,
                  value: stockFilter,
                  items: const ['All', 'In Stock', 'Out of Stock', 'Expired'],
                  onChanged: (v) =>
                      ref.read(productStockFilterProvider.notifier).state = v!,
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
                    'newest',
                    'name_asc',
                    'price_low',
                    'price_high',
                    'stock_low',
                    'stock_high',
                  ],
                  displayMap: const {
                    'newest': 'Newest',
                    'name_asc': 'Name A-Z',
                    'price_low': 'Price Low',
                    'price_high': 'Price High',
                    'stock_low': 'Stock Low',
                    'stock_high': 'Stock High',
                  },
                  onChanged: (v) =>
                      ref.read(productSortProvider.notifier).state = v!,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              TextButton.icon(
                onPressed: () {
                  ref.read(productCategoryFilterProvider.notifier).state = null;
                  ref.read(productStockFilterProvider.notifier).state = 'All';
                  ref.read(productSortProvider.notifier).state = 'newest';
                  ref.read(productSearchProvider.notifier).state = '';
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

  Future<void> _scanAndFindProduct(BuildContext context, WidgetRef ref) async {
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (barcode == null) return;

    ref.read(productSearchProvider.notifier).state = barcode;
    final products = ref.read(filteredProductsProvider);

    if (products.isEmpty) {
      if (context.mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.noProductFoundBarcode(barcode))),
        );
      }
      return;
    }

    if (products.length == 1 && context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => AddProductScreen(product: products.first),
        ),
      );
    }
  }
}

class _ProductListView extends StatelessWidget {
  final List<ProductModel> products;
  final bool isLowStock;

  const _ProductListView({required this.products, this.isLowStock = false});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (products.isEmpty) {
      return EmptyStateWidget(
        icon: isLowStock
            ? Icons.check_circle_rounded
            : Icons.inventory_2_rounded,
        title: isLowStock ? l10n.noLowStockItems : l10n.noMatchFilters,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return _ProductCard(product: products[index]);
      },
    );
  }
}

class _ProductCard extends ConsumerWidget {
  final ProductModel product;

  const _ProductCard({required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final isVat = (company?.taxRegime ?? CountryRegistry.getConfig(company?.countryCode).defaultTaxRegime) == TaxRegime.vat;
    final isLowStock = product.stockQuantity <= product.lowStockAlert;
    final isExpired =
        product.expiryDate != null &&
        product.expiryDate!.isBefore(DateTime.now());

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: isExpired
              ? AppColors.danger.withValues(alpha: 0.1)
              : isLowStock
              ? AppColors.danger.withValues(alpha: 0.1)
              : AppColors.primary.withValues(alpha: 0.1),
          child: isExpired
              ? const Icon(Icons.warning_rounded, color: AppColors.danger, size: 16)
              : Text(
                  product.name.initials,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isLowStock ? AppColors.danger : AppColors.primary,
                  ),
                ),
        ),
        title: Text(
          product.name,
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.stock}: ${product.stockQuantity.toStringAsFixed(product.stockQuantity == product.stockQuantity.toInt() ? 0 : 1)} ${product.unit}',
              style: Theme.of(context).textTheme.bodySmall!.copyWith(
                fontWeight: isExpired || isLowStock ? FontWeight.bold : null,
                color: isExpired || isLowStock
                    ? AppColors.danger
                    : context.cTextSecondary,
              ),
            ),
            if (product.barcode != null)
              Text(
                '${l10n.barcode}: ${product.barcode}',
                style: Theme.of(context).textTheme.labelSmall!,
              ),
            if (product.hsnCode != null)
              Text(
                '${l10n.hsnCode}: ${product.hsnCode}',
                style: Theme.of(context).textTheme.labelSmall!,
              ),
            if (product.batchNumber != null)
              Text(
                '${l10n.batch}: ${product.batchNumber}',
                style: Theme.of(context).textTheme.labelSmall!,
              ),
            if (product.expiryDate != null)
              Text(
                'Exp: ${product.expiryDate!.day}/${product.expiryDate!.month}/${product.expiryDate!.year}',
                style: Theme.of(context).textTheme.labelSmall!.copyWith(
                  color: product.expiryDate!.isBefore(DateTime.now())
                      ? AppColors.danger
                      : context.cTextMuted,
                  fontWeight: product.expiryDate!.isBefore(DateTime.now())
                      ? FontWeight.bold
                      : null,
                ),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              CurrencyFormatter.format(product.salePrice),
              style: Theme.of(
                context,
              ).textTheme.titleSmall!.copyWith(fontWeight: FontWeight.bold),
            ),
            Text(
              '${product.gstRate}% ${TaxLabels.regimeTax(l10n, isVat: isVat)}',
              style: Theme.of(context).textTheme.labelSmall!,
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddProductScreen(product: product)),
        ),
      ),
    );
  }
}
