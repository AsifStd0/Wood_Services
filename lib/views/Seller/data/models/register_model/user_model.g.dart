// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

UserModel _$UserModelFromJson(Map<String, dynamic> json) => UserModel(
  id: json['id'] as String?,
  name: json['name'] as String,
  email: json['email'] as String,
  phone: json['phone'] as String?,
  countryCode: json['countryCode'] as String?,
  role: json['role'] as String,
  address: json['address'] as String?,
  businessName: json['businessName'] as String?,
  shopName: json['shopName'] as String?,
  businessDescription: json['businessDescription'] as String?,
  businessAddress: json['businessAddress'] as String?,
  iban: json['iban'] as String?,
  profileImage: json['profileImage'] as String?,
  shopLogo: json['shopLogo'] as String?,
  shopBanner: json['shopBanner'] as String?,
  businessLicense: json['businessLicense'] as String?,
  taxCertificate: json['taxCertificate'] as String?,
  identityProof: json['identityProof'] as String?,
  isVerified: json['isVerified'] as bool? ?? false,
  isActive: json['isActive'] as bool? ?? true,
);

Map<String, dynamic> _$UserModelToJson(UserModel instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'countryCode': instance.countryCode,
  'role': instance.role,
  'address': instance.address,
  'businessName': instance.businessName,
  'shopName': instance.shopName,
  'businessDescription': instance.businessDescription,
  'businessAddress': instance.businessAddress,
  'iban': instance.iban,
  'profileImage': instance.profileImage,
  'shopLogo': instance.shopLogo,
  'shopBanner': instance.shopBanner,
  'businessLicense': instance.businessLicense,
  'taxCertificate': instance.taxCertificate,
  'identityProof': instance.identityProof,
  'isVerified': instance.isVerified,
  'isActive': instance.isActive,
};
