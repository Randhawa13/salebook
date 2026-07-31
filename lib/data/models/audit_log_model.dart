import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'audit_log_model.g.dart';

@HiveType(typeId: 16)
@JsonSerializable()
class AuditLogModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String action; // CREATE_INVOICE, DELETE_INVOICE, UPDATE_INVOICE, DELETE_PRODUCT, etc.

  @HiveField(2)
  String entityType; // Invoice, Product, Customer, Purchase, Expense

  @HiveField(3)
  String entityId;

  @HiveField(4)
  String? entityName; // invoice number, product name, etc.

  @HiveField(5)
  String? oldValue; // JSON of old state (for updates)

  @HiveField(6)
  String? newValue; // JSON of new state

  @HiveField(7)
  DateTime timestamp;

  @HiveField(8)
  double? amount; // for financial records

  AuditLogModel({
    required this.id,
    required this.action,
    required this.entityType,
    required this.entityId,
    this.entityName,
    this.oldValue,
    this.newValue,
    required this.timestamp,
    this.amount,
  });

  factory AuditLogModel.fromJson(Map<String, dynamic> json) =>
      _$AuditLogModelFromJson(json);

  Map<String, dynamic> toJson() => _$AuditLogModelToJson(this);
}
