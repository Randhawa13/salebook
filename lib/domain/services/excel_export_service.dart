import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/company_model.dart';
import '../../data/models/invoice_model.dart';
import '../../core/country/country_registry.dart';
import '../../core/country/tax_regime.dart';
import '../../core/utils/date_formatter.dart';

class ExcelExportService {
  ExcelExportService._();

  static Future<void> exportInvoices(
    List<InvoiceModel> invoices, {
    CompanyModel? company,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Invoices'];

    // Header style
    final headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
    );

    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final isVat = (company?.taxRegime ?? countryConfig.defaultTaxRegime) == TaxRegime.vat;

    // Headers
    final headers = [
      'Invoice No',
      'Date',
      'Customer',
      countryConfig.taxRegistrationLabel,
      'Items Count',
      'Sub Total',
      if (isVat) 'VAT' else 'CGST',
      if (!isVat) 'SGST',
      if (!isVat) 'IGST',
      'Discount',
      'Round Off',
      'Total',
      'Paid',
      'Balance',
      'Status',
      'Notes',
    ];

    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
        ..value = TextCellValue(headers[i])
        ..cellStyle = headerStyle;
    }

    // Data rows
    for (int rowIndex = 0; rowIndex < invoices.length; rowIndex++) {
      final inv = invoices[rowIndex];
      final row = rowIndex + 1;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
          TextCellValue(inv.invoiceNumber);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row)).value =
          TextCellValue(DateFormatter.dayMonthYear(inv.date));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row)).value =
          TextCellValue(inv.customerName);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row)).value =
          TextCellValue(inv.customerGstin ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row)).value =
          TextCellValue(inv.items.length.toString());
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row)).value =
          TextCellValue(inv.subTotal.toStringAsFixed(2));
      if (isVat) {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row)).value =
            TextCellValue(inv.totalVat.toStringAsFixed(2));
      } else {
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row)).value =
            TextCellValue(inv.totalCgst.toStringAsFixed(2));
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: row)).value =
            TextCellValue(inv.totalSgst.toStringAsFixed(2));
        sheet.cell(CellIndex.indexByColumnRow(columnIndex: 8, rowIndex: row)).value =
            TextCellValue(inv.totalIgst.toStringAsFixed(2));
      }
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: isVat ? 7 : 9, rowIndex: row)).value =
          TextCellValue(inv.discount.toStringAsFixed(2));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: isVat ? 8 : 10, rowIndex: row)).value =
          TextCellValue(inv.roundOff.toStringAsFixed(2));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: isVat ? 9 : 11, rowIndex: row)).value =
          TextCellValue(inv.totalAmount.toStringAsFixed(2));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: isVat ? 10 : 12, rowIndex: row)).value =
          TextCellValue(inv.amountPaid.toStringAsFixed(2));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: isVat ? 11 : 13, rowIndex: row)).value =
          TextCellValue(inv.remainingAmount.toStringAsFixed(2));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: isVat ? 12 : 14, rowIndex: row)).value =
          TextCellValue(inv.paymentStatus);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: isVat ? 13 : 15, rowIndex: row)).value =
          TextCellValue(inv.notes ?? '');
    }

    // Auto fit columns
    for (int i = 0; i < headers.length; i++) {
      sheet.setColumnWidth(i, 18);
    }
    sheet.setColumnWidth(2, 24);

    final dir = await getTemporaryDirectory();
    final fileName = 'SaleBook_Invoices_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(excel.encode()!);

    await Share.shareXFiles(
      [XFile(filePath)],
      text: 'SaleBook Invoice Export',
    );
  }

  static Future<void> exportProducts(List<dynamic> products) async {
    final excel = Excel.createExcel();
    final sheet = excel['Products'];

    final headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
    );

    final headers = [
      'Name', 'HSN', 'Purchase Price', 'Sale Price', 'Stock', 'Unit', 'Tax %', 'Barcode'
    ];

    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
        ..value = TextCellValue(headers[i])
        ..cellStyle = headerStyle;
    }

    for (int rowIndex = 0; rowIndex < products.length; rowIndex++) {
      final p = products[rowIndex];
      final row = rowIndex + 1;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
          TextCellValue(p.name);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row)).value =
          TextCellValue(p.hsnCode ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row)).value =
          TextCellValue(p.purchasePrice.toStringAsFixed(2));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row)).value =
          TextCellValue(p.salePrice.toStringAsFixed(2));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row)).value =
          TextCellValue(p.stockQuantity.toStringAsFixed(0));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row)).value =
          TextCellValue(p.unit);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 6, rowIndex: row)).value =
          TextCellValue(p.gstRate.toStringAsFixed(0));
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: row)).value =
          TextCellValue(p.barcode ?? '');
    }

    final dir = await getTemporaryDirectory();
    final fileName = 'SaleBook_Products_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(excel.encode()!);

    await Share.shareXFiles(
      [XFile(filePath)],
      text: 'SaleBook Product Export',
    );
  }

  static Future<void> exportCustomers(
    List<dynamic> customers, {
    CompanyModel? company,
  }) async {
    final excel = Excel.createExcel();
    final sheet = excel['Customers'];

    final headerStyle = CellStyle(
      bold: true,
      horizontalAlign: HorizontalAlign.Center,
    );

    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final headers = [
      'Name',
      'Phone',
      'Email',
      countryConfig.taxRegistrationLabel,
      'Address',
      'Balance',
    ];

    for (int i = 0; i < headers.length; i++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0))
        ..value = TextCellValue(headers[i])
        ..cellStyle = headerStyle;
    }

    for (int rowIndex = 0; rowIndex < customers.length; rowIndex++) {
      final c = customers[rowIndex];
      final row = rowIndex + 1;

      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value =
          TextCellValue(c.name);
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 1, rowIndex: row)).value =
          TextCellValue(c.phone ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: row)).value =
          TextCellValue(c.email ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 3, rowIndex: row)).value =
          TextCellValue((c.countryCode == 'IN' ? c.gstin : c.taxRegistrationNumber) ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 4, rowIndex: row)).value =
          TextCellValue(c.address ?? '');
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: 5, rowIndex: row)).value =
          TextCellValue(c.balance.toStringAsFixed(2));
    }

    final dir = await getTemporaryDirectory();
    final fileName = 'SaleBook_Customers_${DateTime.now().millisecondsSinceEpoch}.xlsx';
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);
    await file.writeAsBytes(excel.encode()!);

    await Share.shareXFiles(
      [XFile(filePath)],
      text: 'SaleBook Customer Export',
    );
  }
}
