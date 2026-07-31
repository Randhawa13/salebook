import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import '../../generated/app_localizations.dart';
import '../../core/country/country_registry.dart';
import '../../core/country/tax_regime.dart';
import '../../data/enums/gst_type.dart';
import '../../data/models/company_model.dart';
import '../../data/models/invoice_model.dart';
import '../../data/models/invoice_style.dart';
import '../../data/models/purchase_invoice_model.dart';
import 'currency_formatter.dart';
import 'date_formatter.dart';
import 'tax_label_helper.dart';

class PdfGenerator {
  PdfGenerator._();

  static Future<void> printInvoice(InvoiceModel invoice, CompanyModel company, AppLocalizations l) async {
    final pdf = await _buildPdf(invoice, company, l);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> sharePdf(InvoiceModel invoice, CompanyModel company, AppLocalizations l) async {
    final pdf = await _buildPdf(invoice, company, l);
    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Invoice ${invoice.invoiceNumber} from ${company.name}',
    );
  }

  /// Renders a purchase bill using the same styles as invoices. The purchase is
  /// mapped to a synthetic [InvoiceModel] so all seven layouts can be reused;
  /// the document title is shown as "Purchase Bill" via [_docTitle].
  static Future<void> printPurchase(PurchaseInvoiceModel purchase, CompanyModel company, AppLocalizations l) async {
    final pdf = await _buildPurchasePdf(purchase, company, l);
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  static Future<void> sharePurchase(PurchaseInvoiceModel purchase, CompanyModel company, AppLocalizations l) async {
    final pdf = await _buildPurchasePdf(purchase, company, l);
    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${purchase.invoiceNumber}.pdf');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Purchase ${purchase.invoiceNumber} from ${company.name}',
    );
  }

  static Future<pw.Document> _buildPurchasePdf(PurchaseInvoiceModel p, CompanyModel company, AppLocalizations l) async {
    final synthetic = InvoiceModel(
      id: p.id,
      invoiceNumber: p.invoiceNumber,
      customerId: '',
      customerName: p.supplierName,
      customerGstin: p.supplierGstin,
      date: p.date,
      items: p.items,
      subTotal: p.subTotal,
      totalCgst: p.totalCgst,
      totalSgst: p.totalSgst,
      totalIgst: p.totalIgst,
      totalAmount: p.totalAmount,
      discount: p.discount,
      roundOff: p.roundOff,
      paymentStatus: p.paymentStatus,
      amountPaid: p.amountPaid,
      notes: p.notes,
      isGstInvoice: p.isGstInvoice,
      createdAt: p.createdAt,
      invoiceType: 'Purchase',
      gstType: p.gstType,
      totalVat: p.totalVat,
      countryCode: p.countryCode,
      currencyCode: p.currencyCode,
      taxRegimeCode: p.taxRegimeCode,
    );
    return _buildPdf(synthetic, company, l);
  }

  static Future<pw.Document> _buildPdf(InvoiceModel invoice, CompanyModel company, AppLocalizations l) async {
    final pdf = pw.Document();
    final fonts = await _loadFonts();
    final images = await _loadImages(company, invoice);

    final style = company.invoiceStyle ?? InvoiceStyle.classic;

    switch (style) {
      case InvoiceStyle.classic:
        pdf.addPage(_buildClassicPage(invoice, company, fonts, images, l));
        break;
      case InvoiceStyle.modern:
        pdf.addPage(_buildModernPage(invoice, company, fonts, images, l));
        break;
      case InvoiceStyle.minimal:
        pdf.addPage(_buildMinimalPage(invoice, company, fonts, images, l));
        break;
      case InvoiceStyle.professional:
        pdf.addPage(_buildProfessionalPage(invoice, company, fonts, images, l));
        break;
      case InvoiceStyle.elegant:
        pdf.addPage(_buildElegantPage(invoice, company, fonts, images, l));
        break;
      case InvoiceStyle.bold:
        pdf.addPage(_buildBoldPage(invoice, company, fonts, images, l));
        break;
      case InvoiceStyle.compact:
        pdf.addPage(_buildCompactPage(invoice, company, fonts, images, l));
        break;
    }

    return pdf;
  }

  static Future<_Fonts> _loadFonts() async {
    return _Fonts(
      regular: await PdfGoogleFonts.interRegular(),
      bold: await PdfGoogleFonts.interBold(),
      semiBold: await PdfGoogleFonts.interSemiBold(),
    );
  }

  static Future<_Images> _loadImages(CompanyModel company, InvoiceModel invoice) async {
    pw.ImageProvider? logo;
    if (company.logoPath != null && company.logoPath!.isNotEmpty) {
      try {
        final file = File(company.logoPath!);
        if (await file.exists()) {
          logo = pw.MemoryImage(await file.readAsBytes());
        }
      } catch (_) {}
    }

    Uint8List? upiQr;
    if (company.upiId != null && company.upiId!.isNotEmpty) {
      upiQr = await _generateQrImage(_buildUpiUrl(
        upiId: company.upiId!,
        name: company.name,
        amount: invoice.remainingAmount,
        note: 'Invoice ${invoice.invoiceNumber}',
        currencyCode: company.currencyCode,
      ));
    }

    Uint8List? waQr;
    if (company.whatsappLink != null && company.whatsappLink!.isNotEmpty) {
      waQr = await _generateQrImage(company.whatsappLink!);
    }
    Uint8List? igQr;
    if (company.instagramLink != null && company.instagramLink!.isNotEmpty) {
      igQr = await _generateQrImage(company.instagramLink!);
    }
    Uint8List? fbQr;
    if (company.facebookLink != null && company.facebookLink!.isNotEmpty) {
      fbQr = await _generateQrImage(company.facebookLink!);
    }
    Uint8List? ytQr;
    if (company.youtubeLink != null && company.youtubeLink!.isNotEmpty) {
      ytQr = await _generateQrImage(company.youtubeLink!);
    }

    return _Images(logo: logo, upiQr: upiQr, waQr: waQr, igQr: igQr, fbQr: fbQr, ytQr: ytQr);
  }

  // ============================================================================
  // STYLE 1: CLASSIC  (BLUE THEME)
  // ============================================================================

