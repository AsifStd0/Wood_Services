import 'dart:io';

import 'package:wood_service/core/constants/app_strings.dart';

class Validators {
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.nameRequired;
    }
    if (value.length < 3) {
      return AppStrings.nameMinLength;
    }
    if (value.length > 50) {
      return AppStrings.nameMaxLength;
    }
    return null;
  }

  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.emailRequired;
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return AppStrings.validEmail;
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value != null && value.isNotEmpty) {
      final digitsOnly = value.replaceAll(RegExp(r'[^\d]'), '');
      if (digitsOnly.length < 10) {
        return AppStrings.validPhone;
      }
    }
    return null;
  }

  static String? validateAddress(String? value) {
    if (value != null && value.isNotEmpty && value.length < 10) {
      return AppStrings.addressMinLength10;
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.passwordRequired;
    }
    if (value.length < 8) {
      return AppStrings.passwordMinLength;
    }
    if (!value.contains(RegExp(r'[A-Z]'))) {
      return AppStrings.passwordUppercase;
    }
    if (!value.contains(RegExp(r'[0-9]'))) {
      return AppStrings.passwordNumber;
    }
    if (!value.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return AppStrings.passwordSpecial;
    }
    return null;
  }

  static String? validateConfirmPassword(
    String? confirmPassword,
    String? originalPassword,
  ) {
    if (confirmPassword == null || confirmPassword.isEmpty) {
      return AppStrings.confirmPasswordRequired;
    }
    if (confirmPassword != originalPassword) {
      return AppStrings.passwordsDoNotMatch;
    }
    return null;
  }

  static String? validateProfileImage(File? image) {
    if (image == null) {
      return AppStrings.profileImageRequired;
    }
    if (image.lengthSync() > 5 * 1024 * 1024) {
      return AppStrings.imageTooLarge;
    }
    return null;
  }
}
