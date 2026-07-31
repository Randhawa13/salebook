import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/country/tax_regime.dart';
import 'invoice_item_model.dart';

part 'purchase_invoice_model.g.dart';

@HiveType(typeId: 11)
@JsonSerializable()
class PurchaseInvoiceModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String invoiceNumber;

  @HiveField(2)
  String supplierName;

  @HiveField(3)
  String? supplierGstin;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  List<InvoiceItemModel> items;

  @HiveField(6)
  double subTotal;

  @HiveField(7)
  double totalCgst;

  @HiveField(8)
  double totalSgst;

  @HiveField(9)
  double totalIgst;

  @HiveField(10)
  double totalAmount;

  @HiveField(11)
  double discount;

  @HiveField(12)
  double roundOff;

  @HiveField(13)
  String paymentStatus;

  @HiveField(14)
  double amountPaid;

  @HiveField(15)
  String? notes;

  @HiveField(16)
  bool isGstInvoice;

  @HiveField(17)
  DateTime createdAt;

  @HiveField(18)
  String? placeOfSupply;

  @HiveField(19)
  String? gstType;

  // UAE / multi-country support fields.
  @HiveField(20)
  double totalVat;

  @HiveField(21)
  String countryCode;

  @HiveField(22)
  String currencyCode;

  @HiveField(23)
  String taxRegimeCode;

  PurchaseInvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.supplierName,
    this.supplierGstin,
    required this.date,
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
    required this.createdAt,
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
    return DateTime.now().isAfter(date.add(const Duration(days: 30)));
  }

  PurchaseInvoiceModel copyWith({
    String? id,
    String? invoiceNumber,
    String? supplierName,
    String? supplierGstin,
    DateTime? date,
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
    DateTime? createdAt,
    String? placeOfSupply,
    String? gstType,
    double? totalVat,
    String? countryCode,
    String? currencyCode,
    String? taxRegimeCode,
  }) {
    return PurchaseInvoiceModel(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      supplierName: supplierName ?? this.supplierName,
      supplierGstin: supplierGstin ?? this.supplierGstin,
      date: date ?? this.date,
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
      createdAt: createdAt ?? this.createdAt,
      placeOfSupply: placeOfSupply ?? this.placeOfSupply,
      gstType: gstType ?? this.gstType,
      totalVat: totalVat ?? this.totalVat,
      countryCode: countryCode ?? this.countryCode,
      currencyCode: currencyCode ?? this.currencyCode,
      taxRegimeCode: taxRegimeCode ?? this.taxRegimeCode,
    );
  }

  factory PurchaseInvoiceModel.fromJson(Map<String, dynamic> json) =>
      _$PurchaseInvoiceModelFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$PurchaseInvoiceModelToJson(this);
    json['items'] = items.map((item) => item.toJson()).toList();
    return json;
  }
}
