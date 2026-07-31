import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/country/tax_regime.dart';
import 'invoice_item_model.dart';

part 'debit_note_model.g.dart';

@HiveType(typeId: 13)
@JsonSerializable()
class DebitNoteModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String debitNoteNumber;

  @HiveField(2)
  String originalPurchaseId;

  @HiveField(3)
  String originalPurchaseNumber;

  @HiveField(4)
  String supplierName;

  @HiveField(5)
  DateTime date;

  @HiveField(6)
  List<InvoiceItemModel> items;

  @HiveField(7)
  double subTotal;

  @HiveField(8)
  double totalCgst;

  @HiveField(9)
  double totalSgst;

  @HiveField(10)
  double totalAmount;

  @HiveField(11)
  String? reason;

  @HiveField(12)
  DateTime createdAt;

  @HiveField(13)
  double? totalIgst;

  @HiveField(14)
  String? gstType;

  // UAE / multi-country support fields.
  @HiveField(15)
  double totalVat;

  @HiveField(16)
  String countryCode;

  @HiveField(17)
  String currencyCode;

  @HiveField(18)
  String taxRegimeCode;

  DebitNoteModel({
    required this.id,
    required this.debitNoteNumber,
    required this.originalPurchaseId,
    required this.originalPurchaseNumber,
    required this.supplierName,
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

  factory DebitNoteModel.fromJson(Map<String, dynamic> json) =>
      _$DebitNoteModelFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$DebitNoteModelToJson(this);
    json['items'] = items.map((item) => item.toJson()).toList();
    return json;
  }
}
