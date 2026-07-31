import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../data/enums/gst_type.dart';
import '../../../generated/app_localizations.dart';
import '../../../data/models/purchase_invoice_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/purchase_provider.dart';
import '../../../domain/providers/bill_language_provider.dart';

class PurchaseDetailScreen extends ConsumerWidget {
  final PurchaseInvoiceModel purchase;

  const PurchaseDetailScreen({super.key, required this.purchase});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isVat = purchase.taxRegime == TaxRegime.vat;

    return Scaffold(
      appBar: AppBar(
        title: Text(purchase.invoiceNumber),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(value, context, ref),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'print', child: Text(l10n.printLabel)),
              PopupMenuItem(value: 'pdf', child: Text(l10n.sharePdf)),
              PopupMenuItem(
                value: 'delete',
                child: Text(
                  l10n.delete,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: AppColors.danger,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(theme, isDark, ref: ref),
            const SizedBox(height: 16),

            if (company?.logoPath != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      image: DecorationImage(
                        image: FileImage(File(company!.logoPath!)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          company.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (company.gstin != null)
                          Text(
                            '${countryConfig.taxRegistrationLabel}: ${company.gstin}',
                            style: theme.textTheme.bodySmall,
                          ),
                      ],
                    ),
                  ),
                ],
              )
            else
              _buildInfoCard(
                theme,
                isDark,
                title: l10n.toLabel,
                name: company?.name ?? 'My Business',
                subtitle: company?.gstin != null
                    ? '${countryConfig.taxRegistrationLabel}: ${company!.gstin}'
                    : null,
              ),

            const SizedBox(height: 12),
            _buildInfoCard(
              theme,
              isDark,
              title: '${l10n.from} ${l10n.supplier}',
              name: purchase.supplierName,
              subtitle: purchase.supplierGstin != null
                  ? '${countryConfig.taxRegistrationLabel}: ${purchase.supplierGstin}'
                  : null,
            ),

            const SizedBox(height: 16),
            _buildDetailRow(
              theme,
              l10n.purchaseDate,
              DateFormatter.dayMonthYear(purchase.date),
            ),
            if (purchase.notes != null && purchase.notes!.isNotEmpty)
              _buildDetailRow(theme, l10n.notes, purchase.notes!),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),

