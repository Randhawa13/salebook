// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stock_adjustment_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class StockAdjustmentModelAdapter extends TypeAdapter<StockAdjustmentModel> {
  @override
  final int typeId = 14;

  @override
  StockAdjustmentModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StockAdjustmentModel(
      id: fields[0] as String,
      productId: fields[1] as String,
      productName: fields[2] as String,
      quantity: fields[3] as double,
      type: fields[4] as String,
      reason: fields[5] as String,
      date: fields[6] as DateTime,
      stockBefore: fields[7] as double,
      stockAfter: fields[8] as double,
      createdAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, StockAdjustmentModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.productId)
      ..writeByte(2)
      ..write(obj.productName)
      ..writeByte(3)
      ..write(obj.quantity)
      ..writeByte(4)
      ..write(obj.type)
      ..writeByte(5)
      ..write(obj.reason)
      ..writeByte(6)
      ..write(obj.date)
      ..writeByte(7)
      ..write(obj.stockBefore)
      ..writeByte(8)
      ..write(obj.stockAfter)
      ..writeByte(9)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StockAdjustmentModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StockAdjustmentModel _$StockAdjustmentModelFromJson(
        Map<String, dynamic> json) =>
    StockAdjustmentModel(
      id: json['id'] as String,
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      type: json['type'] as String,
      reason: json['reason'] as String,
      date: DateTime.parse(json['date'] as String),
      stockBefore: (json['stockBefore'] as num).toDouble(),
      stockAfter: (json['stockAfter'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$StockAdjustmentModelToJson(
        StockAdjustmentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'productId': instance.productId,
      'productName': instance.productName,
      'quantity': instance.quantity,
      'type': instance.type,
      'reason': instance.reason,
      'date': instance.date.toIso8601String(),
      'stockBefore': instance.stockBefore,
      'stockAfter': instance.stockAfter,
      'createdAt': instance.createdAt.toIso8601String(),
    };
