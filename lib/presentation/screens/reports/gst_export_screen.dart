import 'package:flutter/material.dart';
import '../../../core/constants/app_radius.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/gst_excel_exporter.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/providers/purchase_provider.dart';
import '../../../generated/app_localizations.dart';

class GstExportScreen extends ConsumerStatefulWidget {
  const GstExportScreen({super.key});

  @override
  ConsumerState<GstExportScreen> createState() => _GstExportScreenState();
}

class _GstExportScreenState extends ConsumerState<GstExportScreen> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;
  bool _isExporting = false;

  final List<int> _years = List.generate(5, (i) => DateTime.now().year - i);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final isVat = (company?.taxRegime ?? countryConfig.defaultTaxRegime) == TaxRegime.vat;
    final invoices = ref.watch(invoiceProvider);
    final purchases = ref.watch(purchaseProvider);

    final filteredInvoices = invoices
        .where(
          (i) =>
              i.date.year == _selectedYear &&
              i.date.month == _selectedMonth &&
              i.isGstInvoice,
        )
        .toList();

    final filteredPurchases = purchases
        .where(
          (p) =>
              p.date.year == _selectedYear &&
              p.date.month == _selectedMonth &&
              p.isGstInvoice,
        )
        .toList();

    final totalSalesTaxable = filteredInvoices.fold(
      0.0,
      (s, i) => s + i.subTotal,
    );
    final totalSalesGst = filteredInvoices.fold(
      0.0,
      (s, i) => s + (isVat ? i.totalVat : i.totalCgst + i.totalSgst + i.totalIgst),
    );
    final totalPurchaseTaxable = filteredPurchases.fold(
      0.0,
      (s, p) => s + p.subTotal,
    );
    final totalPurchaseGst = filteredPurchases.fold(
      0.0,
      (s, p) => s + (isVat ? p.totalVat : p.totalCgst + p.totalSgst + p.totalIgst),
    );

    return Scaffold(
      appBar: AppBar(title: Text(isVat ? '${TaxLabels.regimeTax(l10n, isVat: isVat)} ${l10n.export}' : l10n.gstExport)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Period Selector
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.3,
                ),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.selectPeriod,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _selectedMonth,
                          decoration: InputDecoration(
                            labelText: l10n.month,
                            border: const OutlineInputBorder(),
                          ),
                          items: List.generate(12, (i) => i + 1).map((m) {
                            return DropdownMenuItem(
                              value: m,
                              child: Text(_monthName(m)),
                            );
                          }).toList(),
                          onChanged: (v) => setState(() => _selectedMonth = v!),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _selectedYear,
                          decoration: InputDecoration(
                            labelText: l10n.year,
                            border: const OutlineInputBorder(),
                          ),
                          items: _years.map((y) {
                            return DropdownMenuItem(
                              value: y,
                              child: Text(y.toString()),
                            );
                          }).toList(),
                          onChanged: (v) => setState(() => _selectedYear = v!),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Summary Cards
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    l10n.salesInvoices,
                    '${filteredInvoices.length}',
                    Icons.receipt_rounded,
                    AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    l10n.purchaseBills,
                    '${filteredPurchases.length}',
                    Icons.shopping_cart_rounded,
                    Colors.deepOrange,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // GST Summary
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${isVat ? '${TaxLabels.regimeTax(l10n, isVat: isVat)} ${l10n.gstSummary}' : l10n.gstSummary} for ${_monthName(_selectedMonth)} $_selectedYear',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildGstRow(l10n.outputTaxableValue, totalSalesTaxable),
                  _buildGstRow(
                    isVat ? 'Output ${TaxLabels.regimeTax(l10n, isVat: isVat)}' : l10n.outputCgstSgst,
                    totalSalesGst,
                  ),
                  const Divider(height: 16),
                  _buildGstRow(l10n.inputTaxableValue, totalPurchaseTaxable),
                  _buildGstRow(
                    isVat ? 'Input ${TaxLabels.regimeTax(l10n, isVat: isVat)}' : l10n.inputCgstSgst,
                    totalPurchaseGst,
                  ),
                  const Divider(height: 16),
                  _buildGstRow(
                    isVat ? '${TaxLabels.regimeTax(l10n, isVat: isVat)} ${l10n.payable}' : l10n.netGstPayable,
                    totalSalesGst - totalPurchaseGst,
                    isBold: true,
                    color: (totalSalesGst - totalPurchaseGst) >= 0
                        ? AppColors.danger
                        : AppColors.success,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Export Buttons
            if (!isVat) ...[
              Text(
                l10n.exportReturns,
                style: Theme.of(
                  context,
                ).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildExportButton(
                context,
                'Export GSTR-1',
                'Invoice-wise outward supply details',
                Icons.file_download_rounded,
                AppColors.primary,
                () => _exportGstr1(),
              ),
              const SizedBox(height: 12),
              _buildExportButton(
                context,
                'Export GSTR-3B Summary',
                'Monthly summary return',
                Icons.summarize_rounded,
                Colors.purple,
                () => _exportGstr3b(),
              ),
            ] else ...[
              Text(
                '${TaxLabels.regimeTax(l10n, isVat: isVat)} ${l10n.export}',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge!.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                'Official ${TaxLabels.regimeTax(l10n, isVat: isVat)} return export is not yet supported for your country.',
                style: theme.textTheme.bodySmall,
              ),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: color.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGstRow(
    String label,
    double value, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            CurrencyFormatter.format(value, countryCode: ref.read(companyProvider)?.countryCode),
            style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExportButton(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: InkWell(
        onTap: _isExporting ? null : onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _isExporting
                    ? SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: color,
                        ),
                      )
                    : Icon(icon, color: color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall!,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: color.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _exportGstr1() async {
    setState(() => _isExporting = true);
    try {
      final company = ref.read(companyProvider);
      final invoices = ref.read(invoiceProvider);
      await GstExcelExporter.exportGstr1(
        invoices: invoices,
        companyName: company?.name ?? 'My Business',
        companyGstin: company?.gstin,
        year: _selectedYear,
        month: _selectedMonth,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _exportGstr3b() async {
    setState(() => _isExporting = true);
    try {
      final company = ref.read(companyProvider);
      final invoices = ref.read(invoiceProvider);
      final purchases = ref.read(purchaseProvider);
      await GstExcelExporter.exportGstr3b(
        salesInvoices: invoices,
        purchaseInvoices: purchases,
        companyName: company?.name ?? 'My Business',
        companyGstin: company?.gstin,
        year: _selectedYear,
        month: _selectedMonth,
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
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
