// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'company_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class CompanyModelAdapter extends TypeAdapter<CompanyModel> {
  @override
  final int typeId = 0;

  @override
  CompanyModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CompanyModel(
      id: fields[0] as String,
      name: fields[1] as String,
      gstin: fields[2] as String?,
      address: fields[3] as String?,
      phone: fields[4] as String?,
      email: fields[5] as String?,
      logoPath: fields[6] as String?,
      bankName: fields[7] as String?,
      bankAccount: fields[8] as String?,
      ifscCode: fields[9] as String?,
      upiId: fields[10] as String?,
      termsAndConditions: (fields[11] as List).cast<String>(),
      state: fields[12] as String?,
      pincode: fields[13] as String?,
      createdAt: fields[14] as DateTime,
      updatedAt: fields[15] as DateTime,
      whatsappLink: fields[16] as String?,
      instagramLink: fields[17] as String?,
      facebookLink: fields[18] as String?,
      youtubeLink: fields[19] as String?,
      termsText: fields[20] as String?,
      invoiceStyle: fields[21] as InvoiceStyle?,
      countryCode: fields[22] as String,
      taxRegimeCode: fields[23] as String,
      currencyCode: fields[24] as String,
      currencySymbol: fields[25] as String?,
      ownerName: fields[26] as String?,
      tradeLicenseNumber: fields[27] as String?,
      taxRegistrationNumber: fields[28] as String?,
      emirate: fields[29] as String?,
      website: fields[30] as String?,
      logoUrl: fields[31] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, CompanyModel obj) {
    writer
      ..writeByte(32)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.gstin)
      ..writeByte(3)
      ..write(obj.address)
      ..writeByte(4)
      ..write(obj.phone)
      ..writeByte(5)
      ..write(obj.email)
      ..writeByte(6)
      ..write(obj.logoPath)
      ..writeByte(7)
      ..write(obj.bankName)
      ..writeByte(8)
      ..write(obj.bankAccount)
      ..writeByte(9)
      ..write(obj.ifscCode)
      ..writeByte(10)
      ..write(obj.upiId)
      ..writeByte(11)
      ..write(obj.termsAndConditions)
      ..writeByte(12)
      ..write(obj.state)
      ..writeByte(13)
      ..write(obj.pincode)
      ..writeByte(14)
      ..write(obj.createdAt)
      ..writeByte(15)
      ..write(obj.updatedAt)
      ..writeByte(16)
      ..write(obj.whatsappLink)
      ..writeByte(17)
      ..write(obj.instagramLink)
      ..writeByte(18)
      ..write(obj.facebookLink)
      ..writeByte(19)
      ..write(obj.youtubeLink)
      ..writeByte(20)
      ..write(obj.termsText)
      ..writeByte(21)
      ..write(obj.invoiceStyle)
      ..writeByte(22)
      ..write(obj.countryCode)
      ..writeByte(23)
      ..write(obj.taxRegimeCode)
      ..writeByte(24)
      ..write(obj.currencyCode)
      ..writeByte(25)
      ..write(obj.currencySymbol)
      ..writeByte(26)
      ..write(obj.ownerName)
      ..writeByte(27)
      ..write(obj.tradeLicenseNumber)
      ..writeByte(28)
      ..write(obj.taxRegistrationNumber)
      ..writeByte(29)
      ..write(obj.emirate)
      ..writeByte(30)
      ..write(obj.website)
      ..writeByte(31)
      ..write(obj.logoUrl);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CompanyModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CompanyModel _$CompanyModelFromJson(Map<String, dynamic> json) => CompanyModel(
      id: json['id'] as String,
      name: json['name'] as String,
      gstin: json['gstin'] as String?,
      address: json['address'] as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      logoPath: json['logoPath'] as String?,
      bankName: json['bankName'] as String?,
      bankAccount: json['bankAccount'] as String?,
      ifscCode: json['ifscCode'] as String?,
      upiId: json['upiId'] as String?,
      termsAndConditions: (json['termsAndConditions'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          const [],
      state: json['state'] as String?,
      pincode: json['pincode'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      whatsappLink: json['whatsappLink'] as String?,
      instagramLink: json['instagramLink'] as String?,
      facebookLink: json['facebookLink'] as String?,
      youtubeLink: json['youtubeLink'] as String?,
      termsText: json['termsText'] as String?,
      invoiceStyle:
          $enumDecodeNullable(_$InvoiceStyleEnumMap, json['invoiceStyle']),
      countryCode: json['countryCode'] as String? ?? 'IN',
      taxRegimeCode: json['taxRegimeCode'] as String? ?? 'gst',
      currencyCode: json['currencyCode'] as String? ?? 'INR',
      currencySymbol: json['currencySymbol'] as String?,
      ownerName: json['ownerName'] as String?,
      tradeLicenseNumber: json['tradeLicenseNumber'] as String?,
      taxRegistrationNumber: json['taxRegistrationNumber'] as String?,
      emirate: json['emirate'] as String?,
      website: json['website'] as String?,
      logoUrl: json['logoUrl'] as String?,
    );

Map<String, dynamic> _$CompanyModelToJson(CompanyModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'gstin': instance.gstin,
      'address': instance.address,
      'phone': instance.phone,
      'email': instance.email,
      'logoPath': instance.logoPath,
      'bankName': instance.bankName,
      'bankAccount': instance.bankAccount,
      'ifscCode': instance.ifscCode,
      'upiId': instance.upiId,
      'termsAndConditions': instance.termsAndConditions,
      'state': instance.state,
      'pincode': instance.pincode,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
      'whatsappLink': instance.whatsappLink,
      'instagramLink': instance.instagramLink,
      'facebookLink': instance.facebookLink,
      'youtubeLink': instance.youtubeLink,
      'termsText': instance.termsText,
      'invoiceStyle': _$InvoiceStyleEnumMap[instance.invoiceStyle],
      'countryCode': instance.countryCode,
      'taxRegimeCode': instance.taxRegimeCode,
      'currencyCode': instance.currencyCode,
      'currencySymbol': instance.currencySymbol,
      'ownerName': instance.ownerName,
      'tradeLicenseNumber': instance.tradeLicenseNumber,
      'taxRegistrationNumber': instance.taxRegistrationNumber,
      'emirate': instance.emirate,
      'website': instance.website,
      'logoUrl': instance.logoUrl,
    };

const _$InvoiceStyleEnumMap = {
  InvoiceStyle.classic: 'classic',
  InvoiceStyle.modern: 'modern',
  InvoiceStyle.minimal: 'minimal',
  InvoiceStyle.professional: 'professional',
  InvoiceStyle.elegant: 'elegant',
  InvoiceStyle.bold: 'bold',
  InvoiceStyle.compact: 'compact',
};
