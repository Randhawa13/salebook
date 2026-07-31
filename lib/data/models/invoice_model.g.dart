// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class InvoiceModelAdapter extends TypeAdapter<InvoiceModel> {
  @override
  final int typeId = 4;

  @override
  InvoiceModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return InvoiceModel(
      id: fields[0] as String,
      invoiceNumber: fields[1] as String,
      customerId: fields[2] as String,
      customerName: fields[3] as String,
      customerGstin: fields[4] as String?,
      date: fields[5] as DateTime,
      dueDate: fields[6] as DateTime?,
      items: (fields[7] as List).cast<InvoiceItemModel>(),
      subTotal: fields[8] as double,
      totalCgst: fields[9] as double,
      totalSgst: fields[10] as double,
      totalIgst: fields[11] as double,
      totalAmount: fields[12] as double,
      discount: fields[13] as double,
      roundOff: fields[14] as double,
      paymentStatus: fields[15] as String,
      amountPaid: fields[16] as double,
      notes: fields[17] as String?,
      isGstInvoice: fields[18] as bool,
      upiTransactionId: fields[19] as String?,
      createdAt: fields[20] as DateTime,
      invoiceType: fields[21] as String,
      poNumber: fields[22] as String?,
      vehicleNumber: fields[23] as String?,
      transportMode: fields[24] as String?,
      ewayBillNumber: fields[25] as String?,
      isLocked: fields[26] as bool,
      recordHash: fields[27] as String?,
      lockedAt: fields[28] as DateTime?,
      placeOfSupply: fields[29] as String?,
      gstType: fields[30] as String?,
      totalVat: fields[31] as double,
      countryCode: fields[32] as String,
      currencyCode: fields[33] as String,
      taxRegimeCode: fields[34] as String,
    );
  }

  @override
  void write(BinaryWriter writer, InvoiceModel obj) {
    writer
      ..writeByte(35)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.invoiceNumber)
      ..writeByte(2)
      ..write(obj.customerId)
      ..writeByte(3)
      ..write(obj.customerName)
      ..writeByte(4)
      ..write(obj.customerGstin)
      ..writeByte(5)
      ..write(obj.date)
      ..writeByte(6)
      ..write(obj.dueDate)
      ..writeByte(7)
      ..write(obj.items)
      ..writeByte(8)
      ..write(obj.subTotal)
      ..writeByte(9)
      ..write(obj.totalCgst)
      ..writeByte(10)
      ..write(obj.totalSgst)
      ..writeByte(11)
      ..write(obj.totalIgst)
      ..writeByte(12)
      ..write(obj.totalAmount)
      ..writeByte(13)
      ..write(obj.discount)
      ..writeByte(14)
      ..write(obj.roundOff)
      ..writeByte(15)
      ..write(obj.paymentStatus)
      ..writeByte(16)
      ..write(obj.amountPaid)
      ..writeByte(17)
      ..write(obj.notes)
      ..writeByte(18)
      ..write(obj.isGstInvoice)
      ..writeByte(19)
      ..write(obj.upiTransactionId)
      ..writeByte(20)
      ..write(obj.createdAt)
      ..writeByte(21)
      ..write(obj.invoiceType)
      ..writeByte(22)
      ..write(obj.poNumber)
      ..writeByte(23)
      ..write(obj.vehicleNumber)
      ..writeByte(24)
      ..write(obj.transportMode)
      ..writeByte(25)
      ..write(obj.ewayBillNumber)
      ..writeByte(26)
      ..write(obj.isLocked)
      ..writeByte(27)
      ..write(obj.recordHash)
      ..writeByte(28)
      ..write(obj.lockedAt)
      ..writeByte(29)
      ..write(obj.placeOfSupply)
      ..writeByte(30)
      ..write(obj.gstType)
      ..writeByte(31)
      ..write(obj.totalVat)
      ..writeByte(32)
      ..write(obj.countryCode)
      ..writeByte(33)
      ..write(obj.currencyCode)
      ..writeByte(34)
      ..write(obj.taxRegimeCode);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is InvoiceModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

InvoiceModel _$InvoiceModelFromJson(Map<String, dynamic> json) => InvoiceModel(
      id: json['id'] as String,
      invoiceNumber: json['invoiceNumber'] as String,
      customerId: json['customerId'] as String,
      customerName: json['customerName'] as String,
      customerGstin: json['customerGstin'] as String?,
      date: DateTime.parse(json['date'] as String),
      dueDate: json['dueDate'] == null
          ? null
          : DateTime.parse(json['dueDate'] as String),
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
      upiTransactionId: json['upiTransactionId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      invoiceType: json['invoiceType'] as String? ?? 'Tax Invoice',
      poNumber: json['poNumber'] as String?,
      vehicleNumber: json['vehicleNumber'] as String?,
      transportMode: json['transportMode'] as String?,
      ewayBillNumber: json['ewayBillNumber'] as String?,
      isLocked: json['isLocked'] as bool? ?? false,
      recordHash: json['recordHash'] as String?,
      lockedAt: json['lockedAt'] == null
          ? null
          : DateTime.parse(json['lockedAt'] as String),
      placeOfSupply: json['placeOfSupply'] as String?,
      gstType: json['gstType'] as String?,
      totalVat: (json['totalVat'] as num?)?.toDouble() ?? 0,
      countryCode: json['countryCode'] as String? ?? 'IN',
      currencyCode: json['currencyCode'] as String? ?? 'INR',
      taxRegimeCode: json['taxRegimeCode'] as String? ?? 'gst',
    );

Map<String, dynamic> _$InvoiceModelToJson(InvoiceModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'invoiceNumber': instance.invoiceNumber,
      'customerId': instance.customerId,
      'customerName': instance.customerName,
      'customerGstin': instance.customerGstin,
      'date': instance.date.toIso8601String(),
      'dueDate': instance.dueDate?.toIso8601String(),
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
      'upiTransactionId': instance.upiTransactionId,
      'createdAt': instance.createdAt.toIso8601String(),
      'invoiceType': instance.invoiceType,
      'poNumber': instance.poNumber,
      'vehicleNumber': instance.vehicleNumber,
      'transportMode': instance.transportMode,
      'ewayBillNumber': instance.ewayBillNumber,
      'isLocked': instance.isLocked,
      'recordHash': instance.recordHash,
      'lockedAt': instance.lockedAt?.toIso8601String(),
      'placeOfSupply': instance.placeOfSupply,
      'gstType': instance.gstType,
      'totalVat': instance.totalVat,
      'countryCode': instance.countryCode,
      'currencyCode': instance.currencyCode,
      'taxRegimeCode': instance.taxRegimeCode,
    };
