enum PaymentStatus {
  paid,
  unpaid,
  partial,
  overdue,
}

extension PaymentStatusExtension on PaymentStatus {
  String get label {
    switch (this) {
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.unpaid:
        return 'Unpaid';
      case PaymentStatus.partial:
        return 'Partial';
      case PaymentStatus.overdue:
        return 'Overdue';
    }
  }

  String get value {
    switch (this) {
      case PaymentStatus.paid:
        return 'Paid';
      case PaymentStatus.unpaid:
        return 'Unpaid';
      case PaymentStatus.partial:
        return 'Partial';
      case PaymentStatus.overdue:
        return 'Overdue';
    }
  }

  static PaymentStatus fromString(String status) {
    switch (status) {
      case 'Paid':
        return PaymentStatus.paid;
      case 'Partial':
        return PaymentStatus.partial;
      case 'Overdue':
        return PaymentStatus.overdue;
      default:
        return PaymentStatus.unpaid;
    }
  }
}
