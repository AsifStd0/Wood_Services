// lib/views/Seller/data/models/register_model.dart
import 'package:json_annotation/json_annotation.dart';

part 'register_model.g.dart';

@JsonSerializable()
class RegisterModel {
  final String name;
  final String email;
  final String password;
  final String role;

  RegisterModel({
    required this.name,
    required this.email,
    required this.password,
    required this.role,
  });

  factory RegisterModel.fromJson(Map<String, dynamic> json) =>
      _$RegisterModelFromJson(json);

  Map<String, dynamic> toJson() => _$RegisterModelToJson(this);
}