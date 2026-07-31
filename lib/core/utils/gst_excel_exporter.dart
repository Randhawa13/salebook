import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/invoice_model.dart';
import '../../data/models/purchase_invoice_model.dart';

class GstExcelExporter {
  GstExcelExporter._();

  static Future<String> exportGstr1({
    required List<InvoiceModel> invoices,
    required String companyName,
    required String? companyGstin,
    required int year,
    required int month,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['GSTR-1'];

    // Header
    sheet.appendRow([
      TextCellValue('GSTR-1 Return'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([
      TextCellValue('Company: $companyName'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    if (companyGstin != null) {
      sheet.appendRow([
        TextCellValue('GSTIN: $companyGstin'),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
        TextCellValue(''),
      ]);
    }
    sheet.appendRow([
      TextCellValue('Period: ${_monthName(month)} $year'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
    ]);
    sheet.appendRow([TextCellValue('')]);

    // Column headers
    sheet.appendRow([
      TextCellValue('Invoice No'),
      TextCellValue('Date'),
      TextCellValue('Customer Name'),
      TextCellValue('Customer GSTIN'),
      TextCellValue('Place of Supply'),
      TextCellValue('HSN Code'),
      TextCellValue('Taxable Value'),
      TextCellValue('CGST'),
      TextCellValue('SGST'),
      TextCellValue('IGST'),
      TextCellValue('Total Amount'),
    ]);

    double totalTaxable = 0;
    double totalCgst = 0;
    double totalSgst = 0;
    double totalIgst = 0;
    double totalAmount = 0;

    final filtered = invoices.where((i) {
      return i.date.year == year && i.date.month == month && i.isGstInvoice;
    }).toList();

    for (final inv in filtered) {
      for (final item in inv.items) {
        sheet.appendRow([
          TextCellValue(inv.invoiceNumber),
          TextCellValue('${_formatDate(inv.date)}'),
          TextCellValue(inv.customerName),
          TextCellValue(inv.customerGstin ?? ''),
          TextCellValue(''),
          TextCellValue(item.hsnCode ?? ''),
          DoubleCellValue(item.amount),
          DoubleCellValue(item.cgst),
          DoubleCellValue(item.sgst),
          DoubleCellValue(item.igst),
          DoubleCellValue(item.totalAmount),
        ]);
      }

      totalTaxable += inv.subTotal;
      totalCgst += inv.totalCgst;
      totalSgst += inv.totalSgst;
      totalIgst += inv.totalIgst;
      totalAmount += inv.totalAmount;
    }

    sheet.appendRow([TextCellValue('')]);
    sheet.appendRow([
      TextCellValue('TOTAL'),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      TextCellValue(''),
      DoubleCellValue(totalTaxable),
      DoubleCellValue(totalCgst),
      DoubleCellValue(totalSgst),
      DoubleCellValue(totalIgst),
      DoubleCellValue(totalAmount),
    ]);

    final fileName = 'GSTR1_${_monthName(month)}_${year}_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(excel.encode()!);

    await Share.shareXFiles([XFile(file.path)], text: 'GSTR-1 Export for ${_monthName(month)} $year');

    return file.path;
  }

  static Future<String> exportGstr3b({
    required List<InvoiceModel> salesInvoices,
    required List<PurchaseInvoiceModel> purchaseInvoices,
    required String companyName,
    required String? companyGstin,
    required int year,
    required int month,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['GSTR-3B Summary'];

    // Header
    sheet.appendRow([TextCellValue('GSTR-3B Summary')]);
    sheet.appendRow([TextCellValue('Company: $companyName')]);
    if (companyGstin != null) sheet.appendRow([TextCellValue('GSTIN: $companyGstin')]);
    sheet.appendRow([TextCellValue('Period: ${_monthName(month)} $year')]);
    sheet.appendRow([TextCellValue('')]);

    // Outward supplies (Sales)
    final sales = salesInvoices.where((i) => i.date.year == year && i.date.month == month && i.isGstInvoice);
    final totalSalesTaxable = sales.fold(0.0, (s, i) => s + i.subTotal);
    final totalSalesCgst = sales.fold(0.0, (s, i) => s + i.totalCgst);
    final totalSalesSgst = sales.fold(0.0, (s, i) => s + i.totalSgst);
    final totalSalesIgst = sales.fold(0.0, (s, i) => s + i.totalIgst);

    // Inward supplies (Purchases)
    final purchases = purchaseInvoices.where((i) => i.date.year == year && i.date.month == month && i.isGstInvoice);
    final totalPurchaseTaxable = purchases.fold(0.0, (s, i) => s + i.subTotal);
    final totalPurchaseCgst = purchases.fold(0.0, (s, i) => s + i.totalCgst);
    final totalPurchaseSgst = purchases.fold(0.0, (s, i) => s + i.totalSgst);
    final totalPurchaseIgst = purchases.fold(0.0, (s, i) => s + i.totalIgst);

    sheet.appendRow([TextCellValue('3.1 Tax on outward and reverse charge inward supplies')]);
    sheet.appendRow([TextCellValue('Nature of Supplies'), TextCellValue('Total Taxable Value'), TextCellValue('Integrated Tax'), TextCellValue('Central Tax'), TextCellValue('State/UT Tax')]);
    sheet.appendRow([TextCellValue('(a) Outward taxable supplies (other than zero rated, nil rated and exempted)'), DoubleCellValue(totalSalesTaxable), DoubleCellValue(totalSalesIgst), DoubleCellValue(totalSalesCgst), DoubleCellValue(totalSalesSgst)]);
    sheet.appendRow([TextCellValue('(b) Outward taxable supplies (zero rated)'), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0)]);
    sheet.appendRow([TextCellValue('(c) Other outward supplies (nil rated, exempted)'), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0)]);
    sheet.appendRow([TextCellValue('(d) Inward supplies (liable to reverse charge)'), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0)]);
    sheet.appendRow([TextCellValue('(e) Non-GST outward supplies'), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0)]);
    sheet.appendRow([TextCellValue('')]);

    sheet.appendRow([TextCellValue('4. Eligible ITC (Input Tax Credit)')]);
    sheet.appendRow([TextCellValue('Details'), TextCellValue('Integrated Tax'), TextCellValue('Central Tax'), TextCellValue('State/UT Tax')]);
    sheet.appendRow([TextCellValue('(A) ITC Available'), DoubleCellValue(totalPurchaseIgst), DoubleCellValue(totalPurchaseCgst), DoubleCellValue(totalPurchaseSgst)]);
    sheet.appendRow([TextCellValue('   (1) Import of goods'), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0)]);
    sheet.appendRow([TextCellValue('   (2) Import of services'), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0)]);
    sheet.appendRow([TextCellValue('   (3) Inward supplies liable to reverse charge'), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0)]);
    sheet.appendRow([TextCellValue('   (4) Inward supplies from ISD'), DoubleCellValue(0), DoubleCellValue(0), DoubleCellValue(0)]);
    sheet.appendRow([TextCellValue('   (5) All other ITC'), DoubleCellValue(totalPurchaseIgst), DoubleCellValue(totalPurchaseCgst), DoubleCellValue(totalPurchaseSgst)]);
    sheet.appendRow([TextCellValue('')]);

    sheet.appendRow([TextCellValue('Summary')]);
    sheet.appendRow([TextCellValue('Output Tax Liability'), DoubleCellValue(totalSalesIgst + totalSalesCgst + totalSalesSgst)]);
    sheet.appendRow([TextCellValue('Input Tax Credit'), DoubleCellValue(totalPurchaseIgst + totalPurchaseCgst + totalPurchaseSgst)]);
    sheet.appendRow([TextCellValue('Net Tax Payable'), DoubleCellValue(
      (totalSalesIgst + totalSalesCgst + totalSalesSgst) -
      (totalPurchaseIgst + totalPurchaseCgst + totalPurchaseSgst),
    )]);

    final fileName = 'GSTR3B_${_monthName(month)}_${year}_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(excel.encode()!);

    await Share.shareXFiles([XFile(file.path)], text: 'GSTR-3B Summary for ${_monthName(month)} $year');

    return file.path;
  }

  static String _monthName(int month) {
    const names = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return names[month];
  }

  static String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
