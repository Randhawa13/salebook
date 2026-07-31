enum InvoiceType {
  taxInvoice,
  proformaInvoice,
  quotation,
  deliveryChallan,
  creditNote,
  debitNote,
}

extension InvoiceTypeExtension on InvoiceType {
  String get label {
    switch (this) {
      case InvoiceType.taxInvoice:
        return 'Tax Invoice';
      case InvoiceType.proformaInvoice:
        return 'Proforma Invoice';
      case InvoiceType.quotation:
        return 'Quotation';
      case InvoiceType.deliveryChallan:
        return 'Delivery Challan';
      case InvoiceType.creditNote:
        return 'Credit Note';
      case InvoiceType.debitNote:
        return 'Debit Note';
    }
  }

  String get prefix {
    switch (this) {
      case InvoiceType.taxInvoice:
        return 'INV';
      case InvoiceType.proformaInvoice:
        return 'PI';
      case InvoiceType.quotation:
        return 'QT';
      case InvoiceType.deliveryChallan:
        return 'DC';
      case InvoiceType.creditNote:
        return 'CN';
      case InvoiceType.debitNote:
        return 'DN';
    }
  }
}
