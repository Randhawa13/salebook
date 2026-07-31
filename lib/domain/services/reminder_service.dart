import 'dart:developer';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/local/database_service.dart';
import '../../data/models/invoice_model.dart';
import 'notification_service.dart';

class ReminderService {
  static final ReminderService _instance = ReminderService._internal();
  factory ReminderService() => _instance;
  ReminderService._internal();

  final _db = DatabaseService();
  final _notifications = LocalNotificationService();

  // SharedPreferences keys shared with the Settings "reminders" toggle.
  static const String _remindersEnabledKey = 'reminders_enabled';
  static const String _lowStockNotifiedKey = 'low_stock_notified_ids';
  static const String _reminderDaysKey = 'payment_reminder_days';
  static const String _lastOutstandingReminderKey =
      'last_outstanding_reminder_ms';

  /// Returns `true` when notifications are enabled in Settings (default on).
  Future<bool> _isEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_remindersEnabledKey) ?? true;
  }

  Future<void> scheduleInvoiceReminder(InvoiceModel invoice) async {
    if (!await _isEnabled()) return;
    if (invoice.dueDate == null) return;
    if (invoice.paymentStatus == 'Paid') return;

    final dueDate = invoice.dueDate!;
    final now = DateTime.now();

    // Schedule reminder 1 day before due date (if in future)
    final reminderDate = dueDate.subtract(const Duration(days: 1));
    if (reminderDate.isAfter(now)) {
      await _notifications.scheduleNotification(
        id: _reminderId(invoice.id, 'before'),
        title: 'Payment Due Tomorrow',
        body: '${invoice.customerName} - ${invoice.invoiceNumber}: ${invoice.remainingAmount.toStringAsFixed(2)}',
        scheduledDate: reminderDate,
        payload: 'invoice:${invoice.id}',
      );
    }

    // Schedule reminder on due date
    if (dueDate.isAfter(now) || _isSameDay(dueDate, now)) {
      await _notifications.scheduleNotification(
        id: _reminderId(invoice.id, 'due'),
        title: 'Payment Due Today',
        body: '${invoice.customerName} - ${invoice.invoiceNumber}: ${invoice.remainingAmount.toStringAsFixed(2)}',
        scheduledDate: DateTime(dueDate.year, dueDate.month, dueDate.day, 9, 0),
        payload: 'invoice:${invoice.id}',
      );
    }
  }

  Future<void> cancelInvoiceReminders(String invoiceId) async {
    await _notifications.cancelNotification(_reminderId(invoiceId, 'before'));
    await _notifications.cancelNotification(_reminderId(invoiceId, 'due'));
  }

  Future<void> rescheduleAllReminders() async {
    await _notifications.cancelAll();

    final invoices = _db.invoiceBox.values
        .where((i) => i.paymentStatus != 'Paid' && i.dueDate != null)
        .toList();

    for (final invoice in invoices) {
      await scheduleInvoiceReminder(invoice);
    }

    log('Rescheduled ${invoices.length} invoice reminders');
  }

  Future<void> checkAndNotifyOverdue() async {
    if (!await _isEnabled()) return;
    final overdueInvoices = _db.invoiceBox.values
        .where((i) => i.isOverdue && i.paymentStatus != 'Paid')
        .toList();

    for (final invoice in overdueInvoices) {
      await _notifications.showNotification(
        id: _reminderId(invoice.id, 'overdue'),
        title: 'Overdue Payment',
        body: '${invoice.customerName} - ${invoice.invoiceNumber} is overdue by ${DateTime.now().difference(invoice.dueDate!).inDays} days',
        payload: 'invoice:${invoice.id}',
      );
    }
  }

  /// Convenience entry point called on app launch. Reschedules invoice
  /// reminders and runs the overdue + low-stock + outstanding checks once.
  Future<void> runStartupChecks() async {
    await rescheduleAllReminders();
    await checkAndNotifyOverdue();
    await checkAndNotifyLowStock();
    await maybeNotifyOutstandingOnSchedule();
  }

  /// Configured outstanding-payment reminder interval in days (0 = off).
  Future<int> getReminderDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_reminderDaysKey) ?? 0;
  }

  Future<void> setReminderDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_reminderDaysKey, days);
  }

  /// Fires a notification summarizing outstanding (unpaid) payments.
  ///
  /// Pass [createdInvoiceNumber] when firing right after an invoice is created
  /// so the notification confirms the creation alongside the running total.
  Future<void> notifyOutstandingSummary({String? createdInvoiceNumber}) async {
    if (!await _isEnabled()) return;

    final unpaid = _db.invoiceBox.values
        .where((i) => i.paymentStatus != 'Paid')
        .toList();
    if (unpaid.isEmpty) return;

    final totalReceivable = unpaid.fold<double>(
      0,
      (sum, i) => sum + (i.totalAmount - i.amountPaid),
    );
    final count = unpaid.length;

    final company = _db.companyBox.isNotEmpty
        ? _db.companyBox.values.first
        : null;
    final formatted = CurrencyFormatter.format(
      totalReceivable,
      countryCode: company?.countryCode,
      currencySymbol: company?.currencySymbol,
    );

    final title = createdInvoiceNumber != null
        ? 'Invoice $createdInvoiceNumber created'
        : 'Pending Payments';
    final body = 'You have $count unpaid '
        'invoice${count == 1 ? '' : 's'} totaling $formatted pending.';

    await _notifications.showNotification(
      id: _outstandingId(),
      title: title,
      body: body,
      payload: 'outstanding',
      channelId: 'salebook_payments',
      channelName: 'Payment Reminders',
      channelDescription: 'Pending and unpaid payment reminders',
    );
  }

  /// Checked on app launch. If the user has configured a reminder interval and
  /// it has elapsed since the last outstanding reminder, fire another one.
  Future<void> maybeNotifyOutstandingOnSchedule() async {
    if (!await _isEnabled()) return;

    final days = await getReminderDays();
    if (days <= 0) return;

    final prefs = await SharedPreferences.getInstance();
    final lastMs = prefs.getInt(_lastOutstandingReminderKey) ?? 0;
    final last = DateTime.fromMillisecondsSinceEpoch(lastMs);
    if (DateTime.now().difference(last) < Duration(days: days)) return;

    await notifyOutstandingSummary();
    await prefs.setInt(
      _lastOutstandingReminderKey,
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  int _outstandingId() => 'outstanding_summary'.hashCode.abs();

  /// Scans inventory and notifies once per product that is at or below its
  /// low-stock threshold. A product is only re-alerted after its stock rises
  /// above the threshold and then falls again, so the user is not spammed.
  Future<void> checkAndNotifyLowStock() async {
    if (!await _isEnabled()) return;

    final products = _db.productBox.values.toList();
    final prefs = await SharedPreferences.getInstance();
    final notified =
        (prefs.getStringList(_lowStockNotifiedKey) ?? <String>[]).toSet();

    final stillLow = <String>{};

    for (final product in products) {
      final isLow = product.stockQuantity <= product.lowStockAlert;
      if (!isLow) continue;

      stillLow.add(product.id);

      // Only alert the first time a product enters the low-stock band.
      if (notified.contains(product.id)) continue;

      final body = product.stockQuantity <= 0
          ? '${product.name} is out of stock.'
          : '${product.name} is running low '
              '(${_formatQty(product.stockQuantity, product.unit)} left).';

      await _notifications.showStockNotification(
        id: _stockId(product.id),
        title: 'Low Stock Alert',
        body: body,
        payload: 'product:${product.id}',
      );
    }

    // Remember which products are currently low so we don't repeat the alert.
    await prefs.setStringList(_lowStockNotifiedKey, stillLow.toList());
  }

  String _formatQty(double qty, String unit) {
    final q = qty == qty.toInt()
        ? qty.toInt().toString()
        : qty.toStringAsFixed(1);
    return '$q $unit';
  }

  int _stockId(String productId) =>
      'lowstock_$productId'.hashCode.abs();

  int _reminderId(String invoiceId, String type) {
    // Generate a stable int ID from string hash
    return '${invoiceId}_$type'.hashCode.abs();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
