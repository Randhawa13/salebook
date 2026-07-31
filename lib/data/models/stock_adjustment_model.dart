import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'stock_adjustment_model.g.dart';

@HiveType(typeId: 14)
@JsonSerializable()
class StockAdjustmentModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String productId;

  @HiveField(2)
  String productName;

  @HiveField(3)
  double quantity;

  @HiveField(4)
  String type;

  @HiveField(5)
  String reason;

  @HiveField(6)
  DateTime date;

  @HiveField(7)
  double stockBefore;

  @HiveField(8)
  double stockAfter;

  @HiveField(9)
  DateTime createdAt;

  StockAdjustmentModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.type,
    required this.reason,
    required this.date,
    required this.stockBefore,
    required this.stockAfter,
    required this.createdAt,
  });

  factory StockAdjustmentModel.fromJson(Map<String, dynamic> json) =>
      _$StockAdjustmentModelFromJson(json);

  Map<String, dynamic> toJson() => _$StockAdjustmentModelToJson(this);
}
