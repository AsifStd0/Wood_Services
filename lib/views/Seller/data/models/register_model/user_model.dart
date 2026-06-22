// user_model.dart
import 'package:json_annotation/json_annotation.dart';

part 'user_model.g.dart';

@JsonSerializable()
class UserModel {
  final String? id;
  final String name;
  final String email;
  final String? password;
  final String? phone;
  final String? countryCode;
  final String role;
  final String? address;
  final String? businessName;
  final String? shopName;
  final String? businessDescription;
  final String? businessAddress;
  final String? iban;
  final String? profileImage;
  final String? shopLogo;
  final String? shopBanner;
  final String? businessLicense;
  final String? taxCertificate;
  final String? identityProof;
  final bool isVerified;
  final bool isActive;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    this.password,
    this.phone,
    this.countryCode,
    required this.role,
    this.address,
    this.businessName,
    this.shopName,
    this.businessDescription,
    this.businessAddress,
    this.iban,
    this.profileImage,
    this.shopLogo,
    this.shopBanner,
    this.businessLicense,
    this.taxCertificate,
    this.identityProof,
    this.isVerified = false,
    this.isActive = true,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id']?.toString(),
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString(),
      phone: json['phone']?.toString(),
      countryCode: json['countryCode']?.toString(),
      role: json['role']?.toString() ?? '',
      address: json['address']?.toString(),
      businessName: json['businessName']?.toString(),
      shopName: json['shopName']?.toString(),
      businessDescription: json['businessDescription']?.toString(),
      businessAddress: json['businessAddress']?.toString(),
      iban: json['iban']?.toString(),
      profileImage: json['profileImage']?.toString(),
      shopLogo: json['shopLogo']?.toString(),
      shopBanner: json['shopBanner']?.toString(),
      businessLicense: json['businessLicense']?.toString(),
      taxCertificate: json['taxCertificate']?.toString(),
      identityProof: json['identityProof']?.toString(),
      isVerified:
          json['isVerified'] == true ||
          json['isVerified'] == 1 ||
          json['isVerified']?.toString().toLowerCase() == 'true',
      isActive:
          json['isActive'] == null ||
          json['isActive'] == true ||
          json['isActive'] == 1 ||
          json['isActive']?.toString().toLowerCase() == 'true',
    );
  }

  Map<String, dynamic> toJson() => _$UserModelToJson(this);

// asif
  // ✅ ADD THIS METHOD
  Map<String, dynamic> toFormData() {
    final data = <String, dynamic>{};

    // Add all fields that are not null
    if (id != null) data['id'] = id;
    if (name.isNotEmpty) data['name'] = name;
    if (email.isNotEmpty) data['email'] = email;
    if (password != null && password!.isNotEmpty) data['password'] = password;
    if (phone != null && phone!.isNotEmpty) data['phone'] = phone;
    if (countryCode != null && countryCode!.isNotEmpty) {
      data['countryCode'] = countryCode;
    }
    if (role.isNotEmpty) data['role'] = role;
    if (address != null && address!.isNotEmpty) data['address'] = address;
    if (businessName != null && businessName!.isNotEmpty) {
      data['businessName'] = businessName;
    }
    if (shopName != null && shopName!.isNotEmpty) data['shopName'] = shopName;
    if (businessDescription != null && businessDescription!.isNotEmpty) {
      data['businessDescription'] = businessDescription;
    }
    if (businessAddress != null && businessAddress!.isNotEmpty) {
      data['businessAddress'] = businessAddress;
    }
    if (iban != null && iban!.isNotEmpty) data['iban'] = iban;
    if (profileImage != null && profileImage!.isNotEmpty) {
      data['profileImage'] = profileImage;
    }
    if (shopLogo != null && shopLogo!.isNotEmpty) data['shopLogo'] = shopLogo;
    if (shopBanner != null && shopBanner!.isNotEmpty) {
      data['shopBanner'] = shopBanner;
    }
    if (businessLicense != null && businessLicense!.isNotEmpty) {
      data['businessLicense'] = businessLicense;
    }
    if (taxCertificate != null && taxCertificate!.isNotEmpty) {
      data['taxCertificate'] = taxCertificate;
    }
    if (identityProof != null && identityProof!.isNotEmpty) {
      data['identityProof'] = identityProof;
    }
    data['isVerified'] = isVerified;
    data['isActive'] = isActive;

    return data;
  }

  bool get isSeller => role == 'seller';
  bool get isBuyer => role == 'buyer';

  bool get isProfileComplete {
    if (isBuyer) {
      return address != null && address!.isNotEmpty;
    }
    if (isSeller) {
      return businessName != null &&
          businessName!.isNotEmpty &&
          shopName != null &&
          shopName!.isNotEmpty;
    }
    return false;
  }
}
