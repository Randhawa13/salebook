import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../data/models/company_model.dart';
import '../../data/models/invoice_model.dart';
import '../../core/country/country_registry.dart';
import '../../core/country/tax_regime.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/utils/tax_label_helper.dart';
import '../../generated/app_localizations.dart';

class CsvExportService {
  CsvExportService._();

  static Future<void> exportInvoices(
    List<InvoiceModel> invoices, {
    CompanyModel? company,
    required AppLocalizations l,
  }) async {
    final StringBuffer csv = StringBuffer();

    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    final isVat = (company?.taxRegime ?? countryConfig.defaultTaxRegime) == TaxRegime.vat;

    // Headers
    csv.writeln(
      'Invoice No,Date,Customer,${countryConfig.taxRegistrationLabel},Items,Sub Total,${isVat ? TaxLabels.component(l, 'VAT') : '${TaxLabels.component(l, 'CGST')},${TaxLabels.component(l, 'SGST')},${TaxLabels.component(l, 'IGST')}'},Discount,Total,Paid,Balance,Status',
    );

    // Data
    for (final inv in invoices) {
      final taxPart = isVat
          ? '${inv.totalVat.toStringAsFixed(2)}'
          : '${inv.totalCgst.toStringAsFixed(2)},${inv.totalSgst.toStringAsFixed(2)},${inv.totalIgst.toStringAsFixed(2)}';
      csv.writeln(
        '"${inv.invoiceNumber}",'
        '"${DateFormatter.dayMonthYear(inv.date)}",'
        '"${_escapeCsv(inv.customerName)}",'
        '"${inv.customerGstin ?? ''}",'
        '${inv.items.length},'
        '${inv.subTotal.toStringAsFixed(2)},'
        '$taxPart,'
        '${inv.discount.toStringAsFixed(2)},'
        '${inv.totalAmount.toStringAsFixed(2)},'
        '${inv.amountPaid.toStringAsFixed(2)},'
        '${inv.remainingAmount.toStringAsFixed(2)},'
        '${inv.paymentStatus}',
      );
    }

    await _saveAndShare(csv.toString(), 'SaleBook_Invoices', 'csv');
  }

  static Future<void> exportProducts(List<dynamic> products) async {
    final StringBuffer csv = StringBuffer();
    csv.writeln('Name,HSN,Purchase Price,Sale Price,Stock,Unit,Tax %,Barcode');

    for (final p in products) {
      csv.writeln(
        '"${_escapeCsv(p.name)}",'
        '"${p.hsnCode ?? ''}",'
        '${p.purchasePrice.toStringAsFixed(2)},'
        '${p.salePrice.toStringAsFixed(2)},'
        '${p.stockQuantity.toStringAsFixed(0)},'
        '${p.unit},'
        '${p.gstRate.toStringAsFixed(0)},'
        '"${p.barcode ?? ''}"',
      );
    }

    await _saveAndShare(csv.toString(), 'SaleBook_Products', 'csv');
  }

  static Future<void> exportCustomers(
    List<dynamic> customers, {
    CompanyModel? company,
  }) async {
    final StringBuffer csv = StringBuffer();
    final countryConfig = CountryRegistry.getConfig(company?.countryCode);
    csv.writeln('Name,Phone,Email,${countryConfig.taxRegistrationLabel},Address,Balance');

    for (final c in customers) {
      csv.writeln(
        '"${_escapeCsv(c.name)}",'
        '"${c.phone ?? ''}",'
        '"${c.email ?? ''}",'
        '"${(c.countryCode == 'IN' ? c.gstin : c.taxRegistrationNumber) ?? ''}",'
        '"${_escapeCsv(c.address ?? '')}",'
        '${c.balance.toStringAsFixed(2)}',
      );
    }

    await _saveAndShare(csv.toString(), 'SaleBook_Customers', 'csv');
  }

  static String _escapeCsv(String value) {
    return value.replaceAll('"', '""');
  }

  static Future<void> _saveAndShare(String content, String baseName, String ext) async {
    final dir = await getTemporaryDirectory();
    final fileName = '${baseName}_${DateTime.now().millisecondsSinceEpoch}.$ext';
    final filePath = '${dir.path}/$fileName';
    final file = File(filePath);
    await file.writeAsString(content);

    await Share.shareXFiles(
      [XFile(filePath)],
      text: '$baseName Export',
    );
  }
}
