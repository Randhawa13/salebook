// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase_invoice_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class PurchaseInvoiceModelAdapter extends TypeAdapter<PurchaseInvoiceModel> {
  @override
  final int typeId = 11;

  @override
  PurchaseInvoiceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return PurchaseInvoiceModel(
      id: fields[0] as String,
      invoiceNumber: fields[1] as String,
      supplierName: fields[2] as String,
      supplierGstin: fields[3] as String?,
      date: fields[4] as DateTime,
      items: (fields[5] as List).cast<InvoiceItemModel>(),
      subTotal: fields[6] as double,
      totalCgst: fields[7] as double,
      totalSgst: fields[8] as double,
      totalIgst: fields[9] as double,
      totalAmount: fields[10] as double,
      discount: fields[11] as double,
      roundOff: fields[12] as double,
      paymentStatus: fields[13] as String,
      amountPaid: fields[14] as double,
      notes: fields[15] as String?,
      isGstInvoice: fields[16] as bool,
      createdAt: fields[17] as DateTime,
      placeOfSupply: fields[18] as String?,
      gstType: fields[19] as String?,
      totalVat: fields[20] as double,
      countryCode: fields[21] as String,
      currencyCode: fields[22] as String,
      taxRegimeCode: fields[23] as String,
    );
  }

  @override
  void write(BinaryWriter writer, PurchaseInvoiceModel obj) {
    writer
      ..writeByte(24)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.invoiceNumber)
      ..writeByte(2)
      ..write(obj.supplierName)
      ..writeByte(3)
      ..write(obj.supplierGstin)
      ..writeByte(4)
      ..write(obj.date)
      ..writeByte(5)
      ..write(obj.items)
      ..writeByte(6)
      ..write(obj.subTotal)
      ..writeByte(7)
      ..write(obj.totalCgst)
      ..writeByte(8)
      ..write(obj.totalSgst)
      ..writeByte(9)
      ..write(obj.totalIgst)
      ..writeByte(10)
      ..write(obj.totalAmount)
      ..writeByte(11)
      ..write(obj.discount)
      ..writeByte(12)
      ..write(obj.roundOff)
      ..writeByte(13)
      ..write(obj.paymentStatus)
      ..writeByte(14)
      ..write(obj.amountPaid)
      ..writeByte(15)
      ..write(obj.notes)
      ..writeByte(16)
      ..write(obj.isGstInvoice)
      ..writeByte(17)
      ..write(obj.createdAt)
      ..writeByte(18)
      ..write(obj.placeOfSupply)
      ..writeByte(19)
      ..write(obj.gstType)
      ..writeByte(20)
      ..write(obj.totalVat)
      ..writeByte(21)
      ..write(obj.countryCode)
      ..writeByte(22)
      ..write(obj.currencyCode)
      ..writeByte(23)
      ..write(obj.taxRegimeCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PurchaseInvoiceModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PurchaseInvoiceModel _$PurchaseInvoiceModelFromJson(
        Map<String, dynamic> json) =>
    PurchaseInvoiceModel(
      id: json['id'] as String,
      invoiceNumber: json['invoiceNumber'] as String,
      supplierName: json['supplierName'] as String,
      supplierGstin: json['supplierGstin'] as String?,
      date: DateTime.parse(json['date'] as String),
      items: (json['items'] as List<dynamic>)
          .map((e) => InvoiceItemModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      subTotal: (json['subTotal'] as num).toDouble(),
      totalCgst: (json['totalCgst'] as num).toDouble(),
      totalSgst: (json['totalSgst'] as num).toDouble(),
      totalIgst: (json['totalIgst'] as num).toDouble(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      discount: (json['discount'] as num?)?.toDouble() ?? 0,
      roundOff: (json['roundOff'] as num?)?.toDouble() ?? 0,
      paymentStatus: json['paymentStatus'] as String? ?? 'Unpaid',
      amountPaid: (json['amountPaid'] as num?)?.toDouble() ?? 0,
      notes: json['notes'] as String?,
      isGstInvoice: json['isGstInvoice'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
      placeOfSupply: json['placeOfSupply'] as String?,
      gstType: json['gstType'] as String?,
      totalVat: (json['totalVat'] as num?)?.toDouble() ?? 0,
      countryCode: json['countryCode'] as String? ?? 'IN',
      currencyCode: json['currencyCode'] as String? ?? 'INR',
      taxRegimeCode: json['taxRegimeCode'] as String? ?? 'gst',
    );

Map<String, dynamic> _$PurchaseInvoiceModelToJson(
        PurchaseInvoiceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'invoiceNumber': instance.invoiceNumber,
      'supplierName': instance.supplierName,
      'supplierGstin': instance.supplierGstin,
      'date': instance.date.toIso8601String(),
      'items': instance.items,
      'subTotal': instance.subTotal,
      'totalCgst': instance.totalCgst,
      'totalSgst': instance.totalSgst,
      'totalIgst': instance.totalIgst,
      'totalAmount': instance.totalAmount,
      'discount': instance.discount,
      'roundOff': instance.roundOff,
      'paymentStatus': instance.paymentStatus,
      'amountPaid': instance.amountPaid,
      'notes': instance.notes,
      'isGstInvoice': instance.isGstInvoice,
      'createdAt': instance.createdAt.toIso8601String(),
      'placeOfSupply': instance.placeOfSupply,
      'gstType': instance.gstType,
      'totalVat': instance.totalVat,
      'countryCode': instance.countryCode,
      'currencyCode': instance.currencyCode,
      'taxRegimeCode': instance.taxRegimeCode,
    };