  static pw.Page _buildClassicPage(InvoiceModel inv, CompanyModel c, _Fonts f, _Images img, AppLocalizations l) {
    final countryConfig = CountryRegistry.getConfig(c.countryCode);
    final isVat = inv.taxRegime == TaxRegime.vat;
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header Row
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (img.logo != null)
                  pw.Container(
                    width: 56, height: 56, margin: const pw.EdgeInsets.only(right: 12),
                    child: pw.ClipRRect(
                      horizontalRadius: 8, verticalRadius: 8,
                      child: pw.Image(img.logo!, fit: pw.BoxFit.cover),
                    ),
                  ),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(c.name.toUpperCase(), style: pw.TextStyle(font: f.bold, fontSize: 20, color: PdfColors.blue800)),
                      if (c.gstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${c.gstin}', style: pw.TextStyle(font: f.regular, fontSize: 10, color: PdfColors.grey700)),
                      if (c.address != null) pw.Text(c.address!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                      if (c.phone != null) pw.Text('${l.phone}: ${c.phone}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                      if (c.email != null) pw.Text('${l.email}: ${c.email}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                    ],
                  ),
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: pw.BoxDecoration(color: PdfColors.blue50, borderRadius: pw.BorderRadius.circular(6)),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(_docTitle(inv, l), style: pw.TextStyle(font: f.bold, fontSize: 14, color: PdfColors.blue800)),
                      pw.SizedBox(height: 6),
                      pw.Text('${l.invoiceNo}: ${inv.invoiceNumber}', style: pw.TextStyle(font: f.regular, fontSize: 10)),
                      pw.Text('${l.date}: ${DateFormatter.dayMonthYear(inv.date)}', style: pw.TextStyle(font: f.regular, fontSize: 10)),
                      if (inv.dueDate != null)
                        pw.Text('${l.dueDateLabel}: ${DateFormatter.dayMonthYear(inv.dueDate!)}', style: pw.TextStyle(font: f.regular, fontSize: 10, color: PdfColors.red)),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            pw.Divider(color: PdfColors.grey300, thickness: 0.5),
            pw.SizedBox(height: 16),
            // Bill To
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(l.billTo, style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: PdfColors.grey500)),
                      pw.SizedBox(height: 6),
                      pw.Text(inv.customerName, style: pw.TextStyle(font: f.bold, fontSize: 12)),
                      if (inv.customerGstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${inv.customerGstin}', style: pw.TextStyle(font: f.regular, fontSize: 9)),
                    ],
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 20),
            // Items Table
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
              columnWidths: {0: const pw.FlexColumnWidth(0.5), 1: const pw.FlexColumnWidth(3), 2: const pw.FlexColumnWidth(1), 3: const pw.FlexColumnWidth(1), 4: const pw.FlexColumnWidth(1.2), 5: const pw.FlexColumnWidth(1.2), 6: const pw.FlexColumnWidth(1.5)},
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                  children: [
                    _cellHeader('#', f.semiBold, PdfColors.blue800),
                    _cellHeader(l.itemDescription, f.semiBold, PdfColors.blue800),
                    _cellHeader(l.hsnCode, f.semiBold, PdfColors.blue800),
                    _cellHeader(l.quantityShort, f.semiBold, PdfColors.blue800),
                    _cellHeader(l.rate, f.semiBold, PdfColors.blue800),
                    _cellHeader('${TaxLabels.regimeTax(l, isVat: isVat)}%', f.semiBold, PdfColors.blue800),
                    _cellHeader(l.amount, f.semiBold, PdfColors.blue800),
                  ],
                ),
                ...inv.items.asMap().entries.map((entry) {
                  final i = entry.key; final item = entry.value;
                  return pw.TableRow(
                    children: [
                      _cellData('${i + 1}', f.regular, align: pw.Alignment.center),
                      _cellData(item.productName, f.regular),
                      _cellData(item.hsnCode ?? '-', f.regular, align: pw.Alignment.center),
                      _cellData('${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)}', f.regular, align: pw.Alignment.center),
                      _cellData(CurrencyFormatter.format(item.rate, countryCode: c.countryCode), f.regular, align: pw.Alignment.centerRight),
                      _cellData('${item.gstRate}%', f.regular, align: pw.Alignment.center),
                      _cellData(CurrencyFormatter.format(item.totalAmount, countryCode: c.countryCode), f.regular, align: pw.Alignment.centerRight),
                    ],
                  );
                }),
              ],
            ),
            pw.SizedBox(height: 16),
            // Totals
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (inv.notes != null && inv.notes!.isNotEmpty) ...[
                        pw.Text('${l.notes}:', style: pw.TextStyle(font: f.semiBold, fontSize: 10)),
                        pw.SizedBox(height: 4),
                        pw.Text(inv.notes!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                      ],
                      if (img.upiQr != null) ...[
                        pw.SizedBox(height: 16),
                        pw.Text('${l.scanToPayUpi}:', style: pw.TextStyle(font: f.semiBold, fontSize: 10)),
                        pw.SizedBox(height: 6),
                        pw.Image(pw.MemoryImage(img.upiQr!), width: 100, height: 100),
                      ],
                    ],
                  ),
                ),
                pw.SizedBox(width: 24),
                pw.Container(
                  width: 200,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _rowTotal(company: c, '${l.subTotal}:', inv.subTotal, f.regular, f.semiBold, color: PdfColors.grey700),
                      if (inv.taxRegime == TaxRegime.vat && inv.totalVat > 0)
                        _rowTotal(company: c, '${TaxLabels.component(l, 'VAT')}:', inv.totalVat, f.regular, f.semiBold, color: PdfColors.grey700)
                      else if (inv.isGstInvoice) ...[
                        if (inv.gstType == GstType.igst.name)
                          _rowTotal(company: c, '${TaxLabels.component(l, 'IGST')}:', inv.totalIgst, f.regular, f.semiBold, color: PdfColors.grey700)
                        else ...[
                          _rowTotal(company: c, '${TaxLabels.component(l, 'CGST')}:', inv.totalCgst, f.regular, f.semiBold, color: PdfColors.grey700),
                          _rowTotal(company: c, '${TaxLabels.component(l, 'SGST')}:', inv.totalSgst, f.regular, f.semiBold, color: PdfColors.grey700),
                        ],
                      ],
                      if (inv.discount > 0) _rowTotal(company: c, '${l.discount}:', -inv.discount, f.regular, f.semiBold, isDiscount: true),
                      if (inv.roundOff != 0) _rowTotal(company: c, '${l.roundOff}:', inv.roundOff, f.regular, f.semiBold, color: PdfColors.grey700),
                      pw.Divider(color: PdfColors.grey400),
                      _rowTotal(company: c, '${l.totalLabel}:', inv.totalAmount, f.regular, f.bold, isTotal: true, color: PdfColors.blue800),
                      if (inv.amountPaid > 0) ...[
                        pw.SizedBox(height: 4),
                        _rowTotal(company: c, '${l.amountPaid}:', inv.amountPaid, f.regular, f.semiBold, color: PdfColors.grey700),
                        _rowTotal(company: c, '${l.balance}:', inv.remainingAmount, f.regular, f.bold, isTotal: true, color: PdfColors.blue800),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            pw.Spacer(),
            pw.Divider(color: PdfColors.grey300),
            pw.SizedBox(height: 8),
            pw.Center(child: pw.Text(l.thankYouBusiness, style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: PdfColors.grey500))),
            if (c.termsText != null && c.termsText!.isNotEmpty) ...[
              pw.SizedBox(height: 8),
              pw.Text('${l.termsConditions}:', style: pw.TextStyle(font: f.semiBold, fontSize: 8, color: PdfColors.grey500)),
              pw.Text(c.termsText!, style: pw.TextStyle(font: f.regular, fontSize: 7, color: PdfColors.grey500)),
            ],
            ..._socialSection(img, f.semiBold, l),
          ],
        );
      },
    );
  }

  // ============================================================================
  // STYLE 2: MODERN  (GREEN / EMERALD THEME)
  // ============================================================================

  static pw.Page _buildModernPage(InvoiceModel inv, CompanyModel c, _Fonts f, _Images img, AppLocalizations l) {
    final countryConfig = CountryRegistry.getConfig(c.countryCode);
    final isVat = inv.taxRegime == TaxRegime.vat;
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(0),
      build: (pw.Context context) {
        return pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Left green accent bar
            pw.Container(width: 16, height: PdfPageFormat.a4.height, color: const PdfColor(0.0627451, 0.72549, 0.505882)),
            pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.all(32),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Header
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        if (img.logo != null)
                          pw.Container(
                            width: 64, height: 64, margin: const pw.EdgeInsets.only(right: 16),
                            child: pw.ClipRRect(
                              horizontalRadius: 12, verticalRadius: 12,
                              child: pw.Image(img.logo!, fit: pw.BoxFit.cover),
                            ),
                          ),
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(c.name, style: pw.TextStyle(font: f.bold, fontSize: 22, color: const PdfColor(0.0627451, 0.72549, 0.505882))),
                              if (c.gstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${c.gstin}', style: pw.TextStyle(font: f.regular, fontSize: 10, color: PdfColors.grey600)),
                              if (c.address != null) pw.Text(c.address!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                              if (c.phone != null) pw.Text(c.phone!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                            ],
                          ),
                        ),
                        pw.Container(
                          padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                          decoration: pw.BoxDecoration(
                            color: const PdfColor(0.819608, 0.980392, 0.898039),
                            borderRadius: pw.BorderRadius.circular(10),
                          ),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.end,
                            children: [
                              pw.Text(_docTitle(inv, l), style: pw.TextStyle(font: f.bold, fontSize: 14, color: const PdfColor(0.0627451, 0.72549, 0.505882))),
                              pw.SizedBox(height: 8),
                              pw.Text(inv.invoiceNumber, style: pw.TextStyle(font: f.semiBold, fontSize: 10)),
                              pw.Text(DateFormatter.dayMonthYear(inv.date), style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                              if (inv.dueDate != null)
                                pw.Text('${l.due}: ${DateFormatter.dayMonthYear(inv.dueDate!)}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.red)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 24),
                    // Bill To Card
                    pw.Container(
                      padding: const pw.EdgeInsets.all(14),
                      decoration: pw.BoxDecoration(color: const PdfColor(0.941176, 0.992157, 0.956863), borderRadius: pw.BorderRadius.circular(10)),
                      child: pw.Row(
                        children: [
                          pw.Expanded(
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                pw.Text(l.billTo, style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: const PdfColor(0.0627451, 0.72549, 0.505882))),
                                pw.SizedBox(height: 6),
                                pw.Text(inv.customerName, style: pw.TextStyle(font: f.bold, fontSize: 13)),
                                if (inv.customerGstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${inv.customerGstin}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    pw.SizedBox(height: 24),
                    // Items - Green header, no vertical borders
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 10),
                      decoration: const pw.BoxDecoration(color: PdfColor(0.0627451, 0.72549, 0.505882)),
                      child: pw.Row(
                        children: [
                          pw.Expanded(flex: 1, child: pw.Text('#', style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: PdfColors.white))),
                          pw.Expanded(flex: 5, child: pw.Text(l.item, style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: PdfColors.white))),
                          pw.Expanded(flex: 2, child: pw.Text(l.quantityShort, style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: PdfColors.white), textAlign: pw.TextAlign.center)),
                          pw.Expanded(flex: 3, child: pw.Text(l.rate, style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: PdfColors.white), textAlign: pw.TextAlign.right)),
                          pw.Expanded(flex: 2, child: pw.Text(TaxLabels.regimeTax(l, isVat: isVat), style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: PdfColors.white), textAlign: pw.TextAlign.center)),
                          pw.Expanded(flex: 3, child: pw.Text(l.amount, style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: PdfColors.white), textAlign: pw.TextAlign.right)),
                        ],
                      ),
                    ),
                    ...inv.items.asMap().entries.map((entry) {
                      final i = entry.key; final item = entry.value;
                      return pw.Container(
                        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5))),
                        child: pw.Row(
                          children: [
                            pw.Expanded(flex: 1, child: pw.Text('${i + 1}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600))),
                            pw.Expanded(flex: 5, child: pw.Text(item.productName, style: pw.TextStyle(font: f.semiBold, fontSize: 9))),
                            pw.Expanded(flex: 2, child: pw.Text('${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)}', style: pw.TextStyle(font: f.regular, fontSize: 9), textAlign: pw.TextAlign.center)),
                            pw.Expanded(flex: 3, child: pw.Text(CurrencyFormatter.format(item.rate, countryCode: c.countryCode), style: pw.TextStyle(font: f.regular, fontSize: 9), textAlign: pw.TextAlign.right)),
                            pw.Expanded(flex: 2, child: pw.Text('${item.gstRate}%', style: pw.TextStyle(font: f.regular, fontSize: 9), textAlign: pw.TextAlign.center)),
                            pw.Expanded(flex: 3, child: pw.Text(CurrencyFormatter.format(item.totalAmount, countryCode: c.countryCode), style: pw.TextStyle(font: f.semiBold, fontSize: 9), textAlign: pw.TextAlign.right)),
                          ],
                        ),
                      );
                    }),
                    pw.SizedBox(height: 20),
                    // Totals
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              if (inv.notes != null && inv.notes!.isNotEmpty) ...[
                                pw.Text(l.notes, style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: PdfColors.grey600)),
                                pw.SizedBox(height: 4),
                                pw.Text(inv.notes!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                              ],
                              if (img.upiQr != null) ...[
                                pw.SizedBox(height: 16),
                                pw.Text(l.scanToPay, style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: PdfColors.grey600)),
                                pw.SizedBox(height: 6),
                                pw.Image(pw.MemoryImage(img.upiQr!), width: 100, height: 100),
                              ],
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 24),
                        pw.Container(
                          width: 220,
                          padding: const pw.EdgeInsets.all(16),
                          decoration: pw.BoxDecoration(color: const PdfColor(0.819608, 0.980392, 0.898039), borderRadius: pw.BorderRadius.circular(12)),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.end,
                            children: [
                              _rowTotal(company: c, '${l.subTotal}:', inv.subTotal, f.regular, f.semiBold, color: PdfColors.grey700),
                              if (inv.isGstInvoice) ...[
                                if (inv.gstType == GstType.igst.name)
                                  _rowTotal(company: c, '${TaxLabels.component(l, 'IGST')}:', inv.totalIgst, f.regular, f.semiBold, color: PdfColors.grey700)
                                else ...[
                                  _rowTotal(company: c, '${TaxLabels.component(l, 'CGST')}:', inv.totalCgst, f.regular, f.semiBold, color: PdfColors.grey700),
                                  _rowTotal(company: c, '${TaxLabels.component(l, 'SGST')}:', inv.totalSgst, f.regular, f.semiBold, color: PdfColors.grey700),
                                ],
                              ],
                              if (inv.discount > 0) _rowTotal(company: c, '${l.discount}:', -inv.discount, f.regular, f.semiBold, isDiscount: true),
                              if (inv.roundOff != 0) _rowTotal(company: c, '${l.roundOff}:', inv.roundOff, f.regular, f.semiBold, color: PdfColors.grey700),
                              pw.Divider(color: const PdfColor(0.654902, 0.952941, 0.815686)),
                              _rowTotal(company: c, '${l.totalLabel}:', inv.totalAmount, f.regular, f.bold, isTotal: true, color: const PdfColor(0.0627451, 0.72549, 0.505882)),
                              if (inv.amountPaid > 0) ...[
                                pw.SizedBox(height: 4),
                                _rowTotal(company: c, '${l.amountPaid}:', inv.amountPaid, f.regular, f.semiBold, color: PdfColors.grey700),
                                _rowTotal(company: c, '${l.balance}:', inv.remainingAmount, f.regular, f.bold, isTotal: true, color: const PdfColor(0.0627451, 0.72549, 0.505882)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    pw.Spacer(),
                    pw.Divider(color: PdfColors.grey200),
                    pw.SizedBox(height: 8),
                    pw.Center(child: pw.Text(l.thankYouBusiness, style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: PdfColors.grey400))),
                    if (c.termsText != null && c.termsText!.isNotEmpty) ...[
                      pw.SizedBox(height: 8),
                      pw.Text('${l.termsConditions}:', style: pw.TextStyle(font: f.semiBold, fontSize: 8, color: PdfColors.grey400)),
                      pw.Text(c.termsText!, style: pw.TextStyle(font: f.regular, fontSize: 7, color: PdfColors.grey400)),
                    ],
                    ..._socialSection(img, f.semiBold, l),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================================
  // STYLE 3: MINIMAL  (WARM ORANGE / AMBER ACCENTS)
  // ============================================================================

  static pw.Page _buildMinimalPage(InvoiceModel inv, CompanyModel c, _Fonts f, _Images img, AppLocalizations l) {
    final countryConfig = CountryRegistry.getConfig(c.countryCode);
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.symmetric(horizontal: 48, vertical: 48),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Header
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                if (img.logo != null)
                  pw.Container(
                    width: 48, height: 48, margin: const pw.EdgeInsets.only(right: 16),
                    child: pw.ClipRRect(
                      horizontalRadius: 8, verticalRadius: 8,
                      child: pw.Image(img.logo!, fit: pw.BoxFit.cover),
                    ),
                  ),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(c.name, style: pw.TextStyle(font: f.bold, fontSize: 18, color: PdfColors.black)),
                      if (c.gstin != null) pw.Text('${countryConfig.taxRegistrationLabel} ${c.gstin}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                      if (c.address != null) pw.Text(c.address!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                    ],
                  ),
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text(_docTitle(inv, l), style: pw.TextStyle(font: f.regular, fontSize: 10, color: PdfColors.grey500)),
                    pw.SizedBox(height: 4),
                    pw.Text(inv.invoiceNumber, style: pw.TextStyle(font: f.semiBold, fontSize: 11)),
                    pw.Text(DateFormatter.dayMonthYear(inv.date), style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 32),
            // Bill To
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(l.billTo, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey400)),
                pw.SizedBox(height: 6),
                pw.Text(inv.customerName, style: pw.TextStyle(font: f.semiBold, fontSize: 12)),
                if (inv.customerGstin != null) pw.Text('${countryConfig.taxRegistrationLabel} ${inv.customerGstin}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
              ],
            ),
            pw.SizedBox(height: 32),
            // Items - Minimal with orange top border only
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(vertical: 10),
              decoration: const pw.BoxDecoration(
                border: pw.Border(top: pw.BorderSide(color: PdfColor(0.960784, 0.619608, 0.0431373), width: 2), bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5)),
              ),
              child: pw.Row(
                children: [
                  pw.Expanded(flex: 6, child: pw.Text(l.description, style: pw.TextStyle(font: f.semiBold, fontSize: 9))),
                  pw.Expanded(flex: 2, child: pw.Text(l.quantityShort, style: pw.TextStyle(font: f.semiBold, fontSize: 9), textAlign: pw.TextAlign.center)),
                  pw.Expanded(flex: 3, child: pw.Text(l.amount, style: pw.TextStyle(font: f.semiBold, fontSize: 9), textAlign: pw.TextAlign.right)),
                ],
              ),
            ),
            ...inv.items.asMap().entries.map((entry) {
              final item = entry.value;
              return pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 10),
                decoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5))),
                child: pw.Row(
                  children: [
                    pw.Expanded(
                      flex: 6,
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(item.productName, style: pw.TextStyle(font: f.semiBold, fontSize: 9)),
                          if (item.hsnCode != null)
                            pw.Text('${l.hsnCode}: ${item.hsnCode}', style: pw.TextStyle(font: f.regular, fontSize: 8, color: PdfColors.grey400)),
                        ],
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: pw.Text('${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)}', style: pw.TextStyle(font: f.regular, fontSize: 9), textAlign: pw.TextAlign.center),
                    ),
                    pw.Expanded(
                      flex: 3,
                      child: pw.Text(CurrencyFormatter.format(item.totalAmount, countryCode: c.countryCode), style: pw.TextStyle(font: f.semiBold, fontSize: 9), textAlign: pw.TextAlign.right),
                    ),
                  ],
                ),
              );
            }),
            pw.SizedBox(height: 24),
            // Totals
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (inv.notes != null && inv.notes!.isNotEmpty) ...[
                        pw.Text(inv.notes!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                      ],
                      if (img.upiQr != null) ...[
                        pw.SizedBox(height: 16),
                        pw.Image(pw.MemoryImage(img.upiQr!), width: 90, height: 90),
                      ],
                    ],
                  ),
                ),
                pw.SizedBox(width: 32),
                pw.Container(
                  width: 180,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _rowTotal(company: c, l.subTotal, inv.subTotal, f.regular, f.regular, color: PdfColors.grey600),
                      if (inv.isGstInvoice) ...[
                        if (inv.gstType == GstType.igst.name)
                          _rowTotal(company: c, TaxLabels.component(l, 'IGST'), inv.totalIgst, f.regular, f.regular, color: PdfColors.grey600)
                        else ...[
                          _rowTotal(company: c, TaxLabels.component(l, 'CGST'), inv.totalCgst, f.regular, f.regular, color: PdfColors.grey600),
                          _rowTotal(company: c, TaxLabels.component(l, 'SGST'), inv.totalSgst, f.regular, f.regular, color: PdfColors.grey600),
                        ],
                      ],
                      if (inv.discount > 0) _rowTotal(company: c, l.discount, -inv.discount, f.regular, f.regular, isDiscount: true),
                      if (inv.roundOff != 0) _rowTotal(company: c, l.roundOff, inv.roundOff, f.regular, f.regular, color: PdfColors.grey600),
                      pw.Container(
                        margin: const pw.EdgeInsets.only(top: 6),
                        padding: const pw.EdgeInsets.only(top: 6),
                        decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColor(0.960784, 0.619608, 0.0431373), width: 2))),
                        child: _rowTotal(company: c, l.totalLabel, inv.totalAmount, f.regular, f.bold, isTotal: true, color: PdfColors.black),
                      ),
                      if (inv.amountPaid > 0) ...[
                        _rowTotal(company: c, l.amountPaid, inv.amountPaid, f.regular, f.regular, color: PdfColors.grey600),
                        _rowTotal(company: c, l.balance, inv.remainingAmount, f.regular, f.semiBold, isTotal: true, color: PdfColors.black),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            pw.Spacer(),
            pw.Divider(color: PdfColors.grey200, thickness: 0.5),
            pw.SizedBox(height: 8),
            pw.Center(child: pw.Text(l.thankYouBusiness, style: pw.TextStyle(font: f.regular, fontSize: 10, color: PdfColors.grey400))),
            if (c.termsText != null && c.termsText!.isNotEmpty) ...[
              pw.SizedBox(height: 8),
              pw.Text(c.termsText!, style: pw.TextStyle(font: f.regular, fontSize: 8, color: PdfColors.grey400)),
            ],
            ..._socialSection(img, f.semiBold, l),
          ],
        );
      },
    );
  }

  // ============================================================================
  // STYLE 4: PROFESSIONAL  (DARK PURPLE / INDIGO HEADER)
  // ============================================================================

  static pw.Page _buildProfessionalPage(InvoiceModel inv, CompanyModel c, _Fonts f, _Images img, AppLocalizations l) {
    final countryConfig = CountryRegistry.getConfig(c.countryCode);
    final isVat = inv.taxRegime == TaxRegime.vat;
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(0),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            // Dark purple header band
            pw.Container(
              width: double.infinity,
              color: const PdfColor(0.192157, 0.145098, 0.294118),
              padding: const pw.EdgeInsets.fromLTRB(40, 32, 40, 32),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (img.logo != null)
                    pw.Container(
                      width: 60, height: 60, margin: const pw.EdgeInsets.only(right: 20),
                      decoration: pw.BoxDecoration(borderRadius: pw.BorderRadius.circular(8)),
                      child: pw.ClipRRect(
                        horizontalRadius: 8, verticalRadius: 8,
                        child: pw.Image(img.logo!, fit: pw.BoxFit.cover),
                      ),
                    ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(c.name.toUpperCase(), style: pw.TextStyle(font: f.bold, fontSize: 20, color: PdfColors.white)),
                        if (c.gstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${c.gstin}', style: pw.TextStyle(font: f.regular, fontSize: 10, color: PdfColors.grey300)),
                        if (c.address != null) pw.Text(c.address!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey400)),
                        if (c.phone != null) pw.Text(c.phone!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey400)),
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(_docTitle(inv, l), style: pw.TextStyle(font: f.bold, fontSize: 14, color: PdfColors.white)),
                      pw.SizedBox(height: 8),
                      pw.Text(inv.invoiceNumber, style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: PdfColors.grey300)),
                      pw.Text(DateFormatter.dayMonthYear(inv.date), style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey400)),
                      if (inv.dueDate != null)
                        pw.Text('${l.due}: ${DateFormatter.dayMonthYear(inv.dueDate!)}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: const PdfColor(0.988235, 0.647059, 0.352941))),
                    ],
                  ),
                ],
              ),
            ),
            // Content area with padding
            pw.Expanded(
              child: pw.Padding(
                padding: const pw.EdgeInsets.all(40),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    // Bill To
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(l.billTo, style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: PdfColors.grey400, letterSpacing: 1)),
                              pw.SizedBox(height: 8),
                              pw.Text(inv.customerName, style: pw.TextStyle(font: f.bold, fontSize: 13)),
                              if (inv.customerGstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${inv.customerGstin}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    pw.SizedBox(height: 28),
                    // Items Table - Purple header
                    pw.Table(
                      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                      columnWidths: {0: const pw.FlexColumnWidth(0.5), 1: const pw.FlexColumnWidth(3), 2: const pw.FlexColumnWidth(1), 3: const pw.FlexColumnWidth(1), 4: const pw.FlexColumnWidth(1.2), 5: const pw.FlexColumnWidth(1.2), 6: const pw.FlexColumnWidth(1.5)},
                      children: [
                        pw.TableRow(
                          decoration: const pw.BoxDecoration(color: PdfColor(0.192157, 0.145098, 0.294118)),
                          children: [
                            _cellHeader('#', f.semiBold, PdfColors.white),
                            _cellHeader(l.itemDescription, f.semiBold, PdfColors.white),
                            _cellHeader(l.hsnCode, f.semiBold, PdfColors.white),
                            _cellHeader(l.quantityShort, f.semiBold, PdfColors.white),
                            _cellHeader(l.rate, f.semiBold, PdfColors.white),
                            _cellHeader('${TaxLabels.regimeTax(l, isVat: isVat)}%', f.semiBold, PdfColors.white),
                            _cellHeader(l.amount, f.semiBold, PdfColors.white),
                          ],
                        ),
                        ...inv.items.asMap().entries.map((entry) {
                          final i = entry.key; final item = entry.value;
                          return pw.TableRow(
                            children: [
                              _cellData('${i + 1}', f.regular, align: pw.Alignment.center),
                              _cellData(item.productName, f.regular),
                              _cellData(item.hsnCode ?? '-', f.regular, align: pw.Alignment.center),
                              _cellData('${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)}', f.regular, align: pw.Alignment.center),
                              _cellData(CurrencyFormatter.format(item.rate, countryCode: c.countryCode), f.regular, align: pw.Alignment.centerRight),
                              _cellData('${item.gstRate}%', f.regular, align: pw.Alignment.center),
                              _cellData(CurrencyFormatter.format(item.totalAmount, countryCode: c.countryCode), f.regular, align: pw.Alignment.centerRight),
                            ],
                          );
                        }),
                      ],
                    ),
                    pw.SizedBox(height: 24),
                    // Totals
                    pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              if (inv.notes != null && inv.notes!.isNotEmpty) ...[
                                pw.Text('${l.notes}:', style: pw.TextStyle(font: f.semiBold, fontSize: 10)),
                                pw.SizedBox(height: 4),
                                pw.Text(inv.notes!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                              ],
                              if (img.upiQr != null) ...[
                                pw.SizedBox(height: 16),
                                pw.Text('${l.scanToPayUpi}:', style: pw.TextStyle(font: f.semiBold, fontSize: 10)),
                                pw.SizedBox(height: 6),
                                pw.Image(pw.MemoryImage(img.upiQr!), width: 100, height: 100),
                              ],
                            ],
                          ),
                        ),
                        pw.SizedBox(width: 24),
                        pw.Container(
                          width: 200,
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.end,
                            children: [
                              _rowTotal(company: c, '${l.subTotal}:', inv.subTotal, f.regular, f.semiBold, color: PdfColors.grey700),
                              if (inv.isGstInvoice) ...[
                                if (inv.gstType == GstType.igst.name)
                                  _rowTotal(company: c, '${TaxLabels.component(l, 'IGST')}:', inv.totalIgst, f.regular, f.semiBold, color: PdfColors.grey700)
                                else ...[
                                  _rowTotal(company: c, '${TaxLabels.component(l, 'CGST')}:', inv.totalCgst, f.regular, f.semiBold, color: PdfColors.grey700),
                                  _rowTotal(company: c, '${TaxLabels.component(l, 'SGST')}:', inv.totalSgst, f.regular, f.semiBold, color: PdfColors.grey700),
                                ],
                              ],
                              if (inv.discount > 0) _rowTotal(company: c, '${l.discount}:', -inv.discount, f.regular, f.semiBold, isDiscount: true),
                              if (inv.roundOff != 0) _rowTotal(company: c, '${l.roundOff}:', inv.roundOff, f.regular, f.semiBold, color: PdfColors.grey700),
                              pw.Divider(color: PdfColors.grey400),
                              _rowTotal(company: c, '${l.totalLabel}:', inv.totalAmount, f.regular, f.bold, isTotal: true, color: const PdfColor(0.192157, 0.145098, 0.294118)),
                              if (inv.amountPaid > 0) ...[
                                pw.SizedBox(height: 4),
                                _rowTotal(company: c, '${l.amountPaid}:', inv.amountPaid, f.regular, f.semiBold, color: PdfColors.grey700),
                                _rowTotal(company: c, '${l.balance}:', inv.remainingAmount, f.regular, f.bold, isTotal: true, color: const PdfColor(0.192157, 0.145098, 0.294118)),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    pw.Spacer(),
                    pw.Divider(color: PdfColors.grey300),
                    pw.SizedBox(height: 8),
                    pw.Center(child: pw.Text(l.thankYouBusiness, style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: PdfColors.grey500))),
                    if (c.termsText != null && c.termsText!.isNotEmpty) ...[
                      pw.SizedBox(height: 8),
                      pw.Text('${l.termsConditions}:', style: pw.TextStyle(font: f.semiBold, fontSize: 8, color: PdfColors.grey500)),
                      pw.Text(c.termsText!, style: pw.TextStyle(font: f.regular, fontSize: 7, color: PdfColors.grey500)),
                    ],
                    ..._socialSection(img, f.semiBold, l),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================================
  // STYLE 5: ELEGANT  (ROSE-GOLD PREMIUM THEME)
  // ============================================================================

  static pw.Page _buildElegantPage(InvoiceModel inv, CompanyModel c, _Fonts f, _Images img, AppLocalizations l) {
    final countryConfig = CountryRegistry.getConfig(c.countryCode);
    final isVat = inv.taxRegime == TaxRegime.vat;
    const rose = PdfColor(0.745, 0.098, 0.369);
    const gold = PdfColor(0.835, 0.643, 0.314);
    const cream = PdfColor(0.996, 0.972, 0.953);
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(0),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(width: double.infinity, height: 6, color: rose),
            pw.Container(width: double.infinity, height: 2, color: gold),
            pw.Padding(
              padding: const pw.EdgeInsets.fromLTRB(40, 28, 40, 32),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (img.logo != null)
                        pw.Container(
                          width: 56, height: 56, margin: const pw.EdgeInsets.only(right: 16),
                          child: pw.ClipRRect(
                            horizontalRadius: 28, verticalRadius: 28,
                            child: pw.Image(img.logo!, fit: pw.BoxFit.cover),
                          ),
                        ),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(c.name.toUpperCase(),
                                style: pw.TextStyle(font: f.bold, fontSize: 20, color: rose, letterSpacing: 1.5)),
                            pw.SizedBox(height: 4),
                            pw.Container(width: 60, child: pw.Divider(color: gold, thickness: 1.5)),
                            pw.SizedBox(height: 4),
                            if (c.gstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${c.gstin}',
                                style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                            if (c.address != null) pw.Text(c.address!,
                                style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                            if (c.phone != null) pw.Text('${l.phone}: ${c.phone}',
                                style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                          ],
                        ),
                      ),
                      pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.end,
                        children: [
                          pw.Text(_docTitle(inv, l),
                              style: pw.TextStyle(font: f.bold, fontSize: 12, color: gold, letterSpacing: 2)),
                          pw.SizedBox(height: 6),
                          pw.Text(inv.invoiceNumber, style: pw.TextStyle(font: f.semiBold, fontSize: 11)),
                          pw.Text(DateFormatter.dayMonthYear(inv.date),
                              style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                          if (inv.dueDate != null)
                            pw.Text('${l.due}: ${DateFormatter.dayMonthYear(inv.dueDate!)}',
                                style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.red)),
                        ],
                      ),
                    ],
                  ),
                  pw.SizedBox(height: 22),
                  pw.Container(
                    width: double.infinity,
                    padding: const pw.EdgeInsets.all(14),
                    decoration: pw.BoxDecoration(
                      color: cream,
                      borderRadius: pw.BorderRadius.circular(8),
                      border: pw.Border(left: pw.BorderSide(color: rose, width: 3)),
                    ),
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(l.billTo,
                            style: pw.TextStyle(font: f.semiBold, fontSize: 9, color: gold, letterSpacing: 1)),
                        pw.SizedBox(height: 4),
                        pw.Text(inv.customerName,
                            style: pw.TextStyle(font: f.bold, fontSize: 13, color: PdfColors.grey800)),
                        if (inv.customerGstin != null)
                          pw.Text('${countryConfig.taxRegistrationLabel}: ${inv.customerGstin}',
                              style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                      ],
                    ),
                  ),
                  pw.SizedBox(height: 20),
                  pw.Table(
                    border: pw.TableBorder(
                      horizontalInside: const pw.BorderSide(color: PdfColors.grey200, width: 0.5),
                      top: const pw.BorderSide(color: PdfColors.grey300, width: 0.5),
                      bottom: const pw.BorderSide(color: PdfColors.grey300, width: 0.5),
                    ),
                    columnWidths: const {
                      0: pw.FlexColumnWidth(0.5), 1: pw.FlexColumnWidth(3), 2: pw.FlexColumnWidth(1),
                      3: pw.FlexColumnWidth(1), 4: pw.FlexColumnWidth(1.2), 5: pw.FlexColumnWidth(1.2), 6: pw.FlexColumnWidth(1.5),
                    },
                    children: [
                      pw.TableRow(
                        decoration: const pw.BoxDecoration(color: cream),
                        children: [
                          _cellHeader('#', f.semiBold, rose),
                          _cellHeader(l.itemDescription, f.semiBold, rose),
                          _cellHeader(l.hsnCode, f.semiBold, rose),
                          _cellHeader(l.quantityShort, f.semiBold, rose),
                          _cellHeader(l.rate, f.semiBold, rose),
                          _cellHeader('${TaxLabels.regimeTax(l, isVat: isVat)}%', f.semiBold, rose),
                          _cellHeader(l.amount, f.semiBold, rose),
                        ],
                      ),
                      ...inv.items.asMap().entries.map((entry) {
                        final i = entry.key; final item = entry.value;
                        return pw.TableRow(
                          children: [
                            _cellData('${i + 1}', f.regular, align: pw.Alignment.center),
                            _cellData(item.productName, f.regular),
                            _cellData(item.hsnCode ?? '-', f.regular, align: pw.Alignment.center),
                            _cellData('${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)}', f.regular, align: pw.Alignment.center),
                            _cellData(CurrencyFormatter.format(item.rate, countryCode: c.countryCode), f.regular, align: pw.Alignment.centerRight),
                            _cellData('${item.gstRate}%', f.regular, align: pw.Alignment.center),
                            _cellData(CurrencyFormatter.format(item.totalAmount, countryCode: c.countryCode), f.semiBold, align: pw.Alignment.centerRight),
                          ],
                        );
                      }),
                    ],
                  ),
                  pw.SizedBox(height: 18),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            if (inv.notes != null && inv.notes!.isNotEmpty) ...[
                              pw.Text('${l.notes}:', style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: gold)),
                              pw.SizedBox(height: 4),
                              pw.Text(inv.notes!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                            ],
                            if (img.upiQr != null) ...[
                              pw.SizedBox(height: 14),
                              pw.Text('${l.scanToPayUpi}:', style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: gold)),
                              pw.SizedBox(height: 6),
                              pw.Image(pw.MemoryImage(img.upiQr!), width: 95, height: 95),
                            ],
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 24),
                      pw.Container(
                        width: 210,
                        padding: const pw.EdgeInsets.all(14),
                        decoration: pw.BoxDecoration(color: cream, borderRadius: pw.BorderRadius.circular(10)),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            _rowTotal(company: c, '${l.subTotal}:', inv.subTotal, f.regular, f.semiBold, color: PdfColors.grey700),
                            if (inv.taxRegime == TaxRegime.vat && inv.totalVat > 0)
                              _rowTotal(company: c, '${TaxLabels.component(l, 'VAT')}:', inv.totalVat, f.regular, f.semiBold, color: PdfColors.grey700)
                            else if (inv.isGstInvoice) ...[
                              if (inv.gstType == GstType.igst.name)
                                _rowTotal(company: c, '${TaxLabels.component(l, 'IGST')}:', inv.totalIgst, f.regular, f.semiBold, color: PdfColors.grey700)
                              else ...[
                                _rowTotal(company: c, '${TaxLabels.component(l, 'CGST')}:', inv.totalCgst, f.regular, f.semiBold, color: PdfColors.grey700),
                                _rowTotal(company: c, '${TaxLabels.component(l, 'SGST')}:', inv.totalSgst, f.regular, f.semiBold, color: PdfColors.grey700),
                              ],
                            ],
                            if (inv.discount > 0) _rowTotal(company: c, '${l.discount}:', -inv.discount, f.regular, f.semiBold, isDiscount: true),
                            if (inv.roundOff != 0) _rowTotal(company: c, '${l.roundOff}:', inv.roundOff, f.regular, f.semiBold, color: PdfColors.grey700),
                            pw.Divider(color: gold),
                            _rowTotal(company: c, '${l.totalLabel}:', inv.totalAmount, f.regular, f.bold, isTotal: true, color: rose),
                            if (inv.amountPaid > 0) ...[
                              pw.SizedBox(height: 4),
                              _rowTotal(company: c, '${l.amountPaid}:', inv.amountPaid, f.regular, f.semiBold, color: PdfColors.grey700),
                              _rowTotal(company: c, '${l.balance}:', inv.remainingAmount, f.regular, f.bold, isTotal: true, color: rose),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.Spacer(),
                  pw.Center(child: pw.Text(l.thankYouBusiness, style: pw.TextStyle(font: f.semiBold, fontSize: 10, color: gold, letterSpacing: 1))),
                  pw.SizedBox(height: 8),
                  pw.Divider(color: PdfColors.grey200),
                  if (c.termsText != null && c.termsText!.isNotEmpty) ...[
                    pw.SizedBox(height: 6),
                    pw.Text(c.termsText!, style: pw.TextStyle(font: f.regular, fontSize: 7, color: PdfColors.grey500)),
                  ],
                  ..._socialSection(img, f.semiBold, l),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================================
  // STYLE 6: BOLD  (DARK HIGH-CONTRAST THEME)
  // ============================================================================

  static pw.Page _buildBoldPage(InvoiceModel inv, CompanyModel c, _Fonts f, _Images img, AppLocalizations l) {
    final countryConfig = CountryRegistry.getConfig(c.countryCode);
    final isVat = inv.taxRegime == TaxRegime.vat;
    const ink = PdfColor(0.067, 0.094, 0.149);
    const amber = PdfColor(0.961, 0.620, 0.043);
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(0),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              width: double.infinity,
              color: ink,
              child: pw.Column(
                children: [
                  pw.Container(width: double.infinity, height: 6, color: amber),
                  pw.Padding(
                    padding: const pw.EdgeInsets.fromLTRB(40, 28, 40, 28),
                    child: pw.Row(
                      crossAxisAlignment: pw.CrossAxisAlignment.center,
                      children: [
                        if (img.logo != null)
                          pw.Container(
                            width: 58, height: 58, margin: const pw.EdgeInsets.only(right: 16),
                            decoration: pw.BoxDecoration(border: pw.Border.all(color: amber, width: 2), borderRadius: pw.BorderRadius.circular(8)),
                            child: pw.ClipRRect(horizontalRadius: 6, verticalRadius: 6, child: pw.Image(img.logo!, fit: pw.BoxFit.cover)),
                          ),
                        pw.Expanded(
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Text(c.name.toUpperCase(), style: pw.TextStyle(font: f.bold, fontSize: 22, color: PdfColors.white, letterSpacing: 1)),
                              pw.SizedBox(height: 4),
                              pw.Container(width: 50, child: pw.Divider(color: amber, thickness: 2)),
                              pw.SizedBox(height: 4),
                              if (c.gstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${c.gstin}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey400)),
                              if (c.address != null) pw.Text(c.address!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey500)),
                            ],
                          ),
                        ),
                        pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            pw.Container(
                              padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: pw.BoxDecoration(color: amber, borderRadius: pw.BorderRadius.circular(4)),
                              child: pw.Text(_docTitle(inv, l).toUpperCase(), style: pw.TextStyle(font: f.bold, fontSize: 12, color: ink, letterSpacing: 2)),
                            ),
                            pw.SizedBox(height: 8),
                            pw.Text(inv.invoiceNumber, style: pw.TextStyle(font: f.semiBold, fontSize: 11, color: PdfColors.white)),
                            pw.Text(DateFormatter.dayMonthYear(inv.date), style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey400)),
                            if (inv.dueDate != null)
                              pw.Text('${l.due}: ${DateFormatter.dayMonthYear(inv.dueDate!)}', style: pw.TextStyle(font: f.bold, fontSize: 9, color: amber)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            pw.Padding(
              padding: const pw.EdgeInsets.fromLTRB(40, 24, 40, 32),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(l.billTo.toUpperCase(), style: pw.TextStyle(font: f.bold, fontSize: 9, color: ink, letterSpacing: 2)),
                  pw.SizedBox(height: 6),
                  pw.Text(inv.customerName, style: pw.TextStyle(font: f.bold, fontSize: 14, color: ink)),
                  if (inv.customerGstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${inv.customerGstin}', style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                  pw.SizedBox(height: 22),
                  pw.Container(
                    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 9),
                    color: ink,
                    child: pw.Row(
                      children: [
                        pw.Expanded(flex: 1, child: pw.Text('#', style: pw.TextStyle(font: f.bold, fontSize: 9, color: amber))),
                        pw.Expanded(flex: 5, child: pw.Text(l.item, style: pw.TextStyle(font: f.bold, fontSize: 9, color: PdfColors.white))),
                        pw.Expanded(flex: 2, child: pw.Text(l.quantityShort, style: pw.TextStyle(font: f.bold, fontSize: 9, color: amber), textAlign: pw.TextAlign.center)),
                        pw.Expanded(flex: 3, child: pw.Text(l.rate, style: pw.TextStyle(font: f.bold, fontSize: 9, color: amber), textAlign: pw.TextAlign.right)),
                        pw.Expanded(flex: 2, child: pw.Text(TaxLabels.regimeTax(l, isVat: isVat), style: pw.TextStyle(font: f.bold, fontSize: 9, color: amber), textAlign: pw.TextAlign.center)),
                        pw.Expanded(flex: 3, child: pw.Text(l.amount, style: pw.TextStyle(font: f.bold, fontSize: 9, color: PdfColors.white), textAlign: pw.TextAlign.right)),
                      ],
                    ),
                  ),
                  ...inv.items.asMap().entries.map((entry) {
                    final i = entry.key; final item = entry.value;
                    return pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                      decoration: pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
                      child: pw.Row(
                        children: [
                          pw.Expanded(flex: 1, child: pw.Text('${i + 1}', style: pw.TextStyle(font: f.bold, fontSize: 9, color: ink))),
                          pw.Expanded(flex: 5, child: pw.Text(item.productName, style: pw.TextStyle(font: f.semiBold, fontSize: 9))),
                          pw.Expanded(flex: 2, child: pw.Text('${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)}', style: pw.TextStyle(font: f.regular, fontSize: 9), textAlign: pw.TextAlign.center)),
                          pw.Expanded(flex: 3, child: pw.Text(CurrencyFormatter.format(item.rate, countryCode: c.countryCode), style: pw.TextStyle(font: f.regular, fontSize: 9), textAlign: pw.TextAlign.right)),
                          pw.Expanded(flex: 2, child: pw.Text('${item.gstRate}%', style: pw.TextStyle(font: f.regular, fontSize: 9), textAlign: pw.TextAlign.center)),
                          pw.Expanded(flex: 3, child: pw.Text(CurrencyFormatter.format(item.totalAmount, countryCode: c.countryCode), style: pw.TextStyle(font: f.bold, fontSize: 9), textAlign: pw.TextAlign.right)),
                        ],
                      ),
                    );
                  }),
                  pw.SizedBox(height: 18),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            if (inv.notes != null && inv.notes!.isNotEmpty) ...[
                              pw.Text(l.notes, style: pw.TextStyle(font: f.bold, fontSize: 10, color: ink)),
                              pw.SizedBox(height: 4),
                              pw.Text(inv.notes!, style: pw.TextStyle(font: f.regular, fontSize: 9, color: PdfColors.grey600)),
                            ],
                            if (img.upiQr != null) ...[
                              pw.SizedBox(height: 14),
                              pw.Text(l.scanToPay, style: pw.TextStyle(font: f.bold, fontSize: 10, color: ink)),
                              pw.SizedBox(height: 6),
                              pw.Image(pw.MemoryImage(img.upiQr!), width: 95, height: 95),
                            ],
                          ],
                        ),
                      ),
                      pw.SizedBox(width: 24),
                      pw.Container(
                        width: 220,
                        padding: const pw.EdgeInsets.all(14),
                        decoration: pw.BoxDecoration(color: ink, borderRadius: pw.BorderRadius.circular(8)),
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.end,
                          children: [
                            _rowTotal(company: c, '${l.subTotal}:', inv.subTotal, f.regular, f.semiBold, color: PdfColors.grey300),
                            if (inv.taxRegime == TaxRegime.vat && inv.totalVat > 0)
                              _rowTotal(company: c, '${TaxLabels.component(l, 'VAT')}:', inv.totalVat, f.regular, f.semiBold, color: PdfColors.grey300)
                            else if (inv.isGstInvoice) ...[
                              if (inv.gstType == GstType.igst.name)
                                _rowTotal(company: c, '${TaxLabels.component(l, 'IGST')}:', inv.totalIgst, f.regular, f.semiBold, color: PdfColors.grey300)
                              else ...[
                                _rowTotal(company: c, '${TaxLabels.component(l, 'CGST')}:', inv.totalCgst, f.regular, f.semiBold, color: PdfColors.grey300),
                                _rowTotal(company: c, '${TaxLabels.component(l, 'SGST')}:', inv.totalSgst, f.regular, f.semiBold, color: PdfColors.grey300),
                              ],
                            ],
                            if (inv.discount > 0) _rowTotal(company: c, '${l.discount}:', -inv.discount, f.regular, f.semiBold, isDiscount: true),
                            if (inv.roundOff != 0) _rowTotal(company: c, '${l.roundOff}:', inv.roundOff, f.regular, f.semiBold, color: PdfColors.grey300),
                            pw.Divider(color: amber, thickness: 1.5),
                            pw.Padding(
                              padding: const pw.EdgeInsets.symmetric(vertical: 2),
                              child: pw.Row(
                                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                children: [
                                  pw.Text('${l.totalLabel}:', style: pw.TextStyle(font: f.bold, fontSize: 13, color: PdfColors.white)),
                                  pw.Text(CurrencyFormatter.format(inv.totalAmount, countryCode: c.countryCode), style: pw.TextStyle(font: f.bold, fontSize: 14, color: amber)),
                                ],
                              ),
                            ),
                            if (inv.amountPaid > 0) ...[
                              pw.SizedBox(height: 4),
                              _rowTotal(company: c, '${l.amountPaid}:', inv.amountPaid, f.regular, f.semiBold, color: PdfColors.grey300),
                              _rowTotal(company: c, '${l.balance}:', inv.remainingAmount, f.regular, f.bold, isTotal: true, color: amber),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                  pw.Spacer(),
                  pw.Divider(color: PdfColors.grey300, thickness: 1),
                  pw.SizedBox(height: 8),
                  pw.Center(child: pw.Text(l.thankYouBusiness, style: pw.TextStyle(font: f.bold, fontSize: 10, color: ink))),
                  if (c.termsText != null && c.termsText!.isNotEmpty) ...[
                    pw.SizedBox(height: 6),
                    pw.Text(c.termsText!, style: pw.TextStyle(font: f.regular, fontSize: 7, color: PdfColors.grey500)),
                  ],
                  ..._socialSection(img, f.semiBold, l),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  // ============================================================================
  // STYLE 7: COMPACT  (SPACE-EFFICIENT TEAL THEME)
  // ============================================================================

  static pw.Page _buildCompactPage(InvoiceModel inv, CompanyModel c, _Fonts f, _Images img, AppLocalizations l) {
    final countryConfig = CountryRegistry.getConfig(c.countryCode);
    final isVat = inv.taxRegime == TaxRegime.vat;
    const teal = PdfColor(0.051, 0.580, 0.533);
    const tealLight = PdfColor(0.929, 0.972, 0.972);
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(24),
      build: (pw.Context context) {
        return pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.fromLTRB(10, 8, 10, 8),
              decoration: pw.BoxDecoration(color: teal, borderRadius: pw.BorderRadius.circular(4)),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  if (img.logo != null)
                    pw.Container(
                      width: 32, height: 32, margin: const pw.EdgeInsets.only(right: 10),
                      child: pw.ClipRRect(horizontalRadius: 4, verticalRadius: 4, child: pw.Image(img.logo!, fit: pw.BoxFit.cover)),
                    ),
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(c.name.toUpperCase(), style: pw.TextStyle(font: f.bold, fontSize: 13, color: PdfColors.white)),
                        if (c.gstin != null) pw.Text('${countryConfig.taxRegistrationLabel}: ${c.gstin}', style: pw.TextStyle(font: f.regular, fontSize: 7, color: tealLight)),
                        if (c.address != null) pw.Text(c.address!, style: pw.TextStyle(font: f.regular, fontSize: 7, color: tealLight)),
                        if (c.phone != null) pw.Text(c.phone!, style: pw.TextStyle(font: f.regular, fontSize: 7, color: tealLight)),
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(_docTitle(inv, l), style: pw.TextStyle(font: f.bold, fontSize: 10, color: PdfColors.white)),
                      pw.Text(inv.invoiceNumber, style: pw.TextStyle(font: f.semiBold, fontSize: 8, color: tealLight)),
                      pw.Text(DateFormatter.dayMonthYear(inv.date), style: pw.TextStyle(font: f.regular, fontSize: 7, color: tealLight)),
                      if (inv.dueDate != null) pw.Text('${l.due}: ${DateFormatter.dayMonthYear(inv.dueDate!)}', style: pw.TextStyle(font: f.regular, fontSize: 7, color: PdfColors.red)),
                    ],
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 10),
            pw.Container(
              padding: const pw.EdgeInsets.fromLTRB(10, 6, 10, 6),
              decoration: pw.BoxDecoration(color: tealLight, borderRadius: pw.BorderRadius.circular(4)),
              child: pw.Row(
                children: [
                  pw.Text('${l.billTo}: ', style: pw.TextStyle(font: f.semiBold, fontSize: 8, color: teal)),
                  pw.Expanded(child: pw.Text(inv.customerName, style: pw.TextStyle(font: f.bold, fontSize: 9))),
                  if (inv.customerGstin != null) pw.Text('${inv.customerGstin}', style: pw.TextStyle(font: f.regular, fontSize: 7, color: PdfColors.grey600)),
                ],
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.4),
              columnWidths: const {
                0: pw.FlexColumnWidth(0.4), 1: pw.FlexColumnWidth(3.2), 2: pw.FlexColumnWidth(1),
                3: pw.FlexColumnWidth(1), 4: pw.FlexColumnWidth(1.1), 5: pw.FlexColumnWidth(1.1), 6: pw.FlexColumnWidth(1.4),
              },
              defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: teal),
                  children: [
                    _compactCell('#', f.semiBold, PdfColors.white, center: true),
                    _compactCell(l.itemDescription, f.semiBold, PdfColors.white),
                    _compactCell(l.hsnCode, f.semiBold, PdfColors.white, center: true),
                    _compactCell(l.quantityShort, f.semiBold, PdfColors.white, center: true),
                    _compactCell(l.rate, f.semiBold, PdfColors.white, right: true),
                    _compactCell('${TaxLabels.regimeTax(l, isVat: isVat)}%', f.semiBold, PdfColors.white, center: true),
                    _compactCell(l.amount, f.semiBold, PdfColors.white, right: true),
                  ],
                ),
                ...inv.items.asMap().entries.map((entry) {
                  final i = entry.key; final item = entry.value;
                  return pw.TableRow(
                    children: [
                      _compactCell('${i + 1}', f.regular, PdfColors.grey700, center: true),
                      _compactCell(item.productName, f.regular, PdfColors.grey800),
                      _compactCell(item.hsnCode ?? '-', f.regular, PdfColors.grey600, center: true),
                      _compactCell('${item.quantity.toStringAsFixed(item.quantity == item.quantity.toInt() ? 0 : 2)}', f.regular, PdfColors.grey700, center: true),
                      _compactCell(CurrencyFormatter.format(item.rate, countryCode: c.countryCode), f.regular, PdfColors.grey700, right: true),
                      _compactCell('${item.gstRate}%', f.regular, PdfColors.grey600, center: true),
                      _compactCell(CurrencyFormatter.format(item.totalAmount, countryCode: c.countryCode), f.semiBold, PdfColors.grey900, right: true),
                    ],
                  );
                }),
              ],
            ),
            pw.SizedBox(height: 10),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (inv.notes != null && inv.notes!.isNotEmpty)
                        pw.Text('${inv.notes}', style: pw.TextStyle(font: f.regular, fontSize: 7, color: PdfColors.grey600)),
                      if (img.upiQr != null) pw.Image(pw.MemoryImage(img.upiQr!), width: 70, height: 70),
                    ],
                  ),
                ),
                pw.SizedBox(width: 16),
                pw.Container(
                  width: 180,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      _compactTotal(c, '${l.subTotal}:', inv.subTotal, f.regular, PdfColors.grey700),
                      if (inv.taxRegime == TaxRegime.vat && inv.totalVat > 0)
                        _compactTotal(c, '${TaxLabels.component(l, 'VAT')}:', inv.totalVat, f.regular, PdfColors.grey700)
                      else if (inv.isGstInvoice) ...[
                        if (inv.gstType == GstType.igst.name)
                          _compactTotal(c, '${TaxLabels.component(l, 'IGST')}:', inv.totalIgst, f.regular, PdfColors.grey700)
                        else ...[
                          _compactTotal(c, '${TaxLabels.component(l, 'CGST')}:', inv.totalCgst, f.regular, PdfColors.grey700),
                          _compactTotal(c, '${TaxLabels.component(l, 'SGST')}:', inv.totalSgst, f.regular, PdfColors.grey700),
                        ],
                      ],
                      if (inv.discount > 0) _compactTotal(c, '${l.discount}:', -inv.discount, f.regular, PdfColors.green, isDiscount: true),
                      if (inv.roundOff != 0) _compactTotal(c, '${l.roundOff}:', inv.roundOff, f.regular, PdfColors.grey700),
                      pw.Container(
                        margin: const pw.EdgeInsets.only(top: 4),
                        padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                        decoration: pw.BoxDecoration(color: teal, borderRadius: pw.BorderRadius.circular(4)),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text('${l.totalLabel}:', style: pw.TextStyle(font: f.bold, fontSize: 9, color: PdfColors.white)),
                            pw.Text(CurrencyFormatter.format(inv.totalAmount, countryCode: c.countryCode), style: pw.TextStyle(font: f.bold, fontSize: 10, color: PdfColors.white)),
                          ],
                        ),
                      ),
                      if (inv.amountPaid > 0) ...[
                        pw.SizedBox(height: 3),
                        _compactTotal(c, '${l.amountPaid}:', inv.amountPaid, f.regular, PdfColors.grey700),
                        _compactTotal(c, '${l.balance}:', inv.remainingAmount, f.bold, teal),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            pw.Spacer(),
            pw.Divider(color: PdfColors.grey300, thickness: 0.4),
            pw.SizedBox(height: 4),
            pw.Center(child: pw.Text(l.thankYouBusiness, style: pw.TextStyle(font: f.semiBold, fontSize: 8, color: teal))),
            if (c.termsText != null && c.termsText!.isNotEmpty)
              pw.Text(c.termsText!, style: pw.TextStyle(font: f.regular, fontSize: 6, color: PdfColors.grey500)),
            ..._socialSection(img, f.semiBold, l),
          ],
        );
      },
    );
  }

  // ============================================================================
  // SHARED HELPERS
  // ============================================================================

  static pw.Widget _cellHeader(String text, pw.Font font, PdfColor color) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(text, style: pw.TextStyle(font: font, fontSize: 9, color: color), textAlign: pw.TextAlign.center),
    );
  }

  /// Resolves the document title shown in the PDF header. Purchase bills are
  /// rendered from a synthetic invoice (invoiceType == 'Purchase').
  static String _docTitle(InvoiceModel inv, AppLocalizations l) {
    if (inv.invoiceType == 'Purchase') return 'Purchase Bill';
    return l.taxInvoice;
  }

  static pw.Widget _cellData(String text, pw.Font font, {pw.Alignment align = pw.Alignment.centerLeft}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Align(alignment: align, child: pw.Text(text, style: pw.TextStyle(font: font, fontSize: 9))),
    );
  }

  static pw.Widget _compactCell(String text, pw.Font font, PdfColor color, {bool center = false, bool right = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(3),
      child: pw.Text(
        text,
        style: pw.TextStyle(font: font, fontSize: 7.5, color: color),
        textAlign: right ? pw.TextAlign.right : (center ? pw.TextAlign.center : pw.TextAlign.left),
      ),
    );
  }

  static pw.Widget _compactTotal(
    CompanyModel company,
    String label,
    double value,
    pw.Font font,
    PdfColor color, {
    bool isDiscount = false,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey700)),
          pw.Text(
            CurrencyFormatter.format(value, countryCode: company.countryCode),
            style: pw.TextStyle(font: font, fontSize: 8, color: isDiscount ? PdfColors.green : color),
          ),
        ],
      ),
    );
  }

  static pw.Widget _rowTotal(
    String label,
    double value,
    pw.Font font,
    pw.Font fontLabel, {
    bool isTotal = false,
    bool isDiscount = false,
    PdfColor? color,
    required CompanyModel company,
  }) {
    final defaultColor = isTotal ? PdfColors.blue800 : PdfColors.grey700;
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label, style: pw.TextStyle(font: fontLabel, fontSize: isTotal ? 11 : 9, color: color ?? defaultColor)),
          pw.Text(
            CurrencyFormatter.format(value, countryCode: company.countryCode),
            style: pw.TextStyle(
              font: isTotal ? fontLabel : font,
              fontSize: isTotal ? 11 : 9,
              color: isDiscount ? PdfColors.green : (color ?? defaultColor),
            ),
          ),
        ],
      ),
    );
  }

  static List<pw.Widget> _socialSection(_Images img, pw.Font fontSemiBold, AppLocalizations l) {
    final socialQrList = <(String, Uint8List, PdfColor)>[
      if (img.waQr != null) ('WhatsApp', img.waQr!, PdfColors.green600),
      if (img.igQr != null) ('Instagram', img.igQr!, PdfColors.pink400),
      if (img.fbQr != null) ('Facebook', img.fbQr!, PdfColors.blue600),
      if (img.ytQr != null) ('YouTube', img.ytQr!, PdfColors.red600),
    ];
    if (socialQrList.isEmpty) return [];
    return [
      pw.SizedBox(height: 12),
      pw.Center(child: pw.Text(l.connectWithUs, style: pw.TextStyle(font: fontSemiBold, fontSize: 9, color: PdfColors.grey600))),
      pw.SizedBox(height: 6),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.center,
        children: socialQrList.map((s) => pw.Padding(
          padding: const pw.EdgeInsets.symmetric(horizontal: 10),
          child: pw.Column(
            children: [
              pw.Text(s.$1, style: pw.TextStyle(font: fontSemiBold, fontSize: 8, color: s.$3)),
              pw.SizedBox(height: 4),
              pw.Image(pw.MemoryImage(s.$2), width: 70, height: 70),
            ],
          ),
        )).toList(),
      ),
    ];
  }

  static String _buildUpiUrl({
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

  static Future<Uint8List?> _generateQrImage(String data) async {
    try {
      final qrValidationResult = QrValidator.validate(
        data: data,
        version: QrVersions.auto,
        errorCorrectionLevel: QrErrorCorrectLevel.H,
      );
      if (qrValidationResult.status != QrValidationStatus.valid) return null;

      final painter = QrPainter.withQr(
        qr: qrValidationResult.qrCode!,
        color: const Color(0xFF000000),
        gapless: true,
      );

      final picData = await painter.toImageData(200);
      return picData?.buffer.asUint8List();
    } catch (e) {
      return null;
    }
  }
}

class _Fonts {
  final pw.Font regular;
  final pw.Font bold;
  final pw.Font semiBold;
  _Fonts({required this.regular, required this.bold, required this.semiBold});
}

class _Images {
  final pw.ImageProvider? logo;
  final Uint8List? upiQr;
  final Uint8List? waQr;
  final Uint8List? igQr;
  final Uint8List? fbQr;
  final Uint8List? ytQr;
  _Images({this.logo, this.upiQr, this.waQr, this.igQr, this.fbQr, this.ytQr});
}
