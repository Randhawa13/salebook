import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'expense_model.g.dart';

@HiveType(typeId: 5)
@JsonSerializable()
class ExpenseModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  double amount;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String category;

  @HiveField(6)
  bool isGstExpense;

  @HiveField(7)
  double? gstAmount;

  @HiveField(8)
  String? gstin;

  @HiveField(9)
  String? vendorName;

  @HiveField(10)
  DateTime createdAt;

  ExpenseModel({
    required this.id,
    required this.title,
    this.description,
    required this.amount,
    required this.date,
    this.category = 'General',
    this.isGstExpense = false,
    this.gstAmount,
    this.gstin,
    this.vendorName,
    required this.createdAt,
  });

  factory ExpenseModel.fromJson(Map<String, dynamic> json) =>
      _$ExpenseModelFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseModelToJson(this);
}
