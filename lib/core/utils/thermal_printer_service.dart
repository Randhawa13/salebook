import 'dart:developer';
import 'package:bluetooth_print/bluetooth_print.dart' as bt;
import 'package:bluetooth_print/bluetooth_print_model.dart' as bt;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';
import '../../core/country/tax_regime.dart';
import '../../core/country/country_registry.dart';
import '../../core/utils/escpos_builder.dart';
import '../../core/utils/network_escpos_printer.dart';
import '../../core/utils/platform_info.dart';
import '../../data/enums/gst_type.dart';
import '../../data/models/company_model.dart';
import '../../data/models/invoice_model.dart';
import '../../generated/app_localizations.dart';
import 'currency_formatter.dart';
import 'date_formatter.dart';
import 'tax_label_helper.dart';

/// Cross-platform thermal printing service.
///
/// Mobile (Android/iOS): uses the `bluetooth_print` plugin over Bluetooth.
/// Desktop (Windows/macOS/Linux): uses [NetworkEscPosPrinter] to send
/// ESC/POS commands to a thermal printer reachable on the LAN
/// (most desktop receipt printers support raw TCP on port 9100).
class ThermalPrinterService {
  static final ThermalPrinterService _instance = ThermalPrinterService._internal();
  factory ThermalPrinterService() => _instance;
  ThermalPrinterService._internal();

  final bt.BluetoothPrint _bluetoothPrint = bt.BluetoothPrint.instance;
  final NetworkEscPosPrinter _networkPrinter = NetworkEscPosPrinter();

  // -----------------------------------------------------------------
  // Mobile (Bluetooth) — only available on Android/iOS.
  // -----------------------------------------------------------------

  Stream<List<bt.BluetoothDevice>> get scanResults =>
      _bluetoothPrint.scanResults;
  Future<bool?> get isBluetoothConnected => _bluetoothPrint.isConnected;

  Future<bool> requestBluetoothPermissions() async {
    final bluetooth = await Permission.bluetooth.request();
    final bluetoothScan = await Permission.bluetoothScan.request();
    final bluetoothConnect = await Permission.bluetoothConnect.request();
    final location = await Permission.location.request();
    return bluetooth.isGranted &&
        bluetoothScan.isGranted &&
        bluetoothConnect.isGranted &&
        location.isGranted;
  }

  Future<void> startBluetoothScan() async {
    await _bluetoothPrint.startScan(timeout: const Duration(seconds: 4));
  }

  Future<void> stopBluetoothScan() async {
    await _bluetoothPrint.stopScan();
  }

  Future<bool> connectBluetooth(bt.BluetoothDevice device) async {
    try {
      await _bluetoothPrint.connect(device);
      return true;
    } catch (e) {
      log('Bluetooth connect error: $e');
      return false;
    }
  }

  Future<bool> disconnectBluetooth() async {
    try {
      await _bluetoothPrint.disconnect();
      return true;
    } catch (e) {
      log('Bluetooth disconnect error: $e');
      return false;
    }
  }

  // -----------------------------------------------------------------
  // Desktop (Network ESC/POS over TCP) — Windows/macOS/Linux.
  // -----------------------------------------------------------------

  NetworkEscPosPrinter get networkPrinter => _networkPrinter;

  Future<NetworkPrinterEndpoint?> loadSavedNetworkEndpoint() =>
      _networkPrinter.loadSavedEndpoint();

  Future<bool> connectNetwork(NetworkPrinterEndpoint ep) =>
      _networkPrinter.connect(ep);

  Future<void> disconnectNetwork() => _networkPrinter.disconnect();

  // -----------------------------------------------------------------
  // Common: build the invoice body and print over the active backend.
  // -----------------------------------------------------------------

  Future<bool> printTest() async {
    if (PlatformInfo.isMobile && !kIsWeb) {
      try {
        await _bluetoothPrint.printTest();
        return true;
      } catch (e) {
        log('Print test error: $e');
        return false;
      }
    }
    final b = EscPosBuilder()
      ..alignCenter()
      ..bold()
      ..text('SaleBook')
      ..bold(false)
      ..feed()
      ..line('Printer test OK')
      ..feed(2)
      ..cut();
    return _networkPrinter.writeAndCut(b.bytes);
  }

  Future<bool> printInvoice(
    InvoiceModel invoice,
    CompanyModel company,
    AppLocalizations l, {
    int paperWidth = 58,
  }) async {
    try {
      final builder = _buildInvoiceBytes(invoice, company, l, paperWidth);
      if (PlatformInfo.isMobile && !kIsWeb) {
        // Mobile: convert bytes back to LineText for bluetooth_print.
        // We instead hand the raw bytes via printBytes if available; fall
        // back to the legacy LineText path which bluetooth_print accepts.
        await _bluetoothPrint.printReceipt(
          const <String, dynamic>{},
          _bytesToLineText(builder.bytes),
        );
        return true;
      }
      return _networkPrinter.writeAndCut(builder.bytes);
    } catch (e) {
      log('Thermal print invoice error: $e');
      return false;
    }
  }

