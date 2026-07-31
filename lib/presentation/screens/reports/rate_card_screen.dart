import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/rate_card_pdf_generator.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/product_provider.dart';
import '../../../generated/app_localizations.dart';
import '../../../domain/providers/bill_language_provider.dart';

class RateCardScreen extends ConsumerWidget {
  const RateCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productProvider);
    final company = ref.watch(companyProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.rateCard),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: products.isEmpty || company == null
                ? null
                : () => RateCardPdfGenerator.generateAndShare(
                    products,
                    company,
                    billLocalizations(ref),
                  ),
          ),
        ],
      ),
      body: products.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.format_list_numbered_rounded,
                    size: 64,
                    color: theme.dividerColor,
                  ),
                  const SizedBox(height: 16),
                  Text(l10n.noProducts, style: theme.textTheme.titleMedium),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final p = products[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Text(
                        '${index + 1}',
                        style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    title: Text(
                      p.name,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      'GST: ${p.gstRate}%',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    trailing: Text(
                      '${l10n.mrp}: ${p.salePrice.toStringAsFixed(0)}',
                      style: Theme.of(context).textTheme.titleSmall!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
