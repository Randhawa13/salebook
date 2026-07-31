import 'dart:developer';
import 'package:bluetooth_print/bluetooth_print.dart';
import 'package:bluetooth_print/bluetooth_print_model.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/country/tax_regime.dart';
import '../../core/country/country_registry.dart';
import '../../data/enums/gst_type.dart';
import '../../data/models/company_model.dart';
import '../../data/models/invoice_model.dart';
import '../../generated/app_localizations.dart';
import 'currency_formatter.dart';
import 'date_formatter.dart';
import 'tax_label_helper.dart';

class ThermalPrinterService {
  static final ThermalPrinterService _instance = ThermalPrinterService._internal();
  factory ThermalPrinterService() => _instance;
  ThermalPrinterService._internal();

  final BluetoothPrint _bluetoothPrint = BluetoothPrint.instance;

  Stream<List<BluetoothDevice>> get scanResults => _bluetoothPrint.scanResults;
  Future<bool?> get isConnected => _bluetoothPrint.isConnected;

  Future<bool> requestPermissions() async {
    final bluetooth = await Permission.bluetooth.request();
    final bluetoothScan = await Permission.bluetoothScan.request();
    final bluetoothConnect = await Permission.bluetoothConnect.request();
    final location = await Permission.location.request();

    return bluetooth.isGranted &&
        bluetoothScan.isGranted &&
        bluetoothConnect.isGranted &&
        location.isGranted;
  }

  Future<void> startScan() async {
    await _bluetoothPrint.startScan(timeout: const Duration(seconds: 4));
  }

  Future<void> stopScan() async {
    await _bluetoothPrint.stopScan();
  }

  Future<bool> connect(BluetoothDevice device) async {
    try {
      await _bluetoothPrint.connect(device);
      return true;
    } catch (e) {
      log('Bluetooth connect error: $e');
      return false;
    }
  }

  Future<bool> disconnect() async {
    try {
      await _bluetoothPrint.disconnect();
      return true;
    } catch (e) {
      log('Bluetooth disconnect error: $e');
      return false;
    }
  }

  Future<bool> printTest() async {
    try {
      await _bluetoothPrint.printTest();
      return true;
    } catch (e) {
      log('Print test error: $e');
      return false;
    }
  }

