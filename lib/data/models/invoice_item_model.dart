import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'invoice_item_model.g.dart';

@HiveType(typeId: 3)
@JsonSerializable()
class InvoiceItemModel extends HiveObject {
  @HiveField(0)
  String productId;

  @HiveField(1)
  String productName;

  @HiveField(2)
  double quantity;

  @HiveField(3)
  double rate;

  @HiveField(4)
  double gstRate;

  @HiveField(5)
  double amount;

  @HiveField(6)
  double cgst;

  @HiveField(7)
  double sgst;

  @HiveField(8)
  double igst;

  @HiveField(9)
  double totalAmount;

  @HiveField(10)
  String? hsnCode;

  @HiveField(11)
  double discount;

  // UAE / multi-country support fields.
  @HiveField(12)
  double vatAmount;

  @HiveField(13)
  double vatRate;

  @HiveField(14)
  double taxAmount;

  @HiveField(15)
  double taxRate;

  InvoiceItemModel({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.rate,
    required this.gstRate,
    required this.amount,
    required this.cgst,
    required this.sgst,
    required this.igst,
    required this.totalAmount,
    this.hsnCode,
    this.discount = 0,
    this.vatAmount = 0,
    this.vatRate = 5.0,
    this.taxAmount = 0,
    this.taxRate = 0,
  });

  InvoiceItemModel copyWith({
    String? productId,
    String? productName,
    double? quantity,
    double? rate,
    double? gstRate,
    double? amount,
    double? cgst,
    double? sgst,
    double? igst,
    double? totalAmount,
    String? hsnCode,
    double? discount,
    double? vatAmount,
    double? vatRate,
    double? taxAmount,
    double? taxRate,
  }) {
    return InvoiceItemModel(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      rate: rate ?? this.rate,
      gstRate: gstRate ?? this.gstRate,
      amount: amount ?? this.amount,
      cgst: cgst ?? this.cgst,
      sgst: sgst ?? this.sgst,
      igst: igst ?? this.igst,
      totalAmount: totalAmount ?? this.totalAmount,
      hsnCode: hsnCode ?? this.hsnCode,
      discount: discount ?? this.discount,
      vatAmount: vatAmount ?? this.vatAmount,
      vatRate: vatRate ?? this.vatRate,
      taxAmount: taxAmount ?? this.taxAmount,
      taxRate: taxRate ?? this.taxRate,
    );
  }

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) =>
      _$InvoiceItemModelFromJson(json);

  Map<String, dynamic> toJson() => _$InvoiceItemModelToJson(this);
}
