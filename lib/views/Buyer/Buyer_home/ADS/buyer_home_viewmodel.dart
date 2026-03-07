// Add these imports at the top
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/views/Buyer/Buyer_home/ADS/buyer_ads_model.dart';
import 'package:wood_service/views/Buyer/Buyer_home/ADS/buyer_ads_service.dart';

// Add inside BuyerHomeViewProvider class:
class BuyerHomeViewModelAds extends ChangeNotifier {
  // ========== ADS PROPERTIES ==========
  final BuyerAdsService _adsService = locator<BuyerAdsService>();

  List<AdsModel> _activeAds = [];
  List<AdsModel> get activeAds => _activeAds;

  bool _isLoadingAds = false;
  bool get isLoadingAds => _isLoadingAds;

  String? _adsError;
  String? get adsError => _adsError;

  // Ads by position (for easy access in UI)
  Map<int, AdsModel> get adsByPosition {
    final map = <int, AdsModel>{};
    for (var ad in _activeAds) {
      if (ad.isValid) {
        map[ad.position] = ad;
      }
    }
    return map;
  }

  // Get ad for specific position
  AdsModel? getAdAtPosition(int position) {
    return adsByPosition[position];
  }

  // ========== ADS METHODS ==========
  Future<void> loadActiveAds() async {
    if (_isLoadingAds) return;

    _isLoadingAds = true;
    _adsError = null;
    notifyListeners();

    try {
      _activeAds = await _adsService.getActiveAds(limit: 20);
      log('✅ Loaded ${_activeAds.length} active ads');
    } catch (e) {
      _adsError = 'Failed to load ads: $e';
      log('❌ Ads loading error: $e');
    } finally {
      _isLoadingAds = false;
      notifyListeners();
    }
  }

  // Refresh ads
  Future<void> refreshAds() async {
    await loadActiveAds();
  }

  // Track ad impression (optional - for analytics)
  void trackAdImpression(String adId) {
    log('📊 Ad impression: $adId');
    // You can implement analytics tracking here
  }

  // Track ad click (optional - for analytics)
  void trackAdClick(String adId) {
    log('👆 Ad clicked: $adId');
    // You can implement analytics tracking here
  }
}
