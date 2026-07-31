import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../core/country/tax_regime.dart';
import 'invoice_style.dart';

part 'company_model.g.dart';

@HiveType(typeId: 0)
@JsonSerializable()
class CompanyModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? gstin;

  @HiveField(3)
  String? address;

  @HiveField(4)
  String? phone;

  @HiveField(5)
  String? email;

  @HiveField(6)
  String? logoPath;

  @HiveField(7)
  String? bankName;

  @HiveField(8)
  String? bankAccount;

  @HiveField(9)
  String? ifscCode;

  @HiveField(10)
  String? upiId;

  @HiveField(11)
  List<String> termsAndConditions;

  @HiveField(12)
  String? state;

  @HiveField(13)
  String? pincode;

  @HiveField(14)
  DateTime createdAt;

  @HiveField(15)
  DateTime updatedAt;

  @HiveField(16)
  String? whatsappLink;

  @HiveField(17)
  String? instagramLink;

  @HiveField(18)
  String? facebookLink;

  @HiveField(19)
  String? youtubeLink;

  @HiveField(20)
  String? termsText;

  @HiveField(21)
  InvoiceStyle? invoiceStyle;

  // UAE / multi-country support fields.
  @HiveField(22)
  String countryCode;

  @HiveField(23)
  String taxRegimeCode;

  @HiveField(24)
  String currencyCode;

  @HiveField(25)
  String? currencySymbol;

  @HiveField(26)
  String? ownerName;

  @HiveField(27)
  String? tradeLicenseNumber;

  @HiveField(28)
  String? taxRegistrationNumber;

  @HiveField(29)
  String? emirate;

  @HiveField(30)
  String? website;

  @HiveField(31)
  String? logoUrl;

  CompanyModel({
    required this.id,
    required this.name,
    this.gstin,
    this.address,
    this.phone,
    this.email,
    this.logoPath,
    this.bankName,
    this.bankAccount,
    this.ifscCode,
    this.upiId,
    this.termsAndConditions = const [],
    this.state,
    this.pincode,
    required this.createdAt,
    required this.updatedAt,
    this.whatsappLink,
    this.instagramLink,
    this.facebookLink,
    this.youtubeLink,
    this.termsText,
    this.invoiceStyle,
    this.countryCode = 'IN',
    this.taxRegimeCode = 'gst',
    this.currencyCode = 'INR',
    this.currencySymbol,
    this.ownerName,
    this.tradeLicenseNumber,
    this.taxRegistrationNumber,
    this.emirate,
    this.website,
    this.logoUrl,
  });

  TaxRegime get taxRegime => TaxRegimeExtension.fromCode(taxRegimeCode);

  CompanyModel copyWith({
    String? id,
    String? name,
    String? gstin,
    String? address,
    String? phone,
    String? email,
    String? logoPath,
    String? bankName,
    String? bankAccount,
    String? ifscCode,
    String? upiId,
    List<String>? termsAndConditions,
    String? state,
    String? pincode,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? whatsappLink,
    String? instagramLink,
    String? facebookLink,
    String? youtubeLink,
    String? termsText,
    InvoiceStyle? invoiceStyle,
    String? countryCode,
    String? taxRegimeCode,
    String? currencyCode,
    String? currencySymbol,
    String? ownerName,
    String? tradeLicenseNumber,
    String? taxRegistrationNumber,
    String? emirate,
    String? website,
    String? logoUrl,
  }) {
    return CompanyModel(
      id: id ?? this.id,
      name: name ?? this.name,
      gstin: gstin ?? this.gstin,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      logoPath: logoPath ?? this.logoPath,
      bankName: bankName ?? this.bankName,
      bankAccount: bankAccount ?? this.bankAccount,
      ifscCode: ifscCode ?? this.ifscCode,
      upiId: upiId ?? this.upiId,
      termsAndConditions: termsAndConditions ?? this.termsAndConditions,
      state: state ?? this.state,
      pincode: pincode ?? this.pincode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      whatsappLink: whatsappLink ?? this.whatsappLink,
      instagramLink: instagramLink ?? this.instagramLink,
      facebookLink: facebookLink ?? this.facebookLink,
      youtubeLink: youtubeLink ?? this.youtubeLink,
      termsText: termsText ?? this.termsText,
      invoiceStyle: invoiceStyle ?? this.invoiceStyle,
      countryCode: countryCode ?? this.countryCode,
      taxRegimeCode: taxRegimeCode ?? this.taxRegimeCode,
      currencyCode: currencyCode ?? this.currencyCode,
      currencySymbol: currencySymbol ?? this.currencySymbol,
      ownerName: ownerName ?? this.ownerName,
      tradeLicenseNumber: tradeLicenseNumber ?? this.tradeLicenseNumber,
      taxRegistrationNumber: taxRegistrationNumber ?? this.taxRegistrationNumber,
      emirate: emirate ?? this.emirate,
      website: website ?? this.website,
      logoUrl: logoUrl ?? this.logoUrl,
    );
  }

  factory CompanyModel.fromJson(Map<String, dynamic> json) =>
      _$CompanyModelFromJson(json);

  Map<String, dynamic> toJson() => _$CompanyModelToJson(this);
}
