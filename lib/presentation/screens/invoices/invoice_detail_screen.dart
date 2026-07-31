import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/theme_extensions.dart';
import '../../../core/constants/app_radius.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/pdf_generator.dart';
import '../../../core/utils/tax_label_helper.dart';
import '../../../core/country/country_registry.dart';
import '../../../core/country/tax_regime.dart';
import '../../../data/enums/gst_type.dart';
import '../../../data/models/customer_model.dart';
import '../../../data/models/invoice_model.dart';
import '../../../domain/providers/company_provider.dart';
import '../../../domain/providers/customer_provider.dart';
import '../../../domain/providers/invoice_provider.dart';
import '../../../domain/services/share_service.dart';
import '../../screens/printer/bluetooth_printer_screen.dart';
import '../invoices/eway_bill_screen.dart';
import '../../widgets/pin_dialog.dart';
import '../../../generated/app_localizations.dart';
import '../../../domain/providers/bill_language_provider.dart';

class InvoiceDetailScreen extends ConsumerWidget {
  final InvoiceModel invoice;

  const InvoiceDetailScreen({super.key, required this.invoice});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;
    final isVat = invoice.taxRegime == TaxRegime.vat;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(invoice.invoiceNumber),
            if (invoice.isLocked) ...[
              const SizedBox(width: AppSpacing.sm),
              const Icon(Icons.lock_rounded, size: 16, color: AppColors.success),
            ],
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_rounded),
            onPressed: () => _showShareOptions(context, ref),
          ),
          PopupMenuButton<String>(
            onSelected: (value) => _handleMenuAction(value, context, ref),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'print', child: Text(l10n.printInvoice)),
              PopupMenuItem(value: 'pdf', child: Text(l10n.sharePdf)),
              if (company?.countryCode == 'IN')
                PopupMenuItem(value: 'eway', child: Text(l10n.ewayBillEinvoice)),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    const Icon(Icons.delete_rounded, color: AppColors.danger, size: 20),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.delete,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: AppColors.danger,
                      ),
                    ),
                    if (invoice.isLocked) ...[
                      const SizedBox(width: AppSpacing.xs),
                      const Icon(
                        Icons.lock_rounded,
                        size: 14,
                        color: AppColors.warning,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Card
            _buildStatusCard(theme, isDark, l10n, ref: ref),
            const SizedBox(height: AppSpacing.lg),

            // Lock / Tamper Warning
            if (invoice.isLocked)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.success.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(
                    color: AppColors.success.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_rounded, color: AppColors.success, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      l10n.thisInvoiceIsLocked,
                      style: theme.textTheme.bodySmall!.copyWith(
                        fontWeight: FontWeight.w500,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
            Consumer(
              builder: (context, ref, _) {
                final isTampered = !ref
                    .read(invoiceProvider.notifier)
                    .verifyInvoiceHash(invoice);
                if (!isTampered) return const SizedBox.shrink();
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  margin: const EdgeInsets.only(bottom: AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                      color: AppColors.danger.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_rounded,
                        color: AppColors.danger,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.tamperedInvoiceWarning,
                          style: theme.textTheme.bodySmall!.copyWith(
                            fontWeight: FontWeight.w500,
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),

            // Company Logo + Name Header
            if (company?.logoPath != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      image: DecorationImage(
                        image: FileImage(File(company!.logoPath!)),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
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
                  if (invoice.isGstInvoice)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.15,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                      ),
                      child: Text(
                        l10n.taxInvoice,
                        style: theme.textTheme.labelSmall!.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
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
                trailing: invoice.isGstInvoice
                    ? Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary.withValues(
                            alpha: 0.15,
                          ),
                          borderRadius: BorderRadius.circular(AppRadius.lg),
                        ),
                        child: Text(
                          l10n.taxInvoice,
                          style: theme.textTheme.labelSmall!.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      )
                    : null,
              ),
            const SizedBox(height: AppSpacing.md),
            _buildInfoCard(
              theme: theme,
              isDark: isDark,
              title: l10n.billTo,
              name: invoice.customerName,
              subtitle: invoice.customerGstin != null
                  ? '${countryConfig.taxRegistrationLabel}: ${invoice.customerGstin}'
                  : null,
            ),

            const SizedBox(height: AppSpacing.lg),

            // Invoice Details
            _buildDetailRow(
              theme,
              l10n.invoiceDate,
              DateFormatter.dayMonthYear(invoice.date),
            ),
            if (invoice.dueDate != null)
              _buildDetailRow(
                theme,
                l10n.dueDateLabel,
                DateFormatter.dayMonthYear(invoice.dueDate!),
                isOverdue: invoice.isOverdue,
              ),
            if (invoice.poNumber != null)
              _buildDetailRow(theme, l10n.poNumber, invoice.poNumber!),

            const SizedBox(height: AppSpacing.xl),
            const Divider(),
            const SizedBox(height: AppSpacing.md),

            // Items
            Text(
              l10n.items,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ...invoice.items.map((item) => _buildItemRow(theme, item, l10n, isVat: isVat, ref: ref)),

            const SizedBox(height: AppSpacing.lg),
            const Divider(),
            const SizedBox(height: AppSpacing.md),

            // Totals
            _buildTotalRow(context, ref, l10n.subTotal, invoice.subTotal),
            if (invoice.taxRegime == TaxRegime.vat && invoice.totalVat > 0)
              _buildTotalRow(context, ref, TaxLabels.component(l10n, 'VAT'), invoice.totalVat)
            else if (invoice.isGstInvoice) ...[
              if (invoice.gstType == GstType.igst.name)
                _buildTotalRow(context, ref, TaxLabels.component(l10n, 'IGST'), invoice.totalIgst)
              else ...[
                _buildTotalRow(context, ref, TaxLabels.component(l10n, 'CGST'), invoice.totalCgst),
                _buildTotalRow(context, ref, TaxLabels.component(l10n, 'SGST'), invoice.totalSgst),
              ],
            ],
            if (invoice.discount > 0)
              _buildTotalRow(
                context,
                ref,
                l10n.discount,
                -invoice.discount,
                isDiscount: true,
              ),
            if (invoice.roundOff != 0)
              _buildTotalRow(context, ref, l10n.roundOff, invoice.roundOff),
            const Divider(),
            _buildTotalRow(
              context,
              ref,
              l10n.totalLabel,
              invoice.totalAmount,
              isBold: true,
            ),
            if (invoice.amountPaid > 0) ...[
              _buildTotalRow(context, ref, l10n.amountPaid, invoice.amountPaid),
              _buildTotalRow(
                context,
                ref,
                l10n.balanceDue,
                invoice.remainingAmount,
                isBold: true,
                isDanger: true,
              ),
            ],

            const SizedBox(height: AppSpacing.xxl),

            // UPI Payment QR
            if (company?.upiId != null && invoice.paymentStatus != 'Paid') ...[
              Center(
                child: Column(
                  children: [
                    Text(
                      l10n.scanToPay,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(AppRadius.lg),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: QrImageView(
                        data: _buildUpiUrl(
                          upiId: company!.upiId!,
                          name: company.name,
                          amount: invoice.remainingAmount,
                          note: 'Invoice ${invoice.invoiceNumber}',
                          currencyCode: company.currencyCode ?? 'INR',
                        ),
                        version: QrVersions.auto,
                        size: 180,
                        backgroundColor: theme.colorScheme.surface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(company.upiId!, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // Notes
            if (invoice.notes != null && invoice.notes!.isNotEmpty) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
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
                      l10n.notes,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(invoice.notes!, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
            ],

            // Action Buttons
            if (invoice.paymentStatus != 'Paid') ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showPaymentDialog(context, ref),
                  icon: const Icon(Icons.payments_rounded),
                  label: Text(
                    '${l10n.receivePayment} - ${CurrencyFormatter.format(invoice.remainingAmount, countryCode: company?.countryCode)}',
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showPrintOptions(context, ref),
                    icon: const Icon(Icons.print_rounded),
                    label: Text(l10n.printLabel),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showShareOptions(context, ref),
                    icon: const Icon(Icons.share_rounded),
                    label: Text(l10n.shareLabel),
                  ),
                ),
              ],
            ),
            // Terms & Conditions
            if (company?.termsText != null &&
                company!.termsText!.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.termsConditions,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(company.termsText!, style: theme.textTheme.bodySmall),
              const SizedBox(height: AppSpacing.lg),
            ],

            // Social Media QR Codes
            ..._buildSocialSection(context, company),

            const SizedBox(height: AppSpacing.xxl),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSocialSection(BuildContext context, dynamic company) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final socialLinks = <(String, String, Color, IconData)>[
      if (company?.whatsappLink != null && company!.whatsappLink!.isNotEmpty)
        (
          'WhatsApp',
          company.whatsappLink!,
          const Color(0xFF25D366),
          Icons.chat_rounded,
        ),
      if (company?.instagramLink != null && company!.instagramLink!.isNotEmpty)
        (
          'Instagram',
          company.instagramLink!,
          const Color(0xFFE4405F),
          Icons.camera_alt_rounded,
        ),
      if (company?.facebookLink != null && company!.facebookLink!.isNotEmpty)
        (
          'Facebook',
          company.facebookLink!,
          const Color(0xFF1877F2),
          Icons.facebook,
        ),
      if (company?.youtubeLink != null && company!.youtubeLink!.isNotEmpty)
        (
          'YouTube',
          company.youtubeLink!,
          const Color(0xFFFF0000),
          Icons.play_circle_fill,
        ),
    ];
    if (socialLinks.isEmpty) return [];
    return [
      const Divider(),
      const SizedBox(height: AppSpacing.md),
      Center(
        child: Text(
          l10n.connectWithUs,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      Wrap(
        spacing: 16,
        runSpacing: 16,
        alignment: WrapAlignment.center,
        children: socialLinks
            .map(
              (s) => _buildSocialQrCard(
                theme: theme,
                label: s.$1,
                url: s.$2,
                iconColor: s.$3,
                icon: s.$4,
              ),
            )
            .toList(),
      ),
      const SizedBox(height: AppSpacing.lg),
    ];
  }

  Widget _buildSocialQrCard({
    required ThemeData theme,
    required String label,
    required String url,
    required Color iconColor,
    required IconData icon,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: iconColor.withValues(alpha: 0.3)),
          ),
          child: QrImageView(
            data: url,
            version: QrVersions.auto,
            size: 120,
            backgroundColor: theme.colorScheme.surface,
            eyeStyle: QrEyeStyle(eyeShape: QrEyeShape.square, color: iconColor),
            dataModuleStyle: QrDataModuleStyle(
              dataModuleShape: QrDataModuleShape.square,
              color: theme.brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.black87,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 16),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: theme.textTheme.bodySmall!.copyWith(
                fontWeight: FontWeight.w600,
                color: iconColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusCard(
    ThemeData theme,
    bool isDark,
    AppLocalizations l10n, {
    required WidgetRef ref,
  }) {
    Color statusColor;
    IconData statusIcon;
    String statusText;

    switch (invoice.paymentStatus) {
      case 'Paid':
        statusColor = AppColors.success;
        statusIcon = Icons.check_circle_rounded;
        statusText = l10n.paid.toUpperCase();
        break;
      case 'Partial':
        statusColor = AppColors.warning;
        statusIcon = Icons.timelapse_rounded;
        statusText = l10n.partiallyPaid.toUpperCase();
        break;
      default:
        statusColor = invoice.isOverdue ? AppColors.danger : AppColors.info;
        statusIcon = invoice.isOverdue ? Icons.warning_rounded : Icons.pending_rounded;
        statusText = invoice.isOverdue
            ? l10n.overdue.toUpperCase()
            : l10n.unpaid.toUpperCase();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: isDark ? 0.12 : 0.08),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(
          color: statusColor.withValues(alpha: isDark ? 0.35 : 0.25),
        ),
      ),
      child: Row(
        children: [
          Icon(statusIcon, color: statusColor, size: 28),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusText,
                  style: theme.textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: statusColor,
                  ),
                ),
                if (invoice.paymentStatus != 'Paid')
                  Text(
                    '${l10n.balance}: ${CurrencyFormatter.format(invoice.remainingAmount, countryCode: ref.read(companyProvider)?.countryCode)}',
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: statusColor.withValues(alpha: isDark ? 0.9 : 0.8),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.format(invoice.totalAmount, countryCode: ref.read(companyProvider)?.countryCode),
            style: theme.textTheme.headlineSmall!.copyWith(
              fontWeight: FontWeight.bold,
              color: statusColor,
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
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          Expanded(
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
                const SizedBox(height: AppSpacing.xs),
                Text(
                  name,
                  style: theme.textTheme.titleSmall!.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(subtitle, style: theme.textTheme.bodySmall!),
                ],
              ],
            ),
          ),
          if (trailing != null) trailing,
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    ThemeData theme,
    String label,
    String value, {
    bool isOverdue = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodySmall!),
          Text(
            value,
            style: theme.textTheme.bodySmall!.copyWith(
              fontWeight: FontWeight.w500,
              color: isOverdue
                  ? AppColors.danger
                  : theme.textTheme.bodyLarge?.color,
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
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(AppRadius.md),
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
    BuildContext context,
    WidgetRef ref,
    String label,
    double value, {
    bool isBold = false,
    bool isDiscount = false,
    bool isDanger = false,
    Color? textColor,
  }) {
    final theme = Theme.of(context);
    final effectiveTextColor =
        textColor ?? (isDanger ? AppColors.danger : context.cTextSecondary);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: theme.textTheme.bodyMedium!.copyWith(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: effectiveTextColor,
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
                  : context.cText,
            ),
          ),
        ],
      ),
    );
  }

  String _buildUpiUrl({
    required String upiId,
    required String name,
    required double amount,
    required String note,
    required String currencyCode,
  }) {
    return 'upi://pay?pa=${Uri.encodeComponent(upiId)}'
        '&pn=${Uri.encodeComponent(name)}'
        '&am=${amount.toStringAsFixed(2)}'
        '&cu=$currencyCode'
        '&tn=${Uri.encodeComponent(note)}';
  }

  void _showPaymentDialog(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final company = ref.watch(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final controller = TextEditingController(
      text: invoice.remainingAmount.toStringAsFixed(2),
    );

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.receivePayment),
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
                    .read(invoiceProvider.notifier)
                    .markAsPaid(invoice.id, amount);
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
            child: Text(l10n.receive),
          ),
        ],
      ),
    );
  }

  void _showShareOptions(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final company = ref.read(companyProvider);
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final customers = ref.read(customerProvider);
    final customer = customers.cast<CustomerModel?>().firstWhere(
      (c) => c?.id == invoice.customerId,
      orElse: () => null,
    );
    final customerPhone = customer?.phone;

    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.shareInvoice,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(
                Icons.picture_as_pdf_rounded,
                color: AppColors.danger,
              ),
              title: Text(l10n.shareAsPdf),
              onTap: () async {
                Navigator.pop(context);
                if (company != null) {
                  await PdfGenerator.sharePdf(
                    invoice,
                    company,
                    billLocalizations(ref),
                  );
                }
              },
            ),
            if (customerPhone != null && company?.upiId != null)
              ListTile(
                leading: const Icon(Icons.chat_rounded, color: AppColors.success),
                title: Text(l10n.shareViaWhatsapp),
                onTap: () async {
                  Navigator.pop(context);
                  try {
                    await ShareService.shareInvoiceViaWhatsApp(
                      customerName: invoice.customerName,
                      customerPhone: customerPhone,
                      invoiceNumber: invoice.invoiceNumber,
                      totalAmount: invoice.totalAmount,
                      remainingAmount: invoice.remainingAmount,
                      upiUrl: company?.upiId != null
                          ? _buildUpiUrl(
                              upiId: company!.upiId!,
                              name: company.name,
                              amount: invoice.remainingAmount,
                              note: 'Invoice ${invoice.invoiceNumber}',
                              currencyCode: company.currencyCode ?? 'INR',
                            )
                          : null,
                      companyName: company?.name ?? 'My Business',
                      currencySymbol: countryConfig.currencySymbol,
                      countryCode: company?.countryCode ?? 'IN',
                    );
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.couldNotOpenWhatsapp(e.toString()),
                          ),
                        ),
                      );
                    }
                  }
                },
              ),
            ListTile(
              leading: const Icon(Icons.share_rounded),
              title: Text(l10n.shareAsText),
              onTap: () async {
                Navigator.pop(context);
                await ShareService.shareInvoiceText(
                  customerName: invoice.customerName,
                  customerPhone: customerPhone ?? '',
                  invoiceNumber: invoice.invoiceNumber,
                  totalAmount: invoice.totalAmount,
                  remainingAmount: invoice.remainingAmount,
                  upiUrl: company?.upiId != null
                      ? _buildUpiUrl(
                          upiId: company!.upiId!,
                          name: company.name,
                          amount: invoice.remainingAmount,
                          note: 'Invoice ${invoice.invoiceNumber}',
                          currencyCode: company.currencyCode ?? 'INR',
                        )
                      : null,
                  companyName: company?.name ?? 'My Business',
                  currencySymbol: countryConfig.currencySymbol,
                  countryCode: company?.countryCode ?? 'IN',
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _printInvoice(WidgetRef ref) async {
    final company = ref.read(companyProvider);
    if (company != null) {
      await PdfGenerator.printInvoice(invoice, company, billLocalizations(ref));
    }
  }

  void _showPrintOptions(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final company = ref.read(companyProvider);
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.printInvoice,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.print_rounded, color: AppColors.primary),
              title: Text(l10n.printPdfA4),
              subtitle: Text(l10n.standardPrinter),
              onTap: () {
                Navigator.pop(context);
                _printInvoice(ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.bluetooth_rounded, color: AppColors.secondary),
              title: Text(l10n.thermalPrinterSize),
              subtitle: Text(l10n.thermalPrinterDesc),
              onTap: () {
                Navigator.pop(context);
                if (company != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BluetoothPrinterScreen(
                        invoice: invoice,
                        company: company,
                      ),
                    ),
                  );
                }
              },
            ),
          ],
        ),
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
          await PdfGenerator.printInvoice(
            invoice,
            company,
            billLocalizations(ref),
          );
        break;
      case 'pdf':
        if (company != null)
          await PdfGenerator.sharePdf(invoice, company, billLocalizations(ref));
        break;
      case 'eway':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => EwayBillScreen(invoice: invoice)),
        );
        break;
      case 'delete':
        _showDeleteDialog(context, ref);
        break;
    }
  }

  void _showDeleteDialog(BuildContext context, WidgetRef ref) async {
    final verified = await PinDialog.verify(
      context,
      subtitle: 'Authentication required to delete ${invoice.invoiceNumber}',
    );
    if (!verified) return;

    if (!context.mounted) return;

    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(l10n.deleteInvoiceTitle),
        content: Text(l10n.deleteInvoiceConfirm(invoice.invoiceNumber)),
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
              ref.read(invoiceProvider.notifier).deleteInvoice(invoice.id);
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
