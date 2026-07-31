import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../core/country/tax_regime.dart';
import '../../../core/country/country_registry.dart';
import '../../../data/enums/gst_type.dart';
import '../../../data/models/invoice_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../generated/app_localizations.dart';
import '../../../domain/providers/bill_language_provider.dart';
import 'invoice_detail_screen.dart';

class QuotationDetailScreen extends ConsumerWidget {
  final InvoiceModel quotation;

  const QuotationDetailScreen({super.key, required this.quotation});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isVat = quotation.taxRegime == TaxRegime.vat;

    return Scaffold(
      appBar: AppBar(
        title: Text(quotation.invoiceNumber),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _sharePdf(ref, context),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(value, context, ref),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'print', child: Text(l10n.printQuotation)),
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
            // Status Card
            _buildStatusCard(theme, isDark, l10n, ref: ref),
            const SizedBox(height: 16),

            // Company Header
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
                theme: theme,
                isDark: isDark,
                title: l10n.from,
                name: company?.name ?? 'My Business',
                subtitle: company?.gstin != null
                    ? '${countryConfig.taxRegistrationLabel}: ${company!.gstin}'
                    : null,
              ),
            const SizedBox(height: 12),
            _buildInfoCard(
              theme: theme,
              isDark: isDark,
              title: l10n.billTo,
              name: quotation.customerName,
              subtitle: quotation.customerGstin != null
                  ? '${countryConfig.taxRegistrationLabel}: ${quotation.customerGstin}'
                  : null,
            ),

            const SizedBox(height: 16),
            _buildDetailRow(
              theme,
              l10n.quotationDate,
              DateFormatter.dayMonthYear(quotation.date),
            ),
            if (quotation.dueDate != null)
              _buildDetailRow(
                theme,
                l10n.validUntil,
                DateFormatter.dayMonthYear(quotation.dueDate!),
              ),

            const SizedBox(height: 20),
            const Divider(),
            const SizedBox(height: 12),

            // Items
            Text(
              l10n.items,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...quotation.items.map((item) => _buildItemRow(theme, item, l10n, isVat: isVat, ref: ref)),

            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),

            // Totals
            _buildTotalRow(l10n.subTotal, quotation.subTotal, ref: ref),
            if (quotation.taxRegime == TaxRegime.vat && quotation.totalVat > 0)
              _buildTotalRow(TaxLabels.component(l10n, 'VAT'), quotation.totalVat, ref: ref)
            else if (quotation.isGstInvoice) ...[
              if (quotation.gstType == GstType.igst.name)
                _buildTotalRow(TaxLabels.component(l10n, 'IGST'), quotation.totalIgst, ref: ref)
              else ...[
                _buildTotalRow(TaxLabels.component(l10n, 'CGST'), quotation.totalCgst, ref: ref),
                _buildTotalRow(TaxLabels.component(l10n, 'SGST'), quotation.totalSgst, ref: ref),
              ],
            ],
            if (quotation.discount > 0)
              _buildTotalRow(
                l10n.discount,
                -quotation.discount,
                isDiscount: true,
                ref: ref,
              ),
            if (quotation.roundOff != 0)
              _buildTotalRow(l10n.roundOff, quotation.roundOff, ref: ref),
            const Divider(),
            _buildTotalRow(
              l10n.totalLabel,
              quotation.totalAmount,
              isBold: true,
              ref: ref,
            ),

            const SizedBox(height: 24),

            // Notes
            if (quotation.notes != null && quotation.notes!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.notes,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(quotation.notes!, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Terms
            if (company?.termsText != null &&
                company!.termsText!.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 12),
              Text(
                l10n.termsConditions,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(company.termsText!, style: theme.textTheme.bodySmall),
              const SizedBox(height: 16),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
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
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _printQuotation(ref),
                  icon: const Icon(Icons.print_rounded),
                  label: Text(l10n.printLabel),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => _showConvertDialog(context, ref),
                  icon: const Icon(Icons.receipt_rounded),
                  label: Text(l10n.convertToInvoice),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n, {
    required WidgetRef ref,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        children: [
          Icon(Icons.request_quote_rounded, color: AppColors.info, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.quotation.toUpperCase(),
                  style: theme.textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.info,
                  ),
                ),
                Text(
                  '${l10n.validUntil} ${quotation.dueDate != null ? DateFormatter.dayMonthYear(quotation.dueDate!) : 'N/A'}',
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: AppColors.info.withValues(alpha: isDark ? 0.9 : 0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.format(quotation.totalAmount, countryCode: ref.read(companyProvider)?.countryCode),
            style: theme.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: AppColors.info,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required ThemeData theme,
    required bool isDark,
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
                ),
              ),
              Text(
                isDiscount && value < 0
                    ? '- ${CurrencyFormatter.format(value.abs(), countryCode: ref.read(companyProvider)?.countryCode)}'
                    : CurrencyFormatter.format(value, countryCode: ref.read(companyProvider)?.countryCode),
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
                  color: isDiscount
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

  void _showConvertDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.convertToInvoice),
        content: Text(l10n.convertQuotationConfirm(quotation.invoiceNumber)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.cancel),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final invoice = await ref
                  .read(invoiceProvider.notifier)
                  .convertToInvoice(quotation);
              if (invoice != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.invoiceCreated(invoice.invoiceNumber)),
                  ),
                );
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InvoiceDetailScreen(invoice: invoice),
                  ),
                );
              }
            },
            child: Text(l10n.convert),
          ),
        ],
      ),
    );
  }

  Future<void> _sharePdf(WidgetRef ref, BuildContext context) async {
    final company = ref.read(companyProvider);
    if (company != null) {
      await PdfGenerator.sharePdf(quotation, company, billLocalizations(ref));
    }
  }

  Future<void> _printQuotation(WidgetRef ref) async {
    final company = ref.read(companyProvider);
    if (company != null) {
      await PdfGenerator.printInvoice(
        quotation,
        company,
        billLocalizations(ref),
      );
    }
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
          await PdfGenerator.printInvoice(
            quotation,
            company,
            billLocalizations(ref),
          );
        break;
      case 'pdf':
        if (company != null)
          await PdfGenerator.sharePdf(
            quotation,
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
        title: Text(l10n.deleteQuotation),
        content: Text(l10n.deleteQuotationConfirm(quotation.invoiceNumber)),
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
              ref.read(invoiceProvider.notifier).deleteInvoice(quotation.id);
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