  Future<bool> printInvoice(InvoiceModel invoice, CompanyModel company, AppLocalizations l, {int paperWidth = 58}) async {
    try {
      final config = <String, dynamic>{};
      final lines = <LineText>[];
      final countryConfig = CountryRegistry.getConfig(company.countryCode);
      final isVat = invoice.taxRegime == TaxRegime.vat;

      // Header
      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: company.name,
        weight: 1,
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      if (company.gstin != null) {
        lines.add(LineText(
          type: LineText.TYPE_TEXT,
          content: '${countryConfig.taxRegistrationLabel}: ${company.gstin}',
          align: LineText.ALIGN_CENTER,
          linefeed: 1,
        ));
      }

      if (company.phone != null) {
        lines.add(LineText(
          type: LineText.TYPE_TEXT,
          content: 'Ph: ${company.phone}',
          align: LineText.ALIGN_CENTER,
          linefeed: 1,
        ));
      }

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '-------------------------------',
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: invoice.invoiceType.toUpperCase(),
        weight: 1,
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '${l.invoiceNo}: ${invoice.invoiceNumber}',
        align: LineText.ALIGN_LEFT,
        linefeed: 1,
      ));

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '${l.date}: ${DateFormatter.dayMonthYear(invoice.date)}',
        align: LineText.ALIGN_LEFT,
        linefeed: 1,
      ));

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '${l.customer}: ${invoice.customerName}',
        align: LineText.ALIGN_LEFT,
        linefeed: 1,
      ));

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '-------------------------------',
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      // Items header
      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: _padColumns(l.item, l.quantityShort, l.amount, paperWidth),
        weight: 1,
        align: LineText.ALIGN_LEFT,
        linefeed: 1,
      ));

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '-------------------------------',
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      // Items
      final nameLimit = paperWidth <= 58 ? 12 : 20;
      for (final item in invoice.items) {
        final name = item.productName.length > nameLimit
            ? '${item.productName.substring(0, nameLimit)}..'
            : item.productName;
        final qty = item.quantity == item.quantity.toInt()
            ? item.quantity.toInt().toString()
            : item.quantity.toStringAsFixed(1);
        final amt = CurrencyFormatter.formatWithoutSymbol(item.totalAmount);

        lines.add(LineText(
          type: LineText.TYPE_TEXT,
          content: _padColumns(name, qty, amt, paperWidth),
          align: LineText.ALIGN_LEFT,
          linefeed: 1,
        ));

        if (item.hsnCode != null) {
          lines.add(LineText(
            type: LineText.TYPE_TEXT,
            content: ' ${l.hsnCode}: ${item.hsnCode} @ ${item.gstRate}% ${TaxLabels.regimeTax(l, isVat: isVat)}',
            align: LineText.ALIGN_LEFT,
            linefeed: 1,
          ));
        }
      }

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '-------------------------------',
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      // Totals
      lines.add(_buildTotalLine(l.subTotal, invoice.subTotal, paperWidth));

      if (invoice.taxRegime == TaxRegime.vat && invoice.totalVat > 0) {
        lines.add(_buildTotalLine(TaxLabels.component(l, 'VAT'), invoice.totalVat, paperWidth));
      } else if (invoice.isGstInvoice) {
        if (invoice.gstType == GstType.igst.name) {
          lines.add(_buildTotalLine(TaxLabels.component(l, 'IGST'), invoice.totalIgst, paperWidth));
        } else {
          lines.add(_buildTotalLine(TaxLabels.component(l, 'CGST'), invoice.totalCgst, paperWidth));
          lines.add(_buildTotalLine(TaxLabels.component(l, 'SGST'), invoice.totalSgst, paperWidth));
        }
      }

      if (invoice.discount > 0) {
        lines.add(_buildTotalLine(l.discount, -invoice.discount, paperWidth));
      }

      if (invoice.roundOff != 0) {
        lines.add(_buildTotalLine(l.roundOff, invoice.roundOff, paperWidth));
      }

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '-------------------------------',
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: _padColumns(l.totalLabel, '', CurrencyFormatter.formatWithoutSymbol(invoice.totalAmount), paperWidth),
        weight: 1,
        align: LineText.ALIGN_LEFT,
        linefeed: 1,
      ));

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '-------------------------------',
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      // Payment status
      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '${l.status}: ${invoice.paymentStatus}',
        align: LineText.ALIGN_LEFT,
        linefeed: 1,
      ));

      if (invoice.amountPaid > 0) {
        lines.add(LineText(
          type: LineText.TYPE_TEXT,
          content: '${l.amountPaid}: ${CurrencyFormatter.format(invoice.amountPaid)}',
          align: LineText.ALIGN_LEFT,
          linefeed: 1,
        ));
        lines.add(LineText(
          type: LineText.TYPE_TEXT,
          content: '${l.balance}: ${CurrencyFormatter.format(invoice.remainingAmount)}',
          align: LineText.ALIGN_LEFT,
          linefeed: 1,
        ));
      }

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '-------------------------------',
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      // Footer
      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: l.thankYouBusiness,
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      if (company.termsText != null && company.termsText!.isNotEmpty) {
        lines.add(LineText(
          type: LineText.TYPE_TEXT,
          content: company.termsText!,
          align: LineText.ALIGN_CENTER,
          linefeed: 1,
        ));
      }

      lines.add(LineText(
        type: LineText.TYPE_TEXT,
        content: '\n\n',
        align: LineText.ALIGN_CENTER,
        linefeed: 1,
      ));

      await _bluetoothPrint.printReceipt(config, lines);
      return true;
    } catch (e) {
      log('Thermal print invoice error: $e');
      return false;
    }
  }

  String _padColumns(String left, String mid, String right, int paperWidth) {
    // 58mm ~ 32 chars, 80mm ~ 48 chars
    final maxChars = paperWidth <= 58 ? 32 : 48;
    final midVal = mid.isEmpty ? '' : mid.padLeft(4);
    final rightVal = right.padLeft(10);
    final available = maxChars - midVal.length - rightVal.length - 2;
    final leftTrimmed = left.length > available ? left.substring(0, available) : left.padRight(available);
    return '$leftTrimmed $midVal $rightVal';
  }

  LineText _buildTotalLine(String label, double value, int paperWidth) {
    final maxChars = paperWidth <= 58 ? 32 : 48;
    final val = CurrencyFormatter.formatWithoutSymbol(value);
    final padLen = maxChars - label.length - val.length - 1;
    final padding = padLen > 0 ? ' ' * padLen : ' ';
    return LineText(
      type: LineText.TYPE_TEXT,
      content: '$label:$padding$val',
      align: LineText.ALIGN_LEFT,
      linefeed: 1,
    );
  }
}
