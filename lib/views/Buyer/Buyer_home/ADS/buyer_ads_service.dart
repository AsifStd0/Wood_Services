// services/buyer_ads_service.dart

import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:wood_service/app/ap_endpoint.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/core/Storage/new_storage/local_storage_service_impl.dart';
import 'package:wood_service/views/Buyer/Buyer_home/ADS/buyer_ads_model.dart';

class BuyerAdsService {
  final Dio _dio;
  final localStorageServiceImpl _storage;

  BuyerAdsService({Dio? dio, localStorageServiceImpl? storage})
    : _dio = dio ?? locator<Dio>(),
      _storage = storage ?? locator<localStorageServiceImpl>();

  /// Get active advertisements
  /// GET /api/ads/active?limit=10
  Future<List<AdsModel>> getActiveAds({int limit = 10}) async {
    try {
      log('🔄 Fetching active ads...');

      final response = await _dio.get(
        ApiEndpoints.adsActive,
        queryParameters: {'limit': limit},
      );

      log('✅ Ads API Response: ${response.statusCode}');

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        if (data is List) {
          try {
            final ads = data
                .map((json) {
                  try {
                    return AdsModel.fromJson(json as Map<String, dynamic>);
                  } catch (e, stackTrace) {
                    log('❌ Failed to parse ad: $e');
                    log('   JSON: $json');
                    log('   Stack trace: $stackTrace');
                    return null;
                  }
                })
                .whereType<AdsModel>()
                .toList();

            log('✅ Successfully parsed ${ads.length} active ads');
            return ads;
          } catch (e) {
            log('❌ Error parsing ads list: $e');
            return [];
          }
        }
      }

      return [];
    } on DioException catch (e) {
      log('❌ Dio Error fetching ads: ${e.message}');
      log('   Status: ${e.response?.statusCode}');
      log('   Data: ${e.response?.data}');
      return [];
    } catch (error, stackTrace) {
      log('❌ Ads Service Error: $error');
      log('   Stack trace: $stackTrace');
      return [];
    }
  }

  /// Get single advertisement by ID
  /// GET /api/ads/:id
  Future<AdsModel?> getAdById(String id) async {
    try {
      log('🔄 Fetching ad by ID: $id');

      final response = await _dio.get(ApiEndpoints.adById(id));

      if (response.statusCode == 200 && response.data['success'] == true) {
        final data = response.data['data'];
        if (data is Map<String, dynamic>) {
          return AdsModel.fromJson(data);
        }
      }

      return null;
    } on DioException catch (e) {
      log('❌ Dio Error fetching ad: ${e.message}');
      return null;
    } catch (error) {
      log('❌ Ads Service Error: $error');
      return null;
    }
  }
}
