import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/country/tax_regime.dart';
import 'invoice_item_model.dart';

part 'credit_note_model.g.dart';

@HiveType(typeId: 12)
@JsonSerializable()
class CreditNoteModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String creditNoteNumber;

  @HiveField(2)
  String originalInvoiceId;

  @HiveField(3)
  String originalInvoiceNumber;

  @HiveField(4)
  String customerId;

  @HiveField(5)
  String customerName;

  @HiveField(6)
  DateTime date;

  @HiveField(7)
  List<InvoiceItemModel> items;

  @HiveField(8)
  double subTotal;

  @HiveField(9)
  double totalCgst;

  @HiveField(10)
  double totalSgst;

  @HiveField(11)
  double totalAmount;

  @HiveField(12)
  String? reason;

  @HiveField(13)
  DateTime createdAt;

  @HiveField(14)
  double? totalIgst;

  @HiveField(15)
  String? gstType;

  // UAE / multi-country support fields.
  @HiveField(16)
  double totalVat;

  @HiveField(17)
  String countryCode;

  @HiveField(18)
  String currencyCode;

  @HiveField(19)
  String taxRegimeCode;

  CreditNoteModel({
    required this.id,
    required this.creditNoteNumber,
    required this.originalInvoiceId,
    required this.originalInvoiceNumber,
    required this.customerId,
    required this.customerName,
    required this.date,
    required this.items,
    required this.subTotal,
    required this.totalCgst,
    required this.totalSgst,
    this.totalIgst,
    required this.totalAmount,
    this.reason,
    required this.createdAt,
    this.gstType,
    this.totalVat = 0,
    this.countryCode = 'IN',
    this.currencyCode = 'INR',
    this.taxRegimeCode = 'gst',
  });

  TaxRegime get taxRegime => TaxRegimeExtension.fromCode(taxRegimeCode);

  factory CreditNoteModel.fromJson(Map<String, dynamic> json) =>
      _$CreditNoteModelFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$CreditNoteModelToJson(this);
    json['items'] = items.map((item) => item.toJson()).toList();
    return json;
  }
}
