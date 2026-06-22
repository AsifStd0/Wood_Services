import 'package:flutter/foundation.dart';
import 'package:wood_service/core/Storage/new_storage/local_storage_service_impl.dart';
import 'package:wood_service/core/utils/constants.dart';

/// ! App-level theme provider. Buyer and seller each have their own dark mode
/// ! preference. Call [setCurrentRole] from the active main screen (buyer/seller)
/// ! so [isDarkMode] returns the correct preference for the app theme.
/// !
/// ! When the user logs out, [setCurrentRole] is not called on login/signup or
/// ! onboarding screens, so [_currentRole] stays as the last role. Thus
/// ! [isDarkMode] continues to reflect that role's preference and login/signup
/// ! screens follow the same dark/light mode the user had before logout.
class AppThemeProvider extends ChangeNotifier {
  AppThemeProvider(this._storage) {
    _loadDarkMode();
  }

  final localStorageServiceImpl _storage;

  bool _buyerDarkMode = false;
  bool _sellerDarkMode = false;
  String? _currentRole;

  /// ! Dark mode for buyer (used in buyer profile UI).
  bool get isBuyerDarkMode => _buyerDarkMode;

  /// ! Dark mode for seller (used in seller settings UI).
  bool get isSellerDarkMode => _sellerDarkMode;

  /// ! Active dark mode for the app: follows [currentRole] ('seller' or 'buyer').
  bool get isDarkMode {
    if (_currentRole == 'seller') return _sellerDarkMode;
    return _buyerDarkMode;
  }

  /// ! Set the active role so [isDarkMode] uses that role's preference. Call from
  /// ! [MainSellerScreen] / [BuyerMainScreen] when they become active.
  void setCurrentRole(String? role) {
    if (_currentRole == role) return;
    _currentRole = role;
    notifyListeners();
  }

  Future<void> _loadDarkMode() async {
    try {
      final buyer = await _storage.getBool(AppConstants.darkModeKey);
      final seller = await _storage.getBool(AppConstants.sellerDarkModeKey);
      _buyerDarkMode = buyer ?? false;
      _sellerDarkMode = seller ?? false;
      if (kDebugMode) {
        // ! ignore: avoid_print
        print(
          '🌙 AppThemeProvider: buyer=$_buyerDarkMode seller=$_sellerDarkMode',
        );
      }
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        // ! ignore: avoid_print
        print('🌙 AppThemeProvider: loadDarkMode error $e');
      }
    }
  }

  Future<void> setDarkModeForBuyer(bool enabled) async {
    if (_buyerDarkMode == enabled) return;
    _buyerDarkMode = enabled;
    await _storage.saveBool(AppConstants.darkModeKey, enabled);
    notifyListeners();
    if (kDebugMode) {
      // ! ignore: avoid_print
      print('🌙 AppThemeProvider: buyer darkMode=$enabled');
    }
  }

  Future<void> setDarkModeForSeller(bool enabled) async {
    if (_sellerDarkMode == enabled) return;
    _sellerDarkMode = enabled;
    await _storage.saveBool(AppConstants.sellerDarkModeKey, enabled);
    notifyListeners();
    if (kDebugMode) {
      // ! ignore: avoid_print
      print('🌙 AppThemeProvider: seller darkMode=$enabled');
    }
  }

  // !/ ! Legacy: sets dark mode for current role. Prefer [setDarkModeForBuyer] / [setDarkModeForSeller].
  Future<void> setDarkMode(bool enabled) async {
    if (_currentRole == 'seller') {
      await setDarkModeForSeller(enabled);
    } else {
      await setDarkModeForBuyer(enabled);
    }
  }
}
