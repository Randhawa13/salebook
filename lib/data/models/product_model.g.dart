// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'product_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ProductModelAdapter extends TypeAdapter<ProductModel> {
  @override
  final int typeId = 2;

  @override
  ProductModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ProductModel(
      id: fields[0] as String,
      name: fields[1] as String,
      description: fields[2] as String?,
      hsnCode: fields[3] as String?,
      purchasePrice: fields[4] as double,
      salePrice: fields[5] as double,
      stockQuantity: fields[6] as double,
      unit: fields[7] as String,
      gstRate: fields[8] as double,
      barcode: fields[9] as String?,
      lowStockAlert: fields[10] as double,
      category: fields[11] as String?,
      createdAt: fields[12] as DateTime,
      updatedAt: fields[13] as DateTime,
      imagePath: fields[14] as String?,
      batchNumber: fields[15] as String?,
      expiryDate: fields[16] as DateTime?,
      vatRate: fields[17] as double,
    );
  }

  @override
  void write(BinaryWriter writer, ProductModel obj) {
    writer
      ..writeByte(18)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.description)
      ..writeByte(3)
      ..write(obj.hsnCode)
      ..writeByte(4)
      ..write(obj.purchasePrice)
      ..writeByte(5)
      ..write(obj.salePrice)
      ..writeByte(6)
      ..write(obj.stockQuantity)
      ..writeByte(7)
      ..write(obj.unit)
      ..writeByte(8)
      ..write(obj.gstRate)
      ..writeByte(9)
      ..write(obj.barcode)
      ..writeByte(10)
      ..write(obj.lowStockAlert)
      ..writeByte(11)
      ..write(obj.category)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.updatedAt)
      ..writeByte(14)
      ..write(obj.imagePath)
      ..writeByte(15)
      ..write(obj.batchNumber)
      ..writeByte(16)
      ..write(obj.expiryDate)
      ..writeByte(17)
      ..write(obj.vatRate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductModel _$ProductModelFromJson(Map<String, dynamic> json) => ProductModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      hsnCode: json['hsnCode'] as String?,
      purchasePrice: (json['purchasePrice'] as num).toDouble(),
      salePrice: (json['salePrice'] as num).toDouble(),
      stockQuantity: (json['stockQuantity'] as num?)?.toDouble() ?? 0,
      unit: json['unit'] as String? ?? 'PCS',
      gstRate: (json['gstRate'] as num?)?.toDouble() ?? 18.0,
      barcode: json['barcode'] as String?,
      lowStockAlert: (json['lowStockAlert'] as num?)?.toDouble() ?? 5,
      category: json['category'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      imagePath: json['imagePath'] as String?,
      batchNumber: json['batchNumber'] as String?,
      expiryDate: json['expiryDate'] == null
          ? null
          : DateTime.parse(json['expiryDate'] as String),
      vatRate: (json['vatRate'] as num?)?.toDouble() ?? 5.0,
    );

Map<String, dynamic> _$ProductModelToJson(ProductModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'description': instance.description,
      'hsnCode': instance.hsnCode,
      'purchasePrice': instance.purchasePrice,
      'salePrice': instance.salePrice,
      'stockQuantity': instance.stockQuantity,
      'unit': instance.unit,
      'gstRate': instance.gstRate,
      'barcode': instance.barcode,
      'lowStockAlert': instance.lowStockAlert,
      'category': instance.category,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'imagePath': instance.imagePath,
      'batchNumber': instance.batchNumber,
      'expiryDate': instance.expiryDate?.toIso8601String(),
      'vatRate': instance.vatRate,
    };
