// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_challan_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class DeliveryChallanModelAdapter extends TypeAdapter<DeliveryChallanModel> {
  @override
  final int typeId = 15;

  @override
  DeliveryChallanModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return DeliveryChallanModel(
      id: fields[0] as String,
      challanNumber: fields[1] as String,
      customerId: fields[2] as String,
      customerName: fields[3] as String,
      date: fields[4] as DateTime,
      items: (fields[5] as List).cast<InvoiceItemModel>(),
      vehicleNumber: fields[6] as String?,
      driverName: fields[7] as String?,
      deliveryAddress: fields[8] as String?,
      status: fields[9] as String,
      invoiceId: fields[10] as String?,
      createdAt: fields[11] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, DeliveryChallanModel obj) {
    writer
      ..writeByte(12)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.challanNumber)
      ..writeByte(2)
      ..write(obj.customerId)
      ..writeByte(3)
      ..write(obj.customerName)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.items)
      ..writeByte(6)
      ..write(obj.vehicleNumber)
      ..writeByte(7)
      ..write(obj.driverName)
      ..writeByte(8)
      ..write(obj.deliveryAddress)
      ..writeByte(9)
      ..write(obj.status)
      ..writeByte(10)
      ..write(obj.invoiceId)
      ..writeByte(11)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DeliveryChallanModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

DeliveryChallanModel _$DeliveryChallanModelFromJson(
        Map<String, dynamic> json) =>
    DeliveryChallanModel(
      id: json['id'] as String,
      challanNumber: json['challanNumber'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String,
      date: DateTime.parse(json['date'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => InvoiceItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      vehicleNumber: json['vehicleNumber'] as String?,
      driverName: json['driverName'] as String?,
      deliveryAddress: json['deliveryAddress'] as String?,
      status: json['status'] as String? ?? 'Open',
      invoiceId: json['invoiceId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$DeliveryChallanModelToJson(
        DeliveryChallanModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'challanNumber': instance.challanNumber,
      'customerId': instance.customerId,
      'customerName': instance.customerName,
      'date': instance.date.toIso8601String(),
      'items': instance.items,
      'vehicleNumber': instance.vehicleNumber,
      'driverName': instance.driverName,
      'deliveryAddress': instance.deliveryAddress,
      'status': instance.status,
      'invoiceId': instance.invoiceId,
      'createdAt': instance.createdAt.toIso8601String(),
    };