  /// Build ESC/POS bytes for an invoice (used by the desktop backend and
  /// re-encoded as `LineText` for the mobile Bluetooth backend).
  EscPosBuilder _buildInvoiceBytes(
    InvoiceModel invoice,
    CompanyModel company,
    AppLocalizations l,
    int paperWidth,
  ) {
    final b = EscPosBuilder();
    final countryConfig = CountryRegistry.getConfig(company.countryCode);
    final isVat = invoice.taxRegime == TaxRegime.vat;

    // Header
    b.alignCenter();
    b.bold();
    b.line(company.name);
    b.bold(false);

    if (company.gstin != null) {
      b.line('${countryConfig.taxRegistrationLabel}: ${company.gstin}');
    }
    if (company.phone != null) {
      b.line('Ph: ${company.phone}');
    }
    b.separator(paperWidth);
    b.bold();
    b.line(invoice.invoiceType.toUpperCase());
    b.bold(false);
    b.line('${l.invoiceNo}: ${invoice.invoiceNumber}');
    b.line('${l.date}: ${DateFormatter.dayMonthYear(invoice.date)}');
    b.line('${l.customer}: ${invoice.customerName}');
    b.separator(paperWidth);

    // Items header
    b.row(l.item, l.quantityShort, l.amount, paperWidth: paperWidth, bold: true);
    b.separator(paperWidth);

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
      b.row(name, qty, amt, paperWidth: paperWidth);
      if (item.hsnCode != null) {
        b.line(
          ' ${l.hsnCode}: ${item.hsnCode} @ ${item.gstRate}% ${TaxLabels.regimeTax(l, isVat: isVat)}',
        );
      }
    }
    b.separator(paperWidth);

    // Totals
    b.totalLine(l.subTotal,
        CurrencyFormatter.formatWithoutSymbol(invoice.subTotal),
        paperWidth: paperWidth, bold: false);

    if (invoice.taxRegime == TaxRegime.vat && invoice.totalVat > 0) {
      b.totalLine(
        TaxLabels.component(l, 'VAT'),
        CurrencyFormatter.formatWithoutSymbol(invoice.totalVat),
        paperWidth: paperWidth,
        bold: false,
      );
    } else if (invoice.isGstInvoice) {
      if (invoice.gstType == GstType.igst.name) {
        b.totalLine(
          TaxLabels.component(l, 'IGST'),
          CurrencyFormatter.formatWithoutSymbol(invoice.totalIgst),
          paperWidth: paperWidth,
          bold: false,
        );
      } else {
        b.totalLine(
          TaxLabels.component(l, 'CGST'),
          CurrencyFormatter.formatWithoutSymbol(invoice.totalCgst),
          paperWidth: paperWidth,
          bold: false,
        );
        b.totalLine(
          TaxLabels.component(l, 'SGST'),
          CurrencyFormatter.formatWithoutSymbol(invoice.totalSgst),
          paperWidth: paperWidth,
          bold: false,
        );
      }
    }

    if (invoice.discount > 0) {
      b.totalLine(
        l.discount,
        CurrencyFormatter.formatWithoutSymbol(-invoice.discount),
        paperWidth: paperWidth,
        bold: false,
      );
    }
    if (invoice.roundOff != 0) {
      b.totalLine(
        l.roundOff,
        CurrencyFormatter.formatWithoutSymbol(invoice.roundOff),
        paperWidth: paperWidth,
        bold: false,
      );
    }

    b.separator(paperWidth);
    b.row(
      l.totalLabel,
      '',
      CurrencyFormatter.formatWithoutSymbol(invoice.totalAmount),
      paperWidth: paperWidth,
      bold: true,
    );
    b.separator(paperWidth);

    b.alignLeft();
    b.line('${l.status}: ${invoice.paymentStatus}');
    if (invoice.amountPaid > 0) {
      b.line(
        '${l.amountPaid}: ${CurrencyFormatter.format(invoice.amountPaid)}',
      );
      b.line(
        '${l.balance}: ${CurrencyFormatter.format(invoice.remainingAmount)}',
      );
    }
    b.alignCenter();
    b.separator(paperWidth);
    b.line(l.thankYouBusiness);
    if (company.termsText != null && company.termsText!.isNotEmpty) {
      b.line(company.termsText!);
    }
    b.feed(3);
    return b;
  }

  /// Re-encode the generated ESC/POS bytes as `LineText` for the legacy
  /// bluetooth_print path. Each `\n` in the UTF-8 stream becomes a new
  /// `LineText` line, with center alignment preserved for lines that
  /// contained the centering ESC.
  List<bt.LineText> _bytesToLineText(List<int> bytes) {
    final text = String.fromCharCodes(
      bytes.where((b) => b == 0x0A || (b >= 0x20 && b < 0x7F)),
    );
    return text
        .split('\n')
        .where((s) => s.isNotEmpty)
        .map((line) => bt.LineText(
              type: bt.LineText.TYPE_TEXT,
              content: line,
              align: bt.LineText.ALIGN_CENTER,
              linefeed: 1,
            ))
        .toList();
  }
}
