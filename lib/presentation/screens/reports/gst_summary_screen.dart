import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/credit_note_provider.dart';
import '../../../domain/providers/debit_note_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/purchase_provider.dart';
import '../../../generated/app_localizations.dart';

class GstSummaryScreen extends ConsumerWidget {
  const GstSummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final isVat = (company?.taxRegime ?? countryConfig.defaultTaxRegime) ==
        TaxRegime.vat;
    final invoices = ref.watch(invoiceProvider);
    final purchases = ref.watch(purchaseProvider);
    final creditNotes = ref.watch(creditNoteProvider);
    final debitNotes = ref.watch(debitNoteProvider);
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    // Calculate GST/VAT for current month
    final now = DateTime.now();
    final currentMonthInvoices = invoices
        .where((i) => i.date.month == now.month && i.date.year == now.year)
        .toList();
    final currentMonthPurchases = purchases
        .where((p) => p.date.month == now.month && p.date.year == now.year)
        .toList();
    final currentMonthCreditNotes = creditNotes
        .where((c) => c.date.month == now.month && c.date.year == now.year)
        .toList();
    final currentMonthDebitNotes = debitNotes
        .where((d) => d.date.month == now.month && d.date.year == now.year)
        .toList();

    final outputGst = currentMonthInvoices.fold(
      0.0,
      (sum, i) => sum + (isVat ? i.totalVat : i.totalCgst + i.totalSgst + i.totalIgst),
    );
    final inputGst = currentMonthPurchases.fold(
      0.0,
      (sum, p) => sum + (isVat ? p.totalVat : p.totalCgst + p.totalSgst + p.totalIgst),
    );
    final creditNoteGst = currentMonthCreditNotes.fold(
      0.0,
      (sum, c) => sum + (isVat ? c.totalVat : c.totalCgst + c.totalSgst + (c.totalIgst ?? 0)),
    );
    final debitNoteGst = currentMonthDebitNotes.fold(
      0.0,
      (sum, d) => sum + (isVat ? d.totalVat : d.totalCgst + d.totalSgst + (d.totalIgst ?? 0)),
    );

    final netOutputGst = outputGst - creditNoteGst;
    final netInputGst = inputGst - debitNoteGst;
    final netGstPayable = netOutputGst - netInputGst;

    // All-time totals
    final totalOutputGst = invoices.fold(
      0.0,
      (sum, i) => sum + (isVat ? i.totalVat : i.totalCgst + i.totalSgst + i.totalIgst),
    );
    final totalInputGst = purchases.fold(
      0.0,
      (sum, p) => sum + (isVat ? p.totalVat : p.totalCgst + p.totalSgst + p.totalIgst),
    );
    final totalNetPayable = totalOutputGst - totalInputGst;

    return Scaffold(
      appBar: AppBar(
        title: Text(isVat ? l10n.vatSummaryReport : l10n.gstSummaryReport),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month selector card
            Card(
              color: theme.colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isVat ? l10n.vatSummaryReport : l10n.gstr3bSummary,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_monthName(now.month)} ${now.year}',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onTertiaryContainer,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Output GST/VAT Section
            _buildSectionTitle(theme, isVat ? '${TaxLabels.regimeTax(l10n, isVat: isVat)} ${l10n.sales}' : l10n.outputGstSales),
            const SizedBox(height: 8),
            _buildGstRow(
              context,
              l10n.taxableValueLabel,
              currentMonthInvoices.fold(0.0, (sum, i) => sum + i.subTotal),
              countryCode: company?.countryCode,
            ),
            if (isVat)
              _buildGstRow(
                context,
                TaxLabels.component(l10n, 'VAT'),
                currentMonthInvoices.fold(0.0, (sum, i) => sum + i.totalVat),
                countryCode: company?.countryCode,
              )
            else ...[
              _buildGstRow(
                context,
                TaxLabels.component(l10n, 'CGST'),
                currentMonthInvoices.fold(0.0, (sum, i) => sum + i.totalCgst),
                countryCode: company?.countryCode,
              ),
              _buildGstRow(
                context,
                TaxLabels.component(l10n, 'SGST'),
                currentMonthInvoices.fold(0.0, (sum, i) => sum + i.totalSgst),
                countryCode: company?.countryCode,
              ),
              _buildGstRow(
                context,
                TaxLabels.component(l10n, 'IGST'),
                currentMonthInvoices.fold(0.0, (sum, i) => sum + i.totalIgst),
                countryCode: company?.countryCode,
              ),
            ],
            if (creditNoteGst > 0)
              _buildGstRow(
                context,
                l10n.creditNoteGstLine,
                creditNoteGst,
                isNegative: true,
                countryCode: company?.countryCode,
              ),
            const Divider(),
            _buildGstRowBold(
              theme,
              isVat ? l10n.netOutputGst.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat)) : l10n.netOutputGst,
              netOutputGst,
              countryCode: company?.countryCode,
            ),

