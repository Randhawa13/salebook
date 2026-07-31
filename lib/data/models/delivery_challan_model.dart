import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import 'invoice_item_model.dart';

part 'delivery_challan_model.g.dart';

@HiveType(typeId: 15)
@JsonSerializable()
class DeliveryChallanModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String challanNumber;

  @HiveField(2)
  String customerId;

  @HiveField(3)
  String customerName;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  List<InvoiceItemModel> items;

  @HiveField(6)
  String? vehicleNumber;

  @HiveField(7)
  String? driverName;

  @HiveField(8)
  String? deliveryAddress;

  @HiveField(9)
  String status;

  @HiveField(10)
  String? invoiceId;

  @HiveField(11)
  DateTime createdAt;

  DeliveryChallanModel({
    required this.id,
    required this.challanNumber,
    required this.customerId,
    required this.customerName,
    required this.date,
    required this.items,
    this.vehicleNumber,
    this.driverName,
    this.deliveryAddress,
    this.status = 'Open',
    this.invoiceId,
    required this.createdAt,
  });

  factory DeliveryChallanModel.fromJson(Map<String, dynamic> json) =>
      _$DeliveryChallanModelFromJson(json);

  Map<String, dynamic> toJson() {
    final json = _$DeliveryChallanModelToJson(this);
    json['items'] = items.map((item) => item.toJson()).toList();
    return json;
  }
}
