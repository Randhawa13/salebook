import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/extensions/string_extensions.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../data/models/product_model.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../generated/app_localizations.dart';
import 'add_product_screen.dart';
import 'barcode_scanner_screen.dart';

class ProductPickerScreen extends ConsumerStatefulWidget {
  const ProductPickerScreen({super.key});

  @override
  ConsumerState<ProductPickerScreen> createState() =>
      _ProductPickerScreenState();
}

class _ProductPickerScreenState extends ConsumerState<ProductPickerScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final allProducts = ref.watch(productProvider);
    final products = _query.isEmpty
        ? allProducts
        : allProducts
              .where(
                (p) =>
                    p.name.toLowerCase().contains(_query.toLowerCase()) ||
                    (p.barcode?.contains(_query) ?? false) ||
                    (p.hsnCode?.contains(_query) ?? false),
              )
              .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.selectProduct)),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: l10n.searchProduct,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),

          // Product count
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${products.length} product${products.length != 1 ? 's' : ''}',
                  style: Theme.of(context).textTheme.bodySmall!,
                ),
                TextButton.icon(
                  onPressed: _scanBarcode,
                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                  label: Text(l10n.scanBarcode),
                ),
              ],
            ),
          ),

          // Product list
          Expanded(
            child: products.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: products.length,
                    itemBuilder: (context, index) {
                      final product = products[index];
                      return _ProductCard(
                        product: product,
                        onTap: () => _selectProduct(product),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addNewProduct,
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newProduct),
      ),
    );
  }

  Widget _buildEmptyState() {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_rounded, size: 64, color: context.cTextMuted),
          const SizedBox(height: 16),
          Text(
            l10n.noProductsFound,
            style: Theme.of(context).textTheme.bodyLarge!,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.tapNewProductToAdd,
            style: Theme.of(context).textTheme.bodySmall!,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _addNewProduct,
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.addNewProductLabel),
          ),
        ],
      ),
    );
  }

  void _selectProduct(ProductModel product) {
    Navigator.pop(context, product);
  }

  Future<void> _addNewProduct() async {
    final newProduct = await Navigator.push<ProductModel>(
      context,
      MaterialPageRoute(builder: (_) => const AddProductScreen()),
    );

    if (newProduct != null && mounted) {
      // Refresh list and select the new product
      ref.read(productProvider.notifier).loadProducts();
      Navigator.pop(context, newProduct);
    }
  }

  Future<void> _scanBarcode() async {
    final barcode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const BarcodeScannerScreen()),
    );
    if (barcode == null || !mounted) return;

    final allProducts = ref.read(productProvider);
    final product = allProducts.cast<ProductModel?>().firstWhere(
      (p) => p?.barcode == barcode,
      orElse: () => null,
    );

    if (product != null) {
      Navigator.pop(context, product);
    } else {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.noProductFoundBarcode(barcode))),
      );
    }
  }
}

class _ProductCard extends ConsumerWidget {
  final ProductModel product;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.onTap});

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
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: isExpired
                    ? AppColors.danger.withValues(alpha: 0.1)
                    : isLowStock
                    ? AppColors.danger.withValues(alpha: 0.1)
                    : AppColors.primary.withValues(alpha: 0.1),
                child: isExpired
                    ? const Icon(
                        Icons.warning_rounded,
                        color: AppColors.danger,
                        size: 18,
                      )
                    : Text(
                        product.name.initials,
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isLowStock
                              ? AppColors.danger
                              : AppColors.primary,
                        ),
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${l10n.stock}: ${product.stockQuantity.toStringAsFixed(product.stockQuantity == product.stockQuantity.toInt() ? 0 : 1)} ${product.unit}',
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                        fontWeight: isExpired || isLowStock
                            ? FontWeight.bold
                            : FontWeight.normal,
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
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    CurrencyFormatter.format(product.salePrice),
                    style: Theme.of(context).textTheme.titleSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${product.gstRate.toStringAsFixed(0)}% ${TaxLabels.regimeTax(l10n, isVat: isVat)}',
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
