// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debit_note_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DebitNoteModelAdapter extends TypeAdapter<DebitNoteModel> {
  @override
  final int typeId = 13;

  @override
  DebitNoteModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DebitNoteModel(
      id: fields[0] as String,
      debitNoteNumber: fields[1] as String,
      originalPurchaseId: fields[2] as String,
      originalPurchaseNumber: fields[3] as String,
      supplierName: fields[4] as String,
      date: fields[5] as DateTime,
      items: (fields[6] as List).cast<InvoiceItemModel>(),
      subTotal: fields[7] as double,
      totalCgst: fields[8] as double,
      totalSgst: fields[9] as double,
      totalIgst: fields[13] as double?,
      totalAmount: fields[10] as double,
      reason: fields[11] as String?,
      createdAt: fields[12] as DateTime,
      gstType: fields[14] as String?,
      totalVat: fields[15] as double,
      countryCode: fields[16] as String,
      currencyCode: fields[17] as String,
      taxRegimeCode: fields[18] as String,
    );
  }

  @override
  void write(BinaryWriter writer, DebitNoteModel obj) {
    writer
      ..writeByte(19)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.debitNoteNumber)
      ..writeByte(2)
      ..write(obj.originalPurchaseId)
      ..writeByte(3)
      ..write(obj.originalPurchaseNumber)
      ..writeByte(4)
      ..write(obj.supplierName)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.items)
      ..writeByte(7)
      ..write(obj.subTotal)
      ..writeByte(8)
      ..write(obj.totalCgst)
      ..writeByte(9)
      ..write(obj.totalSgst)
      ..writeByte(10)
      ..write(obj.totalAmount)
      ..writeByte(11)
      ..write(obj.reason)
      ..writeByte(12)
      ..write(obj.createdAt)
      ..writeByte(13)
      ..write(obj.totalIgst)
      ..writeByte(14)
      ..write(obj.gstType)
      ..writeByte(15)
      ..write(obj.totalVat)
      ..writeByte(16)
      ..write(obj.countryCode)
      ..writeByte(17)
      ..write(obj.currencyCode)
      ..writeByte(18)
      ..write(obj.taxRegimeCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DebitNoteModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DebitNoteModel _$DebitNoteModelFromJson(Map<String, dynamic> json) =>
    DebitNoteModel(
      id: json['id'] as String,
      debitNoteNumber: json['debitNoteNumber'] as String,
      originalPurchaseId: json['originalPurchaseId'] as String,
      originalPurchaseNumber: json['originalPurchaseNumber'] as String,
      supplierName: json['supplierName'] as String,
      date: DateTime.parse(json['date'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => InvoiceItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      subTotal: (json['subTotal'] as num).toDouble(),
      totalCgst: (json['totalCgst'] as num).toDouble(),
      totalSgst: (json['totalSgst'] as num).toDouble(),
      totalIgst: (json['totalIgst'] as num?)?.toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      reason: json['reason'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      gstType: json['gstType'] as String?,
      totalVat: (json['totalVat'] as num?)?.toDouble() ?? 0,
      countryCode: json['countryCode'] as String? ?? 'IN',
      currencyCode: json['currencyCode'] as String? ?? 'INR',
      taxRegimeCode: json['taxRegimeCode'] as String? ?? 'gst',
    );

Map<String, dynamic> _$DebitNoteModelToJson(DebitNoteModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'debitNoteNumber': instance.debitNoteNumber,
      'originalPurchaseId': instance.originalPurchaseId,
      'originalPurchaseNumber': instance.originalPurchaseNumber,
      'supplierName': instance.supplierName,
      'date': instance.date.toIso8601String(),
      'items': instance.items,
      'subTotal': instance.subTotal,
      'totalCgst': instance.totalCgst,
      'totalSgst': instance.totalSgst,
      'totalAmount': instance.totalAmount,
      'reason': instance.reason,
      'createdAt': instance.createdAt.toIso8601String(),
      'totalIgst': instance.totalIgst,
      'gstType': instance.gstType,
      'totalVat': instance.totalVat,
      'countryCode': instance.countryCode,
      'currencyCode': instance.currencyCode,
      'taxRegimeCode': instance.taxRegimeCode,
    };
