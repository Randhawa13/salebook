// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_item_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InvoiceItemModelAdapter extends TypeAdapter<InvoiceItemModel> {
  @override
  final int typeId = 3;

  @override
  InvoiceItemModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return InvoiceItemModel(
      productId: fields[0] as String,
      productName: fields[1] as String,
      quantity: fields[2] as double,
      rate: fields[3] as double,
      gstRate: fields[4] as double,
      amount: fields[5] as double,
      cgst: fields[6] as double,
      sgst: fields[7] as double,
      igst: fields[8] as double,
      totalAmount: fields[9] as double,
      hsnCode: fields[10] as String?,
      discount: fields[11] as double,
      vatAmount: fields[12] as double,
      vatRate: fields[13] as double,
      taxAmount: fields[14] as double,
      taxRate: fields[15] as double,
    );
  }

  @override
  void write(BinaryWriter writer, InvoiceItemModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.productId)
      ..writeByte(1)
      ..write(obj.productName)
      ..writeByte(2)
      ..write(obj.quantity)
      ..writeByte(3)
      ..write(obj.rate)
      ..writeByte(4)
      ..write(obj.gstRate)
      ..writeByte(5)
      ..write(obj.amount)
      ..writeByte(6)
      ..write(obj.cgst)
      ..writeByte(7)
      ..write(obj.sgst)
      ..writeByte(8)
      ..write(obj.igst)
      ..writeByte(9)
      ..write(obj.totalAmount)
      ..writeByte(10)
      ..write(obj.hsnCode)
      ..writeByte(11)
      ..write(obj.discount)
      ..writeByte(12)
      ..write(obj.vatAmount)
      ..writeByte(13)
      ..write(obj.vatRate)
      ..writeByte(14)
      ..write(obj.taxAmount)
      ..writeByte(15)
      ..write(obj.taxRate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceItemModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvoiceItemModel _$InvoiceItemModelFromJson(Map<String, dynamic> json) =>
    InvoiceItemModel(
      productId: json['productId'] as String,
      productName: json['productName'] as String,
      quantity: (json['quantity'] as num).toDouble(),
      rate: (json['rate'] as num).toDouble(),
      gstRate: (json['gstRate'] as num).toDouble(),
      amount: (json['amount'] as num).toDouble(),
      cgst: (json['cgst'] as num).toDouble(),
      sgst: (json['sgst'] as num).toDouble(),
      igst: (json['igst'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      hsnCode: json['hsnCode'] as String?,
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      vatAmount: (json['vatAmount'] as num?)?.toDouble() ?? 0,
      vatRate: (json['vatRate'] as num?)?.toDouble() ?? 5.0,
      taxAmount: (json['taxAmount'] as num?)?.toDouble() ?? 0,
      taxRate: (json['taxRate'] as num?)?.toDouble() ?? 0,
    );

Map<String, dynamic> _$InvoiceItemModelToJson(InvoiceItemModel instance) =>
    <String, dynamic>{
      'productId': instance.productId,
      'productName': instance.productName,
      'quantity': instance.quantity,
      'rate': instance.rate,
      'gstRate': instance.gstRate,
      'amount': instance.amount,
      'cgst': instance.cgst,
      'sgst': instance.sgst,
      'igst': instance.igst,
      'totalAmount': instance.totalAmount,
      'hsnCode': instance.hsnCode,
      'discount': instance.discount,
      'vatAmount': instance.vatAmount,
      'vatRate': instance.vatRate,
      'taxAmount': instance.taxAmount,
      'taxRate': instance.taxRate,
    };