            const SizedBox(height: 20),

            // Input GST/VAT Section
            _buildSectionTitle(theme, isVat ? '${TaxLabels.regimeTax(l10n, isVat: isVat)} ${l10n.purchases}' : l10n.inputGstPurchases),
            const SizedBox(height: 8),
            _buildGstRow(
              context,
              l10n.taxableValueLabel,
              currentMonthPurchases.fold(0.0, (sum, p) => sum + p.subTotal),
              countryCode: company?.countryCode,
            ),
            if (isVat)
              _buildGstRow(
                context,
                TaxLabels.component(l10n, 'VAT'),
                currentMonthPurchases.fold(0.0, (sum, p) => sum + p.totalVat),
                countryCode: company?.countryCode,
              )
            else ...[
              _buildGstRow(
                context,
                TaxLabels.component(l10n, 'CGST'),
                currentMonthPurchases.fold(0.0, (sum, p) => sum + p.totalCgst),
                countryCode: company?.countryCode,
              ),
              _buildGstRow(
                context,
                TaxLabels.component(l10n, 'SGST'),
                currentMonthPurchases.fold(0.0, (sum, p) => sum + p.totalSgst),
                countryCode: company?.countryCode,
              ),
              _buildGstRow(
                context,
                TaxLabels.component(l10n, 'IGST'),
                currentMonthPurchases.fold(0.0, (sum, p) => sum + p.totalIgst),
                countryCode: company?.countryCode,
              ),
            ],
            if (debitNoteGst > 0)
              _buildGstRow(
                context,
                l10n.debitNoteGstLine,
                debitNoteGst,
                isNegative: true,
                countryCode: company?.countryCode,
              ),
            const Divider(),
            _buildGstRowBold(
              theme,
              isVat ? l10n.netInputGst.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat)) : l10n.netInputGst,
              netInputGst,
              countryCode: company?.countryCode,
            ),

            const SizedBox(height: 20),

            // Net Payable
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: netGstPayable >= 0
                    ? AppColors.danger.withValues(alpha: 0.1)
                    : AppColors.success.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(
                  color: netGstPayable >= 0
                      ? AppColors.danger.withValues(alpha: 0.3)
                      : AppColors.success.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    netGstPayable >= 0
                        ? l10n.gstPayableLabel.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat)).toUpperCase()
                        : l10n.gstRefund.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat)).toUpperCase(),
                    style: theme.textTheme.bodySmall!.copyWith(
                      fontWeight: FontWeight.w600,
                      color: netGstPayable >= 0
                          ? AppColors.danger
                          : AppColors.success,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    CurrencyFormatter.format(netGstPayable.abs(), countryCode: company?.countryCode),
                    style: theme.textTheme.headlineSmall!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: netGstPayable >= 0
                          ? AppColors.danger
                          : AppColors.success,
                    ),
                  ),
                  Text(
                    isVat ? l10n.outputGstMinusInputGst.replaceAll('GST', TaxLabels.regimeTax(l10n, isVat: isVat)) : l10n.outputGstMinusInputGst,
                    style: theme.textTheme.labelSmall!.copyWith(
                      color: netGstPayable >= 0
                          ? AppColors.danger.withValues(alpha: 0.7)
                          : AppColors.success.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // All-time summary
            _buildSectionTitle(theme, l10n.allTimeSummary),
            const SizedBox(height: 8),
            _buildGstRow(
              context,
              isVat ? l10n.totalOutputGst.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat)) : l10n.totalOutputGst,
              totalOutputGst,
              countryCode: company?.countryCode,
            ),
            _buildGstRow(
              context,
              isVat ? l10n.totalInputGst.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat)) : l10n.totalInputGst,
              totalInputGst,
              countryCode: company?.countryCode,
            ),
            const Divider(),
            _buildGstRowBold(
              theme,
              isVat ? l10n.netGstTillDate.replaceFirst('GST', TaxLabels.regimeTax(l10n, isVat: isVat)) : l10n.netGstTillDate,
              totalNetPayable,
              countryCode: company?.countryCode,
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(ThemeData theme, String title) {
    return Text(
      title,
      style: theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.primary,
      ),
    );
  }

  Widget _buildGstRow(
    BuildContext context,
    String label,
    double value, {
    bool isNegative = false,
    String? countryCode,
  }) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall!),
          Text(
            '${isNegative ? '-' : ''}${CurrencyFormatter.format(value, countryCode: countryCode)}',
            style: theme.textTheme.bodySmall!.copyWith(
              fontWeight: FontWeight.w600,
              color: isNegative ? AppColors.success : context.cText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGstRowBold(
    ThemeData theme,
    String label,
    double value, {
    String? countryCode,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            CurrencyFormatter.format(value, countryCode: countryCode),
            style: theme.textTheme.titleSmall!.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[month];
  }
}
