import 'package:hive/hive.dart';
import 'package:json_annotation/json_annotation.dart';

part 'customer_model.g.dart';

@HiveType(typeId: 1)
@JsonSerializable()
class CustomerModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? phone;

  @HiveField(3)
  String? email;

  @HiveField(4)
  String? address;

  @HiveField(5)
  String? gstin;

  @HiveField(6)
  double balance;

  @HiveField(7)
  DateTime createdAt;

  @HiveField(8)
  DateTime updatedAt;

  @HiveField(9)
  String? state;

  @HiveField(10)
  String? city;

  @HiveField(11)
  String? pincode;

  @HiveField(12)
  bool isSupplier;

  // UAE / multi-country support fields.
  @HiveField(13)
  String countryCode;

  @HiveField(14)
  String? taxRegistrationNumber;

  @HiveField(15)
  String? emirate;

  CustomerModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.gstin,
    this.balance = 0.0,
    required this.createdAt,
    required this.updatedAt,
    this.state,
    this.city,
    this.pincode,
    this.isSupplier = false,
    this.countryCode = 'IN',
    this.taxRegistrationNumber,
    this.emirate,
  });

  CustomerModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    String? address,
    String? gstin,
    double? balance,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? state,
    String? city,
    String? pincode,
    bool? isSupplier,
    String? countryCode,
    String? taxRegistrationNumber,
    String? emirate,
  }) {
    return CustomerModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      address: address ?? this.address,
      gstin: gstin ?? this.gstin,
      balance: balance ?? this.balance,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      state: state ?? this.state,
      city: city ?? this.city,
      pincode: pincode ?? this.pincode,
      isSupplier: isSupplier ?? this.isSupplier,
      countryCode: countryCode ?? this.countryCode,
      taxRegistrationNumber: taxRegistrationNumber ?? this.taxRegistrationNumber,
      emirate: emirate ?? this.emirate,
    );
  }

  factory CustomerModel.fromJson(Map<String, dynamic> json) =>
      _$CustomerModelFromJson(json);

  Map<String, dynamic> toJson() => _$CustomerModelToJson(this);
}
