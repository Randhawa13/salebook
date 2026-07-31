import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../data/models/invoice_model.dart';

class ShareService {
  ShareService._();

  static Future<void> shareInvoiceText({
    required String customerName,
    required String customerPhone,
    required String invoiceNumber,
    required double totalAmount,
    required double remainingAmount,
    required String? upiUrl,
    required String companyName,
    required String currencySymbol,
    required String countryCode,
  }) async {
    final StringBuffer message = StringBuffer();
    message.writeln('Hi $customerName,');
    message.writeln();
    message.writeln('Here is your invoice from $companyName:');
    message.writeln('Invoice No: $invoiceNumber');
    message.writeln('Amount: $currencySymbol${totalAmount.toStringAsFixed(2)}');
    if (remainingAmount > 0) {
      message.writeln('Balance Due: $currencySymbol${remainingAmount.toStringAsFixed(2)}');
    }
    if (upiUrl != null && upiUrl.isNotEmpty && countryCode == 'IN') {
      message.writeln();
      message.writeln('Pay instantly via UPI:');
      message.writeln(upiUrl);
    }
    message.writeln();
    message.writeln('Thank you for your business!');

    await Share.share(
      message.toString(),
      subject: 'Invoice $invoiceNumber from $companyName',
    );
  }

  static Future<void> shareOnWhatsApp({
    required String phone,
    required String message,
    String countryCode = 'IN',
  }) async {
    // Remove any non-digit characters and ensure country code
    String cleanPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (countryCode == 'IN' && !cleanPhone.startsWith('91') && cleanPhone.length == 10) {
      cleanPhone = '91$cleanPhone';
    }

    final url = 'https://wa.me/$cleanPhone?text=${Uri.encodeComponent(message)}';
    final uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch WhatsApp');
    }
  }

  static Future<void> shareInvoiceViaWhatsApp({
    required String customerName,
    required String customerPhone,
    required String invoiceNumber,
    required double totalAmount,
    required double remainingAmount,
    required String? upiUrl,
    required String companyName,
    required String currencySymbol,
    required String countryCode,
  }) async {
    final StringBuffer message = StringBuffer();
    message.writeln('Hi $customerName,');
    message.writeln();
    message.writeln('Here is your invoice from *$companyName*:');
    message.writeln('*Invoice No:* $invoiceNumber');
    message.writeln('*Amount:* $currencySymbol${totalAmount.toStringAsFixed(2)}');
    if (remainingAmount > 0) {
      message.writeln('*Balance Due:* $currencySymbol${remainingAmount.toStringAsFixed(2)}');
    }
    if (upiUrl != null && upiUrl.isNotEmpty && countryCode == 'IN') {
      message.writeln();
      message.writeln('Pay instantly via UPI 👇');
      message.writeln(upiUrl);
    }
    message.writeln();
    message.writeln('Thank you for your business! 🙏');

    await shareOnWhatsApp(phone: customerPhone, message: message.toString(), countryCode: countryCode);
  }

  static Future<void> shareFile(String filePath, {String? text}) async {
    await Share.shareXFiles(
      [XFile(filePath)],
      text: text,
    );
  }

  static Future<String> saveInvoiceToFile(InvoiceModel invoice, Uint8List bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${invoice.invoiceNumber}.pdf');
    await file.writeAsBytes(bytes);
    return file.path;
  }
}
