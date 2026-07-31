import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/country/tax_regime.dart';
import 'invoice_item_model.dart';

part 'invoice_model.g.dart';

@HiveType(typeId: 4)
@JsonSerializable()
class InvoiceModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String invoiceNumber;

  @HiveField(2)
  String customerId;

  @HiveField(3)
  String customerName;

  @HiveField(4)
  String? customerGstin;

  @HiveField(5)
  DateTime date;

  @HiveField(6)
  DateTime? dueDate;

  @HiveField(7)
  List<InvoiceItemModel> items;

  @HiveField(8)
  double subTotal;

  @HiveField(9)
  double totalCgst;

  @HiveField(10)
  double totalSgst;

  @HiveField(11)
  double totalIgst;

  @HiveField(12)
  double totalAmount;

  @HiveField(13)
  double discount;

  @HiveField(14)
  double roundOff;

  @HiveField(15)
  String paymentStatus;

  @HiveField(16)
  double amountPaid;

  @HiveField(17)
  String? notes;

  @HiveField(18)
  bool isGstInvoice;

  @HiveField(19)
  String? upiTransactionId;

  @HiveField(20)
  DateTime createdAt;

  @HiveField(21)
  String invoiceType;

  @HiveField(22)
  String? poNumber;

  @HiveField(23)
  String? vehicleNumber;

  @HiveField(24)
  String? transportMode;

  @HiveField(25)
  String? ewayBillNumber;

  // Security fields
  @HiveField(26)
  bool isLocked;

  @HiveField(27)
  String? recordHash;

  @HiveField(28)
  DateTime? lockedAt;

  @HiveField(29)
  String? placeOfSupply;

  @HiveField(30)
  String? gstType;

  // UAE / multi-country support fields.
  @HiveField(31)
  double totalVat;

  @HiveField(32)
  String countryCode;

  @HiveField(33)
  String currencyCode;

  @HiveField(34)
  String taxRegimeCode;

  InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.customerId,
    required this.customerName,
    this.customerGstin,
    required this.date,
    this.dueDate,
    required this.items,
    required this.subTotal,
    required this.totalCgst,
    required this.totalSgst,
    required this.totalIgst,
    required this.totalAmount,
    this.discount = 0,
    this.roundOff = 0,
    this.paymentStatus = 'Unpaid',
    this.amountPaid = 0,
    this.notes,
    this.isGstInvoice = true,
    this.upiTransactionId,
    required this.createdAt,
    this.invoiceType = 'Tax Invoice',
    this.poNumber,
    this.vehicleNumber,
    this.transportMode,
    this.ewayBillNumber,
    this.isLocked = false,
    this.recordHash,
    this.lockedAt,
    this.placeOfSupply,
    this.gstType,
    this.totalVat = 0,
    this.countryCode = 'IN',
    this.currencyCode = 'INR',
    this.taxRegimeCode = 'gst',
  });

  TaxRegime get taxRegime => TaxRegimeExtension.fromCode(taxRegimeCode);

  @JsonKey(includeFromJson: false, includeToJson: false)
  double get remainingAmount => totalAmount - amountPaid;

  @JsonKey(includeFromJson: false, includeToJson: false)
  bool get isOverdue {
    if (paymentStatus == 'Paid') return false;
    if (dueDate == null) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  InvoiceModel copyWith({
    String? id,
    String? invoiceNumber,
    String? customerId,
    String? customerName,
    String? customerGstin,
    DateTime? date,
    DateTime? dueDate,
    List<InvoiceItemModel>? items,
    double? subTotal,
    double? totalCgst,
    double? totalSgst,
    double? totalIgst,
    double? totalAmount,
    double? discount,
    double? roundOff,
    String? paymentStatus,
    double? amountPaid,
    String? notes,
    bool? isGstInvoice,
    String? upiTransactionId,
    DateTime? createdAt,
    String? invoiceType,
    String? poNumber,
    String? vehicleNumber,
    String? transportMode,
    String? ewayBillNumber,
    bool? isLocked,
    String? recordHash,
    DateTime? lockedAt,
    String? placeOfSupply,
    String? gstType,
    double? totalVat,
    String? countryCode,
    String? currencyCode,
    String? taxRegimeCode,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerGstin: customerGstin ?? this.customerGstin,
      date: date ?? this.date,
      dueDate: dueDate ?? this.dueDate,
      items: items ?? this.items,
      subTotal: subTotal ?? this.subTotal,
      totalCgst: totalCgst ?? this.totalCgst,
      totalSgst: totalSgst ?? this.totalSgst,
      totalIgst: totalIgst ?? this.totalIgst,
      totalAmount: totalAmount ?? this.totalAmount,
      discount: discount ?? this.discount,
      roundOff: roundOff ?? this.roundOff,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      amountPaid: amountPaid ?? this.amountPaid,
      notes: notes ?? this.notes,
      isGstInvoice: isGstInvoice ?? this.isGstInvoice,
      upiTransactionId: upiTransactionId ?? this.upiTransactionId,
      createdAt: createdAt ?? this.createdAt,
      invoiceType: invoiceType ?? this.invoiceType,
      poNumber: poNumber ?? this.poNumber,
      vehicleNumber: vehicleNumber ?? this.vehicleNumber,
      transportMode: transportMode ?? this.transportMode,
      ewayBillNumber: ewayBillNumber ?? this.ewayBillNumber,
      isLocked: isLocked ?? this.isLocked,
      recordHash: recordHash ?? this.recordHash,
      lockedAt: lockedAt ?? this.lockedAt,
      placeOfSupply: placeOfSupply ?? this.placeOfSupply,
      gstType: gstType ?? this.gstType,
      totalVat: totalVat ?? this.totalVat,
      countryCode: countryCode ?? this.countryCode,
      currencyCode: currencyCode ?? this.currencyCode,
      taxRegimeCode: taxRegimeCode ?? this.taxRegimeCode,
    );
  }

  factory InvoiceModel.fromJson(Map<String, dynamic> json) =>
      _$InvoiceModelFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$InvoiceModelToJson(this);
    // json_serializable does not recursively serialize nested Hive objects,
    // so convert InvoiceItemModel instances to maps manually.
    json['items'] = items.map((item) => item.toJson()).toList();
    return json;
  }
}
