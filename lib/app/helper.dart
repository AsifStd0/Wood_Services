import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:wood_service/app/index.dart';
import 'package:wood_service/views/Seller/data/models/register_model/user_model.dart';

// Global state
bool isUserLoggedIn = false;
String? userRole;

// Simple auth check
Future<void> checkAuthStatus() async {
  try {
    final storage = locator<localStorageServiceImpl>();
    isUserLoggedIn = storage.isLoggedIn();
    userRole = storage.getUserRole();

    if (!isUserLoggedIn) return;

    // Validate token with API
    final token = storage.getToken();
    if (token == null || token.isEmpty) {
      await _logout(storage);
      return;
    }

    final dio = locator<Dio>();
    final response = await dio.get(
      ApiEndpoints.authMe,
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode == 200) {
      final userData = _extractUserData(response.data);
      if (!_isActive(userData)) {
        await _logout(storage, 'Account deactivated');
        return;
      }
      await storage.saveUserData(userData);
    } else if (response.statusCode == 401) {
      await _logout(storage, 'Session expired');
    }
  } catch (e) {
    // Silent fail - use cached data
  }
}

// Simple logout
Future<void> logoutUser() async {
  await locator<localStorageServiceImpl>().logout();
  isUserLoggedIn = false;
  userRole = null;
}

UserModel? getCurrentUser() =>
    locator<localStorageServiceImpl>().getUserModel();

// Helpers
bool _isActive(Map<String, dynamic> data) =>
    _parseBool(data['isActive']) ?? true;

bool? _parseBool(dynamic value) {
  if (value == null) return null;
  if (value is bool) return value;
  if (value is String) return value.toLowerCase() == 'true';
  if (value is int) return value == 1;
  return true;
}

Map<String, dynamic> _extractUserData(dynamic data) {
  if (data is! Map) return {};

  final user =
      data['data']?['user'] ?? data['user'] ?? data['buyer'] ?? data['seller'];

  // ✅ Cast to Map<String, dynamic>
  return user is Map ? Map<String, dynamic>.from(user) : {};
}

Future<void> _logout(localStorageServiceImpl storage, [String? reason]) async {
  await storage.logout();
  isUserLoggedIn = false;
  userRole = null;
}

// Utility
void dismissKeyboard(BuildContext context) {
  FocusManager.instance.primaryFocus?.unfocus();
}
