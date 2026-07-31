import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import '../../data/models/company_model.dart';
import '../../data/models/product_model.dart';
import '../../generated/app_localizations.dart';
import '../utils/currency_formatter.dart';

class RateCardPdfGenerator {
  RateCardPdfGenerator._();

  static Future<void> generateAndShare(List<ProductModel> products, CompanyModel company, AppLocalizations l) async {
    final pdf = await _buildPdf(products, company, l);
    final bytes = await pdf.save();
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/rate_card_${company.name}.pdf');
    await file.writeAsBytes(bytes);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Rate Card from ${company.name}',
    );
  }

  static Future<pw.Document> _buildPdf(List<ProductModel> products, CompanyModel company, AppLocalizations l) async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.interRegular();
    final fontBold = await PdfGoogleFonts.interBold();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(company.name.toUpperCase(), style: pw.TextStyle(font: fontBold, fontSize: 22, color: PdfColors.blue800)),
                    if (company.phone != null)
                      pw.Text('${l.phone}: ${company.phone}', style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey600)),
                    pw.SizedBox(height: 4),
                    pw.Text(l.rateCard, style: pw.TextStyle(font: fontBold, fontSize: 14, color: PdfColors.grey500)),
                    pw.SizedBox(height: 4),
                    pw.Text('${l.date}: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                        style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey500)),
                  ],
                ),
              ),
              pw.SizedBox(height: 20),
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
                columnWidths: {
                  0: const pw.FlexColumnWidth(0.5),
                  1: const pw.FlexColumnWidth(3),
                  2: const pw.FlexColumnWidth(1.5),
                  3: const pw.FlexColumnWidth(1.5),
                },
                children: [
                  pw.TableRow(
                    decoration: const pw.BoxDecoration(color: PdfColors.blue50),
                    children: [
                      _headerCell('#', fontBold),
                      _headerCell(l.productName, fontBold),
                      _headerCell('MRP', fontBold),
                      _headerCell('GST', fontBold),
                    ],
                  ),
                  ...products.asMap().entries.map((entry) {
                    final i = entry.key;
                    final p = entry.value;
                    return pw.TableRow(
                      children: [
                        _dataCell('${i + 1}', font),
                        _dataCell(p.name, font),
                        _dataCell(CurrencyFormatter.format(p.salePrice), font, align: pw.TextAlign.right),
                        _dataCell('${p.gstRate}%', font, align: pw.TextAlign.center),
                      ],
                    );
                  }),
                ],
              ),
              pw.Spacer(),
              pw.Center(
                child: pw.Text(
                  'Prices are subject to change without notice',
                  style: pw.TextStyle(font: font, fontSize: 9, color: PdfColors.grey400),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  static pw.Widget _headerCell(String text, pw.Font font) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(text, style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.blue800)),
    );
  }

  static pw.Widget _dataCell(String text, pw.Font font, {pw.TextAlign align = pw.TextAlign.left}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Text(text, style: pw.TextStyle(font: font, fontSize: 9), textAlign: align),
    );
  }
}