            Text(
              l10n.items,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...purchase.items.map((item) => _buildItemRow(theme, item, l10n, isVat: isVat, ref: ref)),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            _buildTotalRow(l10n.subTotal, purchase.subTotal, ref: ref),
            if (purchase.taxRegime == TaxRegime.vat && purchase.totalVat > 0)
              _buildTotalRow(TaxLabels.component(l10n, 'VAT'), purchase.totalVat, ref: ref)
            else if (purchase.isGstInvoice) ...[
              if (purchase.gstType == GstType.igst.name)
                _buildTotalRow(TaxLabels.component(l10n, 'IGST'), purchase.totalIgst, ref: ref)
              else ...[
                _buildTotalRow(TaxLabels.component(l10n, 'CGST'), purchase.totalCgst, ref: ref),
                _buildTotalRow(TaxLabels.component(l10n, 'SGST'), purchase.totalSgst, ref: ref),
              ],
            ],
            if (purchase.discount > 0)
              _buildTotalRow(
                l10n.discount,
                -purchase.discount,
                isDiscount: true,
                ref: ref,
              ),
            if (purchase.roundOff != 0)
              _buildTotalRow(l10n.roundOff, purchase.roundOff, ref: ref),
            const Divider(),
            _buildTotalRow(l10n.totalLabel, purchase.totalAmount, isBold: true, ref: ref),
            if (purchase.amountPaid > 0) ...[
              _buildTotalRow(l10n.amountPaid, purchase.amountPaid, ref: ref),
              _buildTotalRow(
                l10n.balanceDue,
                purchase.remainingAmount,
                isBold: true,
                isDanger: true,
                ref: ref,
              ),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: purchase.paymentStatus != 'Paid'
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: ElevatedButton.icon(
                  onPressed: () => _showPaymentDialog(context, ref),
                  icon: const Icon(Icons.payments_rounded),
                  label: Text(
                    '${l10n.recordPayment} - ${CurrencyFormatter.format(purchase.remainingAmount, countryCode: company?.countryCode)}',
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildStatusCard(
    ThemeData theme,
    bool isDark, {
    required WidgetRef ref,
  }) {
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context)!;
        return _buildStatusCardInner(theme, isDark, l10n, ref: ref);
      },
    );
  }

  Widget _buildStatusCardInner(
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n, {
    required WidgetRef ref,
  }) {
    Color statusColor;
    switch (purchase.paymentStatus) {
      case 'Paid':
        statusColor = AppColors.success;
        break;
      case 'Partial':
        statusColor = AppColors.warning;
        break;
      default:
        statusColor = purchase.isOverdue ? AppColors.danger : AppColors.info;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: statusColor.withValues(alpha: isDark ? 0.35 : 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.shopping_cart_rounded, color: statusColor, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (purchase.paymentStatus == 'Paid'
                          ? l10n.paid
                          : purchase.paymentStatus == 'Partial'
                          ? l10n.partiallyPaid
                          : l10n.unpaid)
                      .toUpperCase(),
                  style: theme.textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                if (purchase.paymentStatus != 'Paid')
                  Text(
                    '${l10n.balance}: ${CurrencyFormatter.format(purchase.remainingAmount, countryCode: ref.read(companyProvider)?.countryCode)}',
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: statusColor.withValues(alpha: isDark ? 0.9 : 0.8),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.format(purchase.totalAmount, countryCode: ref.read(companyProvider)?.countryCode),
            style: theme.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(
    ThemeData theme,
    bool isDark, {
    required String title,
    required String name,
    String? subtitle,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall!.copyWith(
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            name,
            style: theme.textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: theme.textTheme.bodySmall!),
          ],
        ],
      ),
    );
  }

  Widget _buildDetailRow(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall!),
          Text(
            value,
            style: theme.textTheme.bodySmall!.copyWith(
              fontWeight: FontWeight.w500,
              color: theme.textTheme.bodyLarge?.color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(
    ThemeData theme,
    dynamic item,
    AppLocalizations l10n, {
    required bool isVat,
    required WidgetRef ref,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.productName,
                  style: theme.textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)} × ${CurrencyFormatter.format(item.rate, countryCode: ref.read(companyProvider)?.countryCode)}',
                  style: theme.textTheme.bodySmall!,
                ),
                if (item.hsnCode != null)
                  Text(
                    '${l10n.hsnCode}: ${item.hsnCode}',
                    style: theme.textTheme.labelSmall!,
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(item.totalAmount, countryCode: ref.read(companyProvider)?.countryCode),
                style: theme.textTheme.titleSmall!.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (item.gstRate > 0)
                Text(
                  '${TaxLabels.regimeTax(l10n, isVat: isVat)} ${item.gstRate}%',
                  style: theme.textTheme.labelSmall!,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    double value, {
    bool isBold = false,
    bool isDiscount = false,
    bool isDanger = false,
    required WidgetRef ref,
  }) {
    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                  color: isDanger
                      ? AppColors.danger
                      : theme.textTheme.bodyMedium?.color,
                ),
              ),
              Text(
                isDiscount && value < 0
                    ? '- ${CurrencyFormatter.format(value.abs(), countryCode: ref.read(companyProvider)?.countryCode)}'
                    : CurrencyFormatter.format(value, countryCode: ref.read(companyProvider)?.countryCode),
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                  color: isDanger
                      ? AppColors.danger
                      : isDiscount
                      ? AppColors.success
                      : theme.textTheme.bodyLarge?.color,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final controller = TextEditingController(
      text: purchase.remainingAmount.toStringAsFixed(2),
    );
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.recordPayment),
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
                    .read(purchaseProvider.notifier)
                    .markAsPaid(purchase.id, amount);
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      l10n.paymentRecorded(CurrencyFormatter.format(amount, countryCode: company?.countryCode)),
                    ),
                  ),
                );
              }
            },
            child: Text(l10n.record),
          ),
        ],
      ),
    );
  }

  void _handleMenuAction(
    String value,
    BuildContext context,
    WidgetRef ref,
  ) async {
    final company = ref.read(companyProvider);
    switch (value) {
      case 'print':
        if (company != null)
          await PdfGenerator.printPurchase(
            purchase,
            company,
            billLocalizations(ref),
          );
        break;
      case 'pdf':
        if (company != null)
          await PdfGenerator.sharePurchase(
            purchase,
            company,
            billLocalizations(ref),
          );
        break;
      case 'delete':
        _showDeleteDialog(context, ref);
        break;
    }
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deletePurchaseTitle),
        content: Text(l10n.deletePurchaseConfirm(purchase.invoiceNumber)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: theme.colorScheme.error,
              foregroundColor: theme.colorScheme.onError,
            ),
            onPressed: () {
              ref.read(purchaseProvider.notifier).deletePurchase(purchase.id);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
  }
}
