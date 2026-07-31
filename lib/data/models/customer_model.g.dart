// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CustomerModelAdapter extends TypeAdapter<CustomerModel> {
  @override
  final int typeId = 1;

  @override
  CustomerModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CustomerModel(
      id: fields[0] as String,
      name: fields[1] as String,
      phone: fields[2] as String?,
      email: fields[3] as String?,
      address: fields[4] as String?,
      gstin: fields[5] as String?,
      balance: fields[6] as double,
      createdAt: fields[7] as DateTime,
      updatedAt: fields[8] as DateTime,
      state: fields[9] as String?,
      city: fields[10] as String?,
      pincode: fields[11] as String?,
      isSupplier: fields[12] as bool,
      countryCode: fields[13] as String,
      taxRegistrationNumber: fields[14] as String?,
      emirate: fields[15] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CustomerModel obj) {
    writer
      ..writeByte(16)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.phone)
      ..writeByte(3)
      ..write(obj.email)
      ..writeByte(4)
      ..write(obj.address)
      ..writeByte(5)
      ..write(obj.gstin)
      ..writeByte(6)
      ..write(obj.balance)
      ..writeByte(7)
      ..write(obj.createdAt)
      ..writeByte(8)
      ..write(obj.updatedAt)
      ..writeByte(9)
      ..write(obj.state)
      ..writeByte(10)
      ..write(obj.city)
      ..writeByte(11)
      ..write(obj.pincode)
      ..writeByte(12)
      ..write(obj.isSupplier)
      ..writeByte(13)
      ..write(obj.countryCode)
      ..writeByte(14)
      ..write(obj.taxRegistrationNumber)
      ..writeByte(15)
      ..write(obj.emirate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CustomerModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerModel _$CustomerModelFromJson(Map<String, dynamic> json) =>
    CustomerModel(
      id: json['id'] as String,
      name: json['name'] as String,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      address: json['address'] as String?,
      gstin: json['gstin'] as String?,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      state: json['state'] as String?,
      city: json['city'] as String?,
      pincode: json['pincode'] as String?,
      isSupplier: json['isSupplier'] as bool? ?? false,
      countryCode: json['countryCode'] as String? ?? 'IN',
      taxRegistrationNumber: json['taxRegistrationNumber'] as String?,
      emirate: json['emirate'] as String?,
    );

Map<String, dynamic> _$CustomerModelToJson(CustomerModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'phone': instance.phone,
      'email': instance.email,
      'address': instance.address,
      'gstin': instance.gstin,
      'balance': instance.balance,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'state': instance.state,
      'city': instance.city,
      'pincode': instance.pincode,
      'isSupplier': instance.isSupplier,
      'countryCode': instance.countryCode,
      'taxRegistrationNumber': instance.taxRegistrationNumber,
      'emirate': instance.emirate,
    };
