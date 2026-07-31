import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'product_model.g.dart';

@HiveType(typeId: 2)
@JsonSerializable()
class ProductModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String? hsnCode;

  @HiveField(4)
  double purchasePrice;

  @HiveField(5)
  double salePrice;

  @HiveField(6)
  double stockQuantity;

  @HiveField(7)
  String unit;

  @HiveField(8)
  double gstRate;

  @HiveField(9)
  String? barcode;

  @HiveField(10)
  double lowStockAlert;

  @HiveField(11)
  String? category;

  @HiveField(12)
  DateTime createdAt;

  @HiveField(13)
  DateTime updatedAt;

  @HiveField(14)
  String? imagePath;

  @HiveField(15)
  String? batchNumber;

  @HiveField(16)
  DateTime? expiryDate;

  // UAE / multi-country support fields.
  @HiveField(17)
  double vatRate;

  ProductModel({
    required this.id,
    required this.name,
    this.description,
    this.hsnCode,
    required this.purchasePrice,
    required this.salePrice,
    this.stockQuantity = 0,
    this.unit = 'PCS',
    this.gstRate = 18.0,
    this.barcode,
    this.lowStockAlert = 5,
    this.category,
    required this.createdAt,
    required this.updatedAt,
    this.imagePath,
    this.batchNumber,
    this.expiryDate,
    this.vatRate = 5.0,
  });

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    String? hsnCode,
    double? purchasePrice,
    double? salePrice,
    double? stockQuantity,
    String? unit,
    double? gstRate,
    String? barcode,
    double? lowStockAlert,
    String? category,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? imagePath,
    String? batchNumber,
    DateTime? expiryDate,
    double? vatRate,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      hsnCode: hsnCode ?? this.hsnCode,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      salePrice: salePrice ?? this.salePrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      unit: unit ?? this.unit,
      gstRate: gstRate ?? this.gstRate,
      barcode: barcode ?? this.barcode,
      lowStockAlert: lowStockAlert ?? this.lowStockAlert,
      category: category ?? this.category,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      imagePath: imagePath ?? this.imagePath,
      batchNumber: batchNumber ?? this.batchNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      vatRate: vatRate ?? this.vatRate,
    );
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      _$ProductModelFromJson(json);

  Map<String, dynamic> toJson() => _$ProductModelToJson(this);
}
