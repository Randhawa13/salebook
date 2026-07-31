// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credit_note_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CreditNoteModelAdapter extends TypeAdapter<CreditNoteModel> {
  @override
  final int typeId = 12;

  @override
  CreditNoteModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CreditNoteModel(
      id: fields[0] as String,
      creditNoteNumber: fields[1] as String,
      originalInvoiceId: fields[2] as String,
      originalInvoiceNumber: fields[3] as String,
      customerId: fields[4] as String,
      customerName: fields[5] as String,
      date: fields[6] as DateTime,
      items: (fields[7] as List).cast<InvoiceItemModel>(),
      subTotal: fields[8] as double,
      totalCgst: fields[9] as double,
      totalSgst: fields[10] as double,
      totalIgst: fields[14] as double?,
      totalAmount: fields[11] as double,
      reason: fields[12] as String?,
      createdAt: fields[13] as DateTime,
      gstType: fields[15] as String?,
      totalVat: fields[16] as double,
      countryCode: fields[17] as String,
      currencyCode: fields[18] as String,
      taxRegimeCode: fields[19] as String,
    );
  }

  @override
  void write(BinaryWriter writer, CreditNoteModel obj) {
    writer
      ..writeByte(20)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.creditNoteNumber)
      ..writeByte(2)
      ..write(obj.originalInvoiceId)
      ..writeByte(3)
      ..write(obj.originalInvoiceNumber)
      ..writeByte(4)
      ..write(obj.customerId)
      ..writeByte(5)
      ..write(obj.customerName)
      ..writeByte(6)
      ..write(obj.date)
      ..writeByte(7)
      ..write(obj.items)
      ..writeByte(8)
      ..write(obj.subTotal)
      ..writeByte(9)
      ..write(obj.totalCgst)
      ..writeByte(10)
      ..write(obj.totalSgst)
      ..writeByte(11)
      ..write(obj.totalAmount)
      ..writeByte(12)
      ..write(obj.reason)
      ..writeByte(13)
      ..write(obj.createdAt)
      ..writeByte(14)
      ..write(obj.totalIgst)
      ..writeByte(15)
      ..write(obj.gstType)
      ..writeByte(16)
      ..write(obj.totalVat)
      ..writeByte(17)
      ..write(obj.countryCode)
      ..writeByte(18)
      ..write(obj.currencyCode)
      ..writeByte(19)
      ..write(obj.taxRegimeCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CreditNoteModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreditNoteModel _$CreditNoteModelFromJson(Map<String, dynamic> json) =>
    CreditNoteModel(
      id: json['id'] as String,
      creditNoteNumber: json['creditNoteNumber'] as String,
      originalInvoiceId: json['originalInvoiceId'] as String,
      originalInvoiceNumber: json['originalInvoiceNumber'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String,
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

Map<String, dynamic> _$CreditNoteModelToJson(CreditNoteModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'creditNoteNumber': instance.creditNoteNumber,
      'originalInvoiceId': instance.originalInvoiceId,
      'originalInvoiceNumber': instance.originalInvoiceNumber,
      'customerId': instance.customerId,
      'customerName': instance.customerName,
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
